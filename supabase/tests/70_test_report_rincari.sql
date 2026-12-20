\set ON_ERROR_STOP 1
\set QUIET 1
\pset tuples_only on
\pset format unaligned
\set titolare  '{"sub":"00000000-0000-0000-0000-00000000000a","role":"authenticated"}'
\set estraneo  '{"sub":"00000000-0000-0000-0000-0000000000e1","role":"authenticated"}'
-- Sede pulita per il report
insert into ristoranti (id, gruppo_id, nome) select '00000000-0000-0000-0000-00000000a801', gruppo_id, 'Sede report' from ristoranti where nome = 'Sede principale';
insert into membri_ristorante (ristorante_id, user_id, ruolo) values ('00000000-0000-0000-0000-00000000a801', '00000000-0000-0000-0000-00000000000a', 'titolare');
\set r '00000000-0000-0000-0000-00000000a801'
-- ottobre e novembre: OLIO stesso fornitore/unità (rincaro), PANE cambia unità (escluso), NUOVO solo a novembre (escluso)
select t.documento(:'r', '{"documento":{"tipo":"Fattura","numero_documento":"R1","data_documento":"2026-10-05","codice_valuta":"EUR"},"fornitore":{"ragione_sociale":"Forn Report","paese":"IT"},"articoli":[{"codice_articolo_fornitore":"OLIO","descrizione_articolo":"Olio","quantita":10,"unita_misura":"lt","prezzo_unitario":10,"totale_riga":100},{"codice_articolo_fornitore":"PANE","descrizione_articolo":"Pane","quantita":5,"unita_misura":"kg","prezzo_unitario":3,"totale_riga":15}]}') \g /dev/null
select t.documento(:'r', '{"documento":{"tipo":"Fattura","numero_documento":"R2","data_documento":"2026-11-05","codice_valuta":"EUR"},"fornitore":{"ragione_sociale":"Forn Report","paese":"IT"},"articoli":[{"codice_articolo_fornitore":"OLIO","descrizione_articolo":"Olio","quantita":10,"unita_misura":"lt","prezzo_unitario":12,"totale_riga":120},{"codice_articolo_fornitore":"PANE","descrizione_articolo":"Pane","quantita":10,"unita_misura":"pz","prezzo_unitario":1,"totale_riga":10},{"codice_articolo_fornitore":"NUOVO","descrizione_articolo":"Nuovo","quantita":1,"unita_misura":"kg","prezzo_unitario":50,"totale_riga":50}]}') \g /dev/null
select public.report_rincari(:'r', '2026-11-15') as rep \gset
select t.uguale('report', 'pagato in più = (12-10)*10', (:'rep'::jsonb->>'pagato_in_piu_eur')::numeric, 20.00);
select t.uguale('report', 'unità diversa e prodotto nuovo esclusi', (:'rep'::jsonb->>'prodotti_confrontati')::int, 1);
select t.uguale('report', 'top: olio +20%', (:'rep'::jsonb->'top'->0->>'diff_pct')::numeric, 20.0);
set role authenticated; select set_config('request.jwt.claims', :'estraneo', false);
select t.rifiuta('report', 'estraneo non legge il report', format('select public.report_rincari(%L)', :'r'), 'Permesso negato');
select t.rifiuta('report', 'estraneo non lo spegne', format('select public.imposta_report_rincari(%L, false)', :'r'), 'Permesso negato');
select t.rifiuta('report', 'utente non legge i destinatari', 'select public.report_rincari_da_inviare()', 'permission denied');
select set_config('request.jwt.claims', :'titolare', false);
select public.imposta_report_rincari(:'r', false);
reset role; select set_config('request.jwt.claims', '', false);
select t.uguale('report', 'spento dalle impostazioni', (select count(*) from public.report_rincari_da_inviare('2026-11-01') x where x->>'ristorante_id' = :'r'), 0::bigint);
