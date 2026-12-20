import { NextResponse, type NextRequest } from "next/server";
import { cookies } from "next/headers";
import { supabaseServer } from "@/lib/supabase";

// Demo pubblica: entra senza login nell'"Osteria di esempio" con un utente in SOLA LETTURA.
// Le credenziali stanno solo nelle variabili d'ambiente di Vercel (DEMO_EMAIL, DEMO_PASSWORD).
// Il ruolo sola_lettura è imposto dal database: nessuna modifica è possibile, qualunque cosa faccia il visitatore.
export async function GET(req: NextRequest) {
  const base = new URL("/", req.url);
  const email = process.env.DEMO_EMAIL, password = process.env.DEMO_PASSWORD;
  if (!email || !password) return NextResponse.redirect(new URL("/login?errore=" + encodeURIComponent("La demo non è ancora attiva"), req.url));
  const supabase = await supabaseServer();
  await supabase.auth.signOut();
  const { data, error } = await supabase.auth.signInWithPassword({ email, password });
  if (error || !data.user) return NextResponse.redirect(new URL("/login?errore=" + encodeURIComponent("Demo momentaneamente non disponibile"), req.url));
  const { data: m } = await supabase.from("membri_ristorante").select("ristorante_id").eq("user_id", data.user.id).limit(1).maybeSingle<{ ristorante_id: string }>();
  if (m) (await cookies()).set("pg_sede", m.ristorante_id, { path: "/", maxAge: 60 * 60 * 24, sameSite: "lax", httpOnly: true });
  return NextResponse.redirect(base);
}
