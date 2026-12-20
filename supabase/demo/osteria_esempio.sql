-- Locale dimostrativo "Osteria di esempio": dati FINTI per video, videochiamate e pagina pubblica.
-- È un gruppo separato: non tocca nessun altro cliente. Si esegue una volta, come amministratore del database.
-- I documenti non hanno un file allegato (solo i dati letti), quindi "apri PDF" non è disponibile nel demo.
do $$
declare
  g uuid; r uuid; c uuid; doc uuid; w int; d date; f record; p record; righe jsonb; tot numeric; prezzo numeric; q numeric; n int := 0;
  cella_carni uuid; cella_pesce uuid; congelatore uuid; t timestamptz;
begin
  if exists (select 1 from public.gruppi where nome = 'Osteria di esempio (demo)') then
    raise notice 'Demo già presente: nulla da fare'; return;
  end if;

  insert into public.gruppi (nome) values ('Osteria di esempio (demo)') returning id into g;
  update public.abbonamenti set piano_codice = 'completo', stato = 'attivo', prova_fino_al = null where gruppo_id = g;
  insert into public.ristoranti (gruppo_id, nome, paese, valuta, regione) values (g, 'Osteria di esempio', 'IT', 'EUR', 'Liguria') returning id into r;

  -- Fornitori e prodotti: prezzo base e rincaro (frazione) che parte da una certa settimana.
  create temp table df (fornitore text, codice text, descr text, um text, base numeric, qta numeric, rincaro numeric, da_sett int) on commit drop;
  insert into df values
   ('Caseificio Valle Verde S.r.l.','MOZ','Mozzarella fior di latte','kg',8.90,6,0.10,9),
   ('Caseificio Valle Verde S.r.l.','BUR','Burrata pugliese','pz',2.80,12,0,0),
   ('Caseificio Valle Verde S.r.l.','PAR','Parmigiano Reggiano 24 mesi','kg',19.50,2,0.06,6),
   ('Caseificio Valle Verde S.r.l.','RIC','Ricotta vaccina','kg',4.20,3,0,0),
   ('Carni Rossi & Figli S.n.c.','CTF','Controfiletto di manzo','kg',27.50,8,0.058,10),
   ('Carni Rossi & Figli S.n.c.','GUA','Guanciale stagionato','kg',14.80,3,0.09,8),
   ('Carni Rossi & Figli S.n.c.','POL','Petto di pollo','kg',9.60,6,0,0),
   ('Carni Rossi & Figli S.n.c.','SAL','Salsiccia fresca','kg',10.40,4,0,0),
   ('Ittica del Golfo S.r.l.','ORA','Orata fresca','kg',16.90,5,0.07,9),
   ('Ittica del Golfo S.r.l.','CAL','Calamari','kg',13.20,4,0,0),
   ('Ittica del Golfo S.r.l.','GAM','Gamberi rossi','kg',38.00,2,0.12,11),
   ('Ortofrutta Sole S.r.l.','POM','Pomodorini datterini','kg',3.20,10,0.078,7),
   ('Ortofrutta Sole S.r.l.','BAS','Basilico','mazzo',0.90,10,0,0),
   ('Ortofrutta Sole S.r.l.','ZUC','Zucchine','kg',2.10,8,0,0),
   ('Ortofrutta Sole S.r.l.','LIM','Limoni','kg',2.40,5,0.15,10),
   ('Ortofrutta Sole S.r.l.','PAT','Patate','kg',1.10,15,0,0),
   ('Dispensa Antica S.p.A.','OLI','Olio extravergine di oliva','lt',9.40,10,0.085,8),
   ('Dispensa Antica S.p.A.','FAR','Farina tipo 0','kg',0.92,25,0.054,9),
   ('Dispensa Antica S.p.A.','PAS','Spaghetti di Gragnano','kg',2.60,10,0,0),
   ('Dispensa Antica S.p.A.','CAF','Caffè in grani','kg',18.00,3,0.04,5);

  -- 13 settimane di fatture, una per fornitore a settimana (circa 3 mesi fino a oggi).
  for w in 0..12 loop
    d := current_date - (12 - w) * 7;
    for f in select distinct fornitore from df loop
      righe := '[]'; tot := 0;
      for p in select * from df where fornitore = f.fornitore order by codice loop
        prezzo := round(p.base * (1 + case when w >= p.da_sett then p.rincaro else 0 end), 2);
        q := p.qta + (w % 3);
        righe := righe || jsonb_build_object('codice_articolo_fornitore', p.codice, 'descrizione_articolo', p.descr,
          'quantita', q, 'unita_misura', p.um, 'prezzo_unitario', prezzo, 'totale_riga', round(q * prezzo, 2), 'aliquota_iva', 10);
        tot := tot + round(q * prezzo, 2);
      end loop;
      n := n + 1; doc := gen_random_uuid();
      insert into public.documenti (id, ristorante_id, stato, fase, sha256, nome_file, mime, file_path)
      values (doc, r, 'elaborazione', 'estrazione', encode(sha256(doc::text::bytea), 'hex'), 'fattura-demo-' || n || '.pdf',
              'application/pdf', r || '/' || doc || '.pdf');
      perform public.registra_documento(doc, jsonb_build_object(
        'documento', jsonb_build_object('tipo', 'Fattura', 'numero_documento', 'D' || lpad(n::text, 4, '0'), 'data_documento', d, 'codice_valuta', 'EUR'),
        'fornitore', jsonb_build_object('ragione_sociale', f.fornitore, 'paese', 'IT'),
        'totali', jsonb_build_object('imponibile', tot, 'totale_documento', round(tot * 1.10, 2)),
        'articoli', righe));
      perform public.completa_documento(doc);
    end loop;
  end loop;

  -- Celle con temperature (letture ogni 2 ore negli ultimi 7 giorni, sempre in intervallo).
  insert into public.ubicazioni (ristorante_id, nome, tipo, posizione, monitorata, temp_min, temp_max, allarme_dopo_min, isteresi, critico_dopo_min, silenzio_dopo_min)
  values (r, 'Cella carni', 'cella', 'Retro cucina', true, 0, 4, 30, 1, 120, 240) returning id into cella_carni;
  insert into public.ubicazioni (ristorante_id, nome, tipo, posizione, monitorata, temp_min, temp_max, allarme_dopo_min, isteresi, critico_dopo_min, silenzio_dopo_min)
  values (r, 'Cella pesce', 'cella', 'Retro cucina', true, -1, 2, 30, 1, 120, 240) returning id into cella_pesce;
  insert into public.ubicazioni (ristorante_id, nome, tipo, posizione, monitorata, temp_min, temp_max, allarme_dopo_min, isteresi, critico_dopo_min, silenzio_dopo_min)
  values (r, 'Congelatore', 'congelatore', 'Dispensa', true, -25, -18, 60, 1, 180, 240) returning id into congelatore;
  for t in select generate_series(now() - interval '7 days', now() - interval '10 minutes', interval '2 hours') loop
    insert into public.letture (ristorante_id, ubicazione_id, valore, rilevata_il, fonte) values
      (r, cella_carni, round((2.4 + random() * 1.2)::numeric, 1), t, 'manuale'),
      (r, cella_pesce, round((0.4 + random() * 1.0)::numeric, 1), t, 'manuale'),
      (r, congelatore, round((-20.5 + random() * 1.5)::numeric, 1), t, 'manuale');
  end loop;

  -- Piano HACCP essenziale e registri degli ultimi 14 giorni.
  insert into public.controlli (ristorante_id, categoria, titolo, limite_testo, limite_min, limite_max, unita, frequenza, ubicazione_id, fonte, azione_correttiva)
  values (r, 'conservazione', 'Temperatura cella carni', '0/+4 °C', 0, 4, '°C', 'giornaliera', cella_carni, 'utente', 'Spostare i prodotti e valutarne l''idoneità')
  returning id into c;
  for w in 1..14 loop
    insert into public.registrazioni (ristorante_id, controllo_id, tipo, eseguita_il, esito, valore, unita)
    values (r, c, 'temperatura', (current_date - w) + time '08:15', 'conforme', round((2.5 + random())::numeric, 1), '°C');
  end loop;
  insert into public.controlli (ristorante_id, categoria, titolo, frequenza, fonte)
  values (r, 'prp_pulizia', 'Pulizia e sanificazione piani di lavoro', 'giornaliera', 'utente') returning id into c;
  for w in 1..14 loop
    insert into public.registrazioni (ristorante_id, controllo_id, tipo, eseguita_il, esito)
    values (r, c, 'pulizia', (current_date - w) + time '15:30', 'conforme');
  end loop;
  insert into public.controlli (ristorante_id, categoria, titolo, limite_testo, frequenza, fonte)
  values (r, 'ricevimento', 'Temperatura merci refrigerate al ricevimento', 'max +4 °C', 'ad_ogni_lotto', 'utente');

  raise notice 'Demo creato: gruppo %, sede %, % fatture', g, r, n;
end $$;
