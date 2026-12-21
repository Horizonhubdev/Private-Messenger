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

async function makeCredential(secret: string, username: string): Promise<string> {
  const key = await crypto.subtle.importKey("raw", new TextEncoder().encode(secret), { name: "HMAC", hash: "SHA-1" }, false, ["sign"]);
  const signature = await crypto.subtle.sign("HMAC", key, new TextEncoder().encode(username));
  return btoa(String.fromCharCode(...new Uint8Array(signature)));
}

Deno.serve(async (request: Request) => {
  if (request.method === "OPTIONS") return new Response("ok", { headers: corsHeaders });
  if (request.method !== "POST") return response(405, { error: "Method not allowed" });
  const url = Deno.env.get("SUPABASE_URL");
  const anonKey = Deno.env.get("SUPABASE_ANON_KEY");
  const sharedSecret = Deno.env.get("TURN_SHARED_SECRET");
  const turnUrls = (Deno.env.get("TURN_URLS") ?? "").split(",").map((value) => value.trim()).filter(Boolean);
  const authorization = request.headers.get("Authorization");
  if (!url || !anonKey || !authorization) return response(401, { error: "Authentication required" });
  const supabase = createClient(url, anonKey, { global: { headers: { Authorization: authorization } }, auth: { autoRefreshToken: false, persistSession: false } });
  const { data, error } = await supabase.auth.getUser();
  if (error || !data.user) return response(401, { error: "Authentication required" });
  if (!sharedSecret || turnUrls.length === 0) return response(503, { error: "TURN relay is not configured" });

  const expiry = Math.floor(Date.now() / 1000) + 3600;
  const username = `${expiry}:${data.user.id}`;
  const credential = await makeCredential(sharedSecret, username);
  return response(200, {
    expires_at: new Date(expiry * 1000).toISOString(),
    ice_servers: [
      { urls: turnUrls, username, credential },
      { urls: "stun:stun.l.google.com:19302" },
    ],
  });
});
