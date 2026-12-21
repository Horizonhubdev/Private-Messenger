# Security requirements and current limitations

## Current status
The visible account credentials are a generated Messenger ID plus password; no phone number or personal email is requested. The registration Edge Function creates an internal Auth account using a reserved .invalid email alias. This design still relies on Supabase Auth internally and must be validated against a real project before use. Cross-device recovery, account deletion, and device revocation are not implemented.

The current chat implementation stores message bodies as ordinary database text. It is **not end-to-end encrypted** and must not be used for highly sensitive conversations.

## Required before real private use
- End-to-end encryption using a reviewed protocol/library; do not invent cryptography.
- Device-bound private keys stored in Android Keystore / iOS Keychain and never uploaded in plaintext.
- A recovery mechanism that does not let the server impersonate users.
- Strict row-level security and negative tests proving users cannot read or write other conversations.
- Robust login and registration rate limits, anti-enumeration protections, spam controls, blocking, reporting, and account/device revocation.
- Secure attachment upload, client-side encryption, content handling, quotas, and expiring access URLs.
- Dependency and supply-chain review, secret scanning, logging redaction, backups, and incident response.

## Implementation rules
- Only the Supabase publishable/anon key belongs in a mobile client; never include service-role keys.
- The register Edge Function uses the service-role key only server-side. Never expose it in Flutter, GitHub build variables, or this repository.
- Do not disable RLS to bypass a failing policy.
- Do not log message bodies, access tokens, password material, or private keys.
- Treat WebRTC signaling as untrusted input and authorize every call participant.
- The current call prototype uses public STUN only. Reliable production calls need a TURN relay with short-lived credentials; relay traffic may cost money.
- Apply database migrations in order and test policies with separate user identities before launch.

## Platform limits
Android can offer an optional overlay only after clear user consent and appropriate permissions. iOS does not allow a persistent interactive bubble over arbitrary other apps; use supported notifications and system call integration.
