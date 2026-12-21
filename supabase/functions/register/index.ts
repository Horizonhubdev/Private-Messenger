import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
  "Content-Type": "application/json",
};

function response(status: number, body: Record<string, unknown>) {
  return new Response(JSON.stringify(body), { status, headers: corsHeaders });
}

function newMessengerId(): string {
  // 80 random bits substantially reduce collisions as the user base grows.
  const bytes = crypto.getRandomValues(new Uint8Array(10));
  return "PM-" + Array.from(bytes, (byte) => byte.toString(16).padStart(2, "0")).join("").toUpperCase();
}

async function digestIp(ip: string, secret: string): Promise<string> {
  const digest = await crypto.subtle.digest("SHA-256", new TextEncoder().encode(secret + ":" + ip));
  return Array.from(new Uint8Array(digest), (byte) => byte.toString(16).padStart(2, "0")).join("");
}

Deno.serve(async (request: Request) => {
  if (request.method === "OPTIONS") return new Response("ok", { headers: corsHeaders });
  if (request.method !== "POST") return response(405, { error: "Method not allowed" });

  let body: { password?: unknown };
  try { body = await request.json(); } catch { return response(400, { error: "Invalid request body" }); }
  const password = body.password;
  if (typeof password !== "string" || password.length < 12 || password.length > 128) {
    return response(400, { error: "Choose a password between 12 and 128 characters." });
  }

  const url = Deno.env.get("SUPABASE_URL");
  const serviceKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY");
  if (!url || !serviceKey) return response(500, { error: "Account service is not configured." });

  const sourceIp = request.headers.get("cf-connecting-ip")
    ?? request.headers.get("x-real-ip")
    ?? request.headers.get("x-forwarded-for")?.split(",")[0].trim();
  if (!sourceIp) return response(503, { error: "Account creation is temporarily unavailable. Please try again later." });

  const admin = createClient(url, serviceKey, { auth: { autoRefreshToken: false, persistSession: false } });
  const ipHash = await digestIp(sourceIp, serviceKey);
  const windowStart = new Date(Date.now() - 15 * 60 * 1000).toISOString();
  const { count, error: countError } = await admin.from("registration_attempts")
    .select("id", { count: "exact", head: true }).eq("ip_hash", ipHash).gte("attempted_at", windowStart);
  if (countError) return response(503, { error: "Account creation is temporarily unavailable. Please try again later." });
  if ((count ?? 0) >= 5) return response(429, { error: "Too many registration attempts. Please wait and try again." });
  const { error: insertError } = await admin.from("registration_attempts").insert({ ip_hash: ipHash });
  if (insertError) return response(503, { error: "Account creation is temporarily unavailable. Please try again later." });

  // Opportunistic cleanup keeps the rate-limit table bounded without a scheduled job.
  await admin.from("registration_attempts").delete().lt("attempted_at", new Date(Date.now() - 24 * 60 * 60 * 1000).toISOString());

  for (let attempt = 0; attempt < 5; attempt++) {
    const messengerId = newMessengerId();
    const emailAlias = messengerId.toLowerCase() + "@accounts.private-messenger.invalid";
    const { error } = await admin.auth.admin.createUser({
      email: emailAlias,
      password,
      email_confirm: true,
      user_metadata: { messenger_id: messengerId },
    });
    if (!error) return response(201, { messenger_id: messengerId });
    if (!/already|exists|duplicate/i.test(error.message)) {
      return response(500, { error: "Could not create an account. Please try again later." });
    }
  }
  return response(503, { error: "Could not allocate an ID. Please try again." });
});
