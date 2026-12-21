# Supabase Edge Functions

## Register account
Deploy the register function with the Supabase CLI:

    supabase functions deploy register

The function uses the Supabase-provided SUPABASE_URL and SUPABASE_SERVICE_ROLE_KEY secrets at runtime. Never copy the service-role key into Flutter, a GitHub variable exposed to builds, or this repository.

The registration endpoint creates an Auth user with a generated internal email alias that is never shown to the user. The visible account credential is the Messenger ID plus password. The alias uses the reserved .invalid domain and is not a contact email address.

Before a public launch, add server-side per-IP/device registration rate limits, monitoring, abuse controls, password policy tests, and an account deletion flow. Verify in a real Supabase project that your Auth configuration accepts the reserved alias domain and that email confirmation remains disabled for this server-created user path.
