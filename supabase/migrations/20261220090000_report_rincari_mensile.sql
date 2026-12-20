-- A8: report mensile dei rincari per il titolare.
-- Confronta, per lo stesso prodotto dello stesso fornitore e con la stessa unità di misura, il prezzo
-- unitario medio (netto, ponderato sulle quantità) del mese con quello del mese precedente.
-- Prodotti nuovi, unità diverse, valute diverse dall'euro, note di credito: esclusi, mai stimati.

alter table public.ristoranti add column report_rincari boolean not null default true;

create or replace function public.imposta_report_rincari(p_ristorante_id uuid, p_attivo boolean) returns void
language plpgsql security definer set search_path = '' as $$
begin
  perform app.richiedi_op(p_ristorante_id, array['titolare']::public.ruolo_membro[], 'acquisti');
  update public.ristoranti set report_rincari = coalesce(p_attivo, true) where id = p_ristorante_id;
end $$;

-- Calcolo per una sede e un mese (qualsiasi giorno del mese). Leggibile da chi vede gli acquisti della sede.
create or replace function public.report_rincari(p_ristorante_id uuid, p_mese date default (date_trunc('month', current_date) - interval '1 month')::date)
returns jsonb language plpgsql stable security definer set search_path = '' as $$
declare v_da date := date_trunc('month', p_mese)::date; v_a date := (date_trunc('month', p_mese) + interval '1 month')::date;
        v_prima date := (date_trunc('month', p_mese) - interval '1 month')::date; v jsonb;
begin
  if auth.role() <> 'service_role' then perform app.richiedi(app.ha_accesso_ristorante(p_ristorante_id)); end if;
  with righe as (
    select coalesce(sp.master_id, sp.alias_id) as prodotto, sp.fornitore_id, lower(btrim(sp.unita_misura)) as um,
           case when d.data_documento >= v_da then 'ora' else 'prima' end as periodo,
           sp.prezzo_netto, sp.quantita, coalesce(m.nome, sp.descrizione) as nome
      from public.storico_prezzi sp
      join public.documenti d on d.id = sp.documento_id
      left join public.articoli_master m on m.id = sp.master_id
     where sp.ristorante_id = p_ristorante_id and d.stato = 'completato' and d.tipo = 'Fattura'
       and d.data_documento >= v_prima and d.data_documento < v_a
       and sp.valuta = 'EUR' and sp.prezzo_netto > 0 and sp.quantita > 0 and coalesce(btrim(sp.unita_misura), '') <> ''
  ), medie as (
    select prodotto, fornitore_id, um, max(nome) as nome,
           sum(prezzo_netto * quantita) filter (where periodo = 'prima') / nullif(sum(quantita) filter (where periodo = 'prima'), 0) as p_prima,
           sum(prezzo_netto * quantita) filter (where periodo = 'ora') / nullif(sum(quantita) filter (where periodo = 'ora'), 0) as p_ora,
           sum(quantita) filter (where periodo = 'ora') as q_ora
      from righe group by 1, 2, 3
  ), confronti as (
    select m.*, f.ragione_sociale, round((m.p_ora - m.p_prima) * m.q_ora, 2) as diff_eur,
           round((m.p_ora / m.p_prima - 1) * 100, 1) as diff_pct
      from medie m join public.fornitori f on f.id = m.fornitore_id
     where m.p_prima is not null and m.p_ora is not null
  )
  select jsonb_build_object(
    'ristorante_id', p_ristorante_id, 'mese', to_char(v_da, 'YYYY-MM'), 'mese_precedente', to_char(v_prima, 'YYYY-MM'),
    'prodotti_confrontati', (select count(*) from confronti),
    'prodotti_rincarati', (select count(*) from confronti where diff_eur > 0),
    'pagato_in_piu_eur', coalesce((select sum(diff_eur) from confronti where diff_eur > 0), 0),
    'risparmiato_eur', coalesce((select -sum(diff_eur) from confronti where diff_eur < 0), 0),
    'top', coalesce((select jsonb_agg(jsonb_build_object('prodotto', nome, 'fornitore', ragione_sociale, 'unita', um,
              'prezzo_prima', round(p_prima, 2), 'prezzo_ora', round(p_ora, 2), 'diff_pct', diff_pct, 'diff_eur', diff_eur,
              'quantita', q_ora) order by diff_eur desc)
             from (select * from confronti where diff_eur > 0 order by diff_eur desc limit 5) t), '[]'))
  into v;
  return v;
end $$;

-- Per l'automazione mensile (solo servizio): sedi con report attivo, destinatari titolari e dati del mese.
create or replace function public.report_rincari_da_inviare(p_mese date default (date_trunc('month', current_date) - interval '1 month')::date)
returns setof jsonb language sql stable security definer set search_path = '' as $$
  select public.report_rincari(r.id, p_mese) || jsonb_build_object('ristorante', r.nome,
           'destinatari', (select coalesce(jsonb_agg(distinct lower(u.email)), '[]') from public.membri_ristorante mr
                            join auth.users u on u.id = mr.user_id
                           where mr.ristorante_id = r.id and mr.ruolo = 'titolare' and u.email_confirmed_at is not null))
    from public.ristoranti r
   where r.report_rincari and app.ha_funzione(r.gruppo_id, 'acquisti')
     and exists (select 1 from public.documenti d where d.ristorante_id = r.id and d.stato = 'completato'
                  and d.data_documento >= date_trunc('month', p_mese) and d.data_documento < date_trunc('month', p_mese) + interval '1 month')
$$;

revoke all on function public.imposta_report_rincari(uuid, boolean), public.report_rincari(uuid, date), public.report_rincari_da_inviare(date) from public, anon;
grant execute on function public.imposta_report_rincari(uuid, boolean), public.report_rincari(uuid, date) to authenticated;
revoke all on function public.report_rincari_da_inviare(date) from authenticated;
grant execute on function public.report_rincari_da_inviare(date) to service_role;
