// Nodo Code di n8n: trasforma il risultato di report_rincari_da_inviare in una mail HTML.
// Input: item.json = { ristorante, mese, mese_precedente, pagato_in_piu_eur, prodotti_rincarati, prodotti_confrontati, top[], destinatari[] }
const APP = 'https://flusso-alpha-khaki.vercel.app';
const MESI = ['gennaio','febbraio','marzo','aprile','maggio','giugno','luglio','agosto','settembre','ottobre','novembre','dicembre'];
const nomeMese = (ym) => { const [a, m] = ym.split('-'); return `${MESI[Number(m) - 1]} ${a}`; };
const eur = (n) => Number(n).toLocaleString('it-IT', { style: 'currency', currency: 'EUR' });
const esc = (s) => String(s ?? '').replace(/[&<>"']/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' })[c]);

function componi(r) {
  const mese = nomeMese(r.mese), prima = nomeMese(r.mese_precedente);
  const piu = Number(r.pagato_in_piu_eur);
  const righe = r.top.map((p) => `<tr>
    <td style="padding:10px 8px;border-bottom:1px solid #eee"><b>${esc(p.prodotto)}</b><br><span style="color:#777;font-size:12px">${esc(p.fornitore)}</span></td>
    <td style="padding:10px 8px;border-bottom:1px solid #eee;text-align:right;white-space:nowrap">${eur(p.prezzo_prima)} → <b>${eur(p.prezzo_ora)}</b><br><span style="color:#777;font-size:12px">al ${esc(p.unita)}</span></td>
    <td style="padding:10px 8px;border-bottom:1px solid #eee;text-align:right;color:#b4472f;white-space:nowrap"><b>+${String(p.diff_pct).replace('.', ',')}%</b><br><span style="font-size:12px">+${eur(p.diff_eur)}</span></td></tr>`).join('');
  const testo = piu > 0
    ? `A ${mese} hai pagato <b style="color:#b4472f">${eur(piu)} in più</b> rispetto a ${prima} per gli stessi prodotti.`
    : `A ${mese} non hai pagato di più rispetto a ${prima} per gli stessi prodotti.`;
  const html = `<!doctype html><html><body style="margin:0;background:#f4f1ec;font-family:Helvetica,Arial,sans-serif;color:#222">
  <div style="max-width:600px;margin:0 auto;padding:24px">
    <p style="font-size:12px;letter-spacing:2px;color:#c58a4a;margin:0 0 8px">KITCHEN OS · REPORT RINCARI</p>
    <h1 style="font-size:22px;margin:0 0 4px">${esc(r.ristorante)}</h1>
    <p style="color:#777;margin:0 0 20px">${mese.charAt(0).toUpperCase() + mese.slice(1)} rispetto a ${prima}</p>
    <div style="background:#fff;border-radius:10px;padding:20px;margin-bottom:16px">
      <p style="font-size:17px;line-height:1.5;margin:0">${testo}</p>
      <p style="color:#777;font-size:13px;margin:10px 0 0">${r.prodotti_rincarati} prodotti rincarati su ${r.prodotti_confrontati} confrontati.</p>
    </div>
    ${r.top.length ? `<div style="background:#fff;border-radius:10px;padding:8px 12px 4px">
      <p style="font-weight:bold;margin:12px 8px">I ${r.top.length} prodotti rincarati di più</p>
      <table style="width:100%;border-collapse:collapse;font-size:14px">${righe}</table></div>` : ''}
    <p style="text-align:center;margin:24px 0"><a href="${APP}/anomalie" style="background:#c58a4a;color:#111;text-decoration:none;padding:12px 22px;border-radius:8px;font-weight:bold">Apri il dettaglio in Kitchen OS</a></p>
    <p style="color:#999;font-size:11px;line-height:1.5">Confronto del prezzo unitario medio dello stesso prodotto, dello stesso fornitore e con la stessa unità di misura. Prodotti nuovi o con unità diverse non sono inclusi. Puoi disattivare questa mail da Impostazioni → Report mensile dei rincari.</p>
  </div></body></html>`;
  return { oggetto: `${r.ristorante}: rincari di ${mese}${piu > 0 ? ` (+${eur(piu)})` : ''}`, html };
}

if (typeof $input !== 'undefined') {
  return $input.all().filter((i) => (i.json.destinatari ?? []).length).map((i) => ({ json: { ...componi(i.json), a: i.json.destinatari.join(',') } }));
} else { module.exports = { componi }; }
