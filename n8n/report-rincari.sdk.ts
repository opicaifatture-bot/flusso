import { workflow, node, trigger, expr } from '@n8n/workflow-sdk';

const SUPABASE = { id: 'f1J62kcTZ1O057Wb', name: 'Supabase account' };
const GMAIL = { id: 'Ebmp6gabBeEsfERp', name: 'Gmail account' };
const BASE = 'https://zbvmkrgxwwjritdarvzh.supabase.co';
const DEMO = '09c97812-25c4-4318-a6f1-e9e15ef02c9d';
const CODICE = "// Nodo Code di n8n: trasforma il risultato di report_rincari_da_inviare in una mail HTML.\n// Input: item.json = { ristorante, mese, mese_precedente, pagato_in_piu_eur, prodotti_rincarati, prodotti_confrontati, top[], destinatari[] }\nconst APP = 'https://flusso-alpha-khaki.vercel.app';\nconst MESI = ['gennaio','febbraio','marzo','aprile','maggio','giugno','luglio','agosto','settembre','ottobre','novembre','dicembre'];\nconst nomeMese = (ym) => { const [a, m] = ym.split('-'); return `${MESI[Number(m) - 1]} ${a}`; };\nconst eur = (n) => Number(n).toLocaleString('it-IT', { style: 'currency', currency: 'EUR' });\nconst esc = (s) => String(s ?? '').replace(/[&<>\"']/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '\"': '&quot;', \"'\": '&#39;' })[c]);\n\nfunction componi(r) {\n  const mese = nomeMese(r.mese), prima = nomeMese(r.mese_precedente);\n  const piu = Number(r.pagato_in_piu_eur);\n  const righe = r.top.map((p) => `<tr>\n    <td style=\"padding:10px 8px;border-bottom:1px solid #eee\"><b>${esc(p.prodotto)}</b><br><span style=\"color:#777;font-size:12px\">${esc(p.fornitore)}</span></td>\n    <td style=\"padding:10px 8px;border-bottom:1px solid #eee;text-align:right;white-space:nowrap\">${eur(p.prezzo_prima)} \u2192 <b>${eur(p.prezzo_ora)}</b><br><span style=\"color:#777;font-size:12px\">al ${esc(p.unita)}</span></td>\n    <td style=\"padding:10px 8px;border-bottom:1px solid #eee;text-align:right;color:#b4472f;white-space:nowrap\"><b>+${String(p.diff_pct).replace('.', ',')}%</b><br><span style=\"font-size:12px\">+${eur(p.diff_eur)}</span></td></tr>`).join('');\n  const testo = piu > 0\n    ? `A ${mese} hai pagato <b style=\"color:#b4472f\">${eur(piu)} in pi\u00f9</b> rispetto a ${prima} per gli stessi prodotti.`\n    : `A ${mese} non hai pagato di pi\u00f9 rispetto a ${prima} per gli stessi prodotti.`;\n  const html = `<!doctype html><html><body style=\"margin:0;background:#f4f1ec;font-family:Helvetica,Arial,sans-serif;color:#222\">\n  <div style=\"max-width:600px;margin:0 auto;padding:24px\">\n    <p style=\"font-size:12px;letter-spacing:2px;color:#c58a4a;margin:0 0 8px\">KITCHEN OS \u00b7 REPORT RINCARI</p>\n    <h1 style=\"font-size:22px;margin:0 0 4px\">${esc(r.ristorante)}</h1>\n    <p style=\"color:#777;margin:0 0 20px\">${mese.charAt(0).toUpperCase() + mese.slice(1)} rispetto a ${prima}</p>\n    <div style=\"background:#fff;border-radius:10px;padding:20px;margin-bottom:16px\">\n      <p style=\"font-size:17px;line-height:1.5;margin:0\">${testo}</p>\n      <p style=\"color:#777;font-size:13px;margin:10px 0 0\">${r.prodotti_rincarati} prodotti rincarati su ${r.prodotti_confrontati} confrontati.</p>\n    </div>\n    ${r.top.length ? `<div style=\"background:#fff;border-radius:10px;padding:8px 12px 4px\">\n      <p style=\"font-weight:bold;margin:12px 8px\">I ${r.top.length} prodotti rincarati di pi\u00f9</p>\n      <table style=\"width:100%;border-collapse:collapse;font-size:14px\">${righe}</table></div>` : ''}\n    <p style=\"text-align:center;margin:24px 0\"><a href=\"${APP}/anomalie\" style=\"background:#c58a4a;color:#111;text-decoration:none;padding:12px 22px;border-radius:8px;font-weight:bold\">Apri il dettaglio in Kitchen OS</a></p>\n    <p style=\"color:#999;font-size:11px;line-height:1.5\">Confronto del prezzo unitario medio dello stesso prodotto, dello stesso fornitore e con la stessa unit\u00e0 di misura. Prodotti nuovi o con unit\u00e0 diverse non sono inclusi. Puoi disattivare questa mail da Impostazioni \u2192 Report mensile dei rincari.</p>\n  </div></body></html>`;\n  return { oggetto: `${r.ristorante}: rincari di ${mese}${piu > 0 ? ` (+${eur(piu)})` : ''}`, html };\n}\n\nreturn $input.all().filter((i) => (i.json.destinatari ?? []).length).map((i) => ({ json: { ...componi(i.json), a: i.json.destinatari.join(',') } }));\n";

const ogniMese = trigger({
  type: 'n8n-nodes-base.scheduleTrigger', version: 1.2,
  config: { name: 'Giorno 1 alle 8:00', parameters: { rule: { interval: [{ field: 'cronExpression', expression: '0 8 1 * *' }] } } }
});
const prova = trigger({ type: 'n8n-nodes-base.manualTrigger', version: 1, config: { name: 'Prova sul demo (solo a Opic)' } });

const daInviare = node({
  type: 'n8n-nodes-base.httpRequest', version: 4.2,
  config: { name: 'Report da inviare', parameters: { method: 'POST', url: BASE + '/rest/v1/rpc/report_rincari_da_inviare', authentication: 'predefinedCredentialType', nodeCredentialType: 'supabaseApi',
    sendBody: true, specifyBody: 'json', jsonBody: '{}', options: {} }, credentials: { supabaseApi: SUPABASE } }
});
const reportDemo = node({
  type: 'n8n-nodes-base.httpRequest', version: 4.2,
  config: { name: 'Report del demo', parameters: { method: 'POST', url: BASE + '/rest/v1/rpc/report_rincari', authentication: 'predefinedCredentialType', nodeCredentialType: 'supabaseApi',
    sendBody: true, specifyBody: 'json', jsonBody: JSON.stringify({ p_ristorante_id: DEMO }), options: {} }, credentials: { supabaseApi: SUPABASE } }
});
const destProva = node({
  type: 'n8n-nodes-base.code', version: 2,
  config: { name: 'Destinatario di prova', parameters: { jsCode: "return $input.all().map((i) => ({ json: { ...i.json, ristorante: 'Osteria di esempio (PROVA)', destinatari: ['teamopicai@gmail.com'] } }));" } }
});
const componi = node({ type: 'n8n-nodes-base.code', version: 2, config: { name: 'Componi mail', parameters: { jsCode: CODICE } } });
const invia = node({
  type: 'n8n-nodes-base.gmail', version: 2.1,
  config: { name: 'Invia con Gmail', parameters: { resource: 'message', operation: 'send', sendTo: expr('{{ $json.a }}'), subject: expr('{{ $json.oggetto }}'),
    emailType: 'html', message: expr('{{ $json.html }}'), options: { appendAttribution: false } }, credentials: { gmailOAuth2: GMAIL } }
});

export default workflow('kitchen-os-report-rincari', 'Kitchen OS: report mensile rincari')
  .add(ogniMese).to(daInviare).to(componi).to(invia)
  .add(prova).to(reportDemo).to(destProva).to(componi);
