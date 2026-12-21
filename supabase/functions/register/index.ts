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
  const bytes = crypto.getRandomValues(new Uint8Array(5));
  return "PM-" + Array.from(bytes, (byte) => byte.toString(16).padStart(2, "0")).join("").toUpperCase();
}

Deno.serve(async (request: Request) => {
  if (request.method === "OPTIONS") return new Response("ok", { headers: corsHeaders });
  if (request.method !== "POST") return response(405, { error: "Method not allowed" });

  let body: { password?: unknown };
  try {
    body = await request.json();
  } catch {
    return response(400, { error: "Invalid request body" });
  }

  const password = body.password;
  if (typeof password !== "string" || password.length < 12 || password.length > 128) {
    return response(400, { error: "Choose a password between 12 and 128 characters." });
  }

  const url = Deno.env.get("SUPABASE_URL");
  const serviceKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY");
  if (!url || !serviceKey) return response(500, { error: "Account service is not configured." });

  const admin = createClient(url, serviceKey, {
    auth: { autoRefreshToken: false, persistSession: false },
  });

  // A collision is exceptionally unlikely, but unique IDs are still verified by Auth.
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
      // Do not return internal Auth details to the client.
      return response(500, { error: "Could not create an account. Please try again later." });
    }
  }

  return response(503, { error: "Could not allocate an ID. Please try again." });
});
