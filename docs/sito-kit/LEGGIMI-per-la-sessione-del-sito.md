# Kitchen OS — materiale per presentarlo sul sito opicai.it

Questo pacchetto serve a **presentare** Kitchen OS sul sito di Opic.AI. Non c'è nessuna integrazione con il gestionale: niente login, account o dati.
Prima di cominciare, **fai al titolare le domande che ti servono**: dove mettere la pagina, lingue, pulsante d'azione, stile.

## Cos'è
Kitchen OS è il gestionale per la ristorazione sviluppato da Opic.AI (marchio di Iperuranio Trading & Consulting S.r.l.s.).
È un'applicazione web: funziona da computer, tablet e smartphone senza installare nulla.
- **Per chi:** tutti i locali, cioè trattorie, ristoranti, pizzerie e gruppi con più sedi. Di solito decide il titolare.
- **Promessa:** "Tutta la tua cucina, sotto controllo." Fatture, costi, magazzino, temperature, HACCP e sala in un unico posto. Meno tempo in ufficio, più tempo dove conta.
- **I 4 bisogni che risolve:** costi sotto controllo · HACCP senza carta · fatture lette in automatico · tempo risparmiato.

## Funzioni (testi pronti, da adattare)
1. **Panoramica:** spesa per mese e per categoria, rincari da gestire, documenti da verificare, fornitori principali; si passa da una sede all'altra.
2. **Fatture e fornitori:** fatture elettroniche, PDF e foto lette dall'intelligenza artificiale. Ogni documento finisce nell'archivio del suo fornitore, con la spesa per anno e gli articoli acquistati. Le righe incerte vengono segnalate, mai inventate.
3. **Rincari e prezzi:** ogni acquisto è confrontato con il precedente dello stesso articolo, alla stessa unità di misura, con l'impatto stimato sul mese. Catalogo unico e storico prezzi.
4. **Magazzino, ricette, cantina:** lotti e scadenze; food cost e margine di ogni piatto, aggiornati dalle fatture; etichette con i 14 allergeni e matrice allergeni del menu; cantina vini.
5. **Celle e temperature:** soglie e tempi di tolleranza presi dal piano HACCP. Se una cella resta fuori temperatura, **il responsabile riceve una telefonata**: preme 1 per prendersi l'allarme; se nessuno conferma, si chiama il numero successivo e poi parte un SMS a tutti.
   Sensori: *le letture arrivano in automatico se i rilevatori di temperatura già presenti nel locale consentono il collegamento.*
6. **Autocontrollo HACCP:** l'intelligenza artificiale legge il manuale di autocontrollo e propone controlli, punti critici e piano analisi; il titolare o il consulente approvano. Ci sono poi:
   - controlli del giorno sul tablet, firmati con il PIN personale;
   - registri non modificabili;
   - scadenzario di formazione, analisi e disinfestazione;
   - dossier pronto per l'ispezione;
   - accesso per il consulente HACCP senza dati economici.
7. **Sala e ordini al tavolo:** QR su ogni tavolo; il cliente vede il menu con gli allergeni in 5 lingue, ordina e chiama il cameriere. Comande in cucina su schermo, camerieri dallo smartphone.
   Pagamento al tavolo e cassa fiscale: *disponibili se la cassa già in dotazione consente il collegamento.*
8. **Ruoli:** titolare, chef, cucina (tablet condiviso, firma personale con PIN), sala, commercialista (sola consultazione), consulente HACCP.
9. **Sicurezza e dati:**
   - server in UE (Francoforte), nel rispetto del GDPR;
   - dati separati per cliente direttamente nel database;
   - connessioni HTTPS; password e PIN mai conservati in chiaro;
   - registro attività protetto da manomissioni;
   - registri HACCP non cancellabili;
   - dati esportabili e consultabili anche a fine abbonamento.

## Piani (senza prezzi)
- **Essenziale:** fatture lette dall'IA, archivio per fornitore, rincari, catalogo e storico prezzi, panoramica spesa, accesso commercialista.
- **Operativo:** tutto l'Essenziale + magazzino, celle e temperature, chiamate d'allarme, manutenzione, HACCP completo, accesso consulente HACCP.
- **Completo:** tutto l'Operativo + ricette e food cost, etichette e allergeni, valutazione fornitori, cantina, sala con QR e comande in cucina.
- **Prezzo:** "in base al piano e al numero di sedi". Primo mese di prova gratuito, assistenza inclusa, team dedicato su richiesta per funzioni su misura.

## Regole da rispettare nei testi
- **Non** scrivere prezzi, percentuali di risparmio, numeri di clienti o testimonianze: non esistono ancora.
- **Non** dichiarare che il gestionale "garantisce la conformità HACCP". Scrivi piuttosto: "supporta l'autocontrollo; la conformità resta responsabilità dell'operatore e del suo consulente".
- **Non** nominare i fornitori tecnici usati dietro le quinte (servizio telefonico, database, hosting).
- Le schermate usano **dati di esempio inventati**: accanto alle immagini metti la nota "Immagini illustrative con dati di esempio".
- Sensori, pagamento al tavolo e cassa fiscale vanno sempre presentati con la frase sul collegamento agli strumenti già presenti.

## Contatti (dal sito ufficiale)
Opic.AI · Milano, operativi in tutta Italia
- Telefono e WhatsApp: +39 348 275 0780
- Email: teamopicai@gmail.com
- Instagram: @opicai.it

## File inclusi
- `Kitchen-OS-brochure.pdf`: brochure completa, 13 pagine. Può essere offerta in download.
- `logo/kitchen-os-simbolo.svg`: simbolo, arco dorato con "K".
- `logo/kitchen-os-icona-app.svg`: icona quadrata su fondo scuro.
- `logo/kitchen-os-orizzontale.html`: come comporre il marchio orizzontale. Font Orbitron 700, maiuscolo, oro #e7a643.
- `immagini/schermate/*.png`: schermate illustrative ritagliate, con fondo trasparente ai bordi.
  - panoramica
  - fatture-per-fornitore
  - rincari
  - celle-temperature
  - chiamata-allarme (telefono)
  - haccp-controlli-oggi
  - menu-qr-telefono
  - comande-cucina
- `immagini/pagine-brochure/pagina-XX.png`: ogni pagina della brochure come immagine, utile come riferimento di stile e testi.

## Stile della brochure (se serve coerenza)
- Sfondo quasi nero `#0e0d0c`, crema `#f2ece3`, rame `#c58a4a` / `#e0b07a`.
- Titoli in Fraunces Light, con la seconda riga in corsivo color rame; testo in Inter.
- Gli occhielli sono in maiuscolo spaziato, color rame.
