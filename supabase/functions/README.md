# Supabase Edge Functions

## Register account
Deploy with: supabase functions deploy register.

The function uses Supabase-provided SUPABASE_URL and SUPABASE_SERVICE_ROLE_KEY secrets at runtime. It creates a user with a generated internal email alias that is never shown to the user. The visible credential is Messenger ID plus password. The alias uses the reserved .invalid domain and is not a contact email address. A basic per-source-IP rate limit stores a keyed digest, not the raw IP.

## TURN credentials
Deploy with: supabase functions deploy turn-credentials.

Configure TURN_URLS as a comma-separated list of TURN/TURNS URLs and TURN_SHARED_SECRET as the shared secret configured on a coturn-compatible relay. The function authenticates the caller, derives a short-lived username and HMAC-SHA1 credential, and returns them to the client. Do not set these values in Flutter or commit them to Git. A working TURN relay is not included in this repository and may incur costs.

Before public launch, verify the reserved alias domain against your actual Supabase Auth settings, test registration throttling behind the deployed gateway, add account recovery/deletion, and arrange a security review.
