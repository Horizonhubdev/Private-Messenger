# Supabase Edge Functions

## Register account
Deploy with the Supabase CLI: supabase functions deploy register.

The function uses Supabase-provided SUPABASE_URL and SUPABASE_SERVICE_ROLE_KEY secrets at runtime. Never copy the service-role key into Flutter, GitHub variables exposed to builds, or this repository.

The function creates an Auth user with a generated internal email alias that is never shown to the user. The visible credential is Messenger ID plus password. The alias uses the reserved .invalid domain and is not a contact email address. The function applies a basic per-source-IP rate limit using a keyed digest and stores no raw IP address.

Before a public launch, test the rate limit behind the real gateway, consider distributed abuse controls, monitor registration failures, add account deletion and password recovery, and verify that the actual Supabase Auth configuration accepts the reserved alias domain. Keep registration disabled through direct public Auth sign-up; the Edge Function is the intended account creation path.
