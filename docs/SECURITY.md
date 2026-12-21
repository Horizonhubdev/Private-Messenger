# Security requirements and current limitations

## Current status
This is an early prototype. The first-run flow uses Supabase anonymous authentication. It avoids requesting a phone number or email, but it is not a Zangi-equivalent portable account: recovery and sign-in on another device are not implemented. Messages in the initial schema are stored as ordinary database text and are not end-to-end encrypted.

## Required before real private use
- End-to-end encryption with a reviewed protocol; do not invent cryptography.
- Device-bound private keys stored in Android Keystore / iOS Keychain and never uploaded in plaintext.
- A recovery mechanism that does not let the server impersonate users.
- Strict row-level security and negative tests proving users cannot read or write other conversations.
- Rate limiting, enumeration prevention, spam controls, blocking, reporting, and account/device revocation.
- Secure attachment upload, content handling, quotas, and expiring access URLs.
- Dependency and supply-chain review, secret scanning, logging redaction, backups, and incident response.

## Implementation rules
- Only the Supabase publishable/anon key belongs in a mobile client; never include service-role keys.
- Do not disable RLS to bypass a failing policy.
- Do not log message bodies, access tokens, password material, or private keys.
- Treat WebRTC signaling as untrusted input and authorize every call participant.
- STUN helps discover connectivity; TURN relays media and may incur cost. Use short-lived TURN credentials.
- Apply database migrations in order and test policies with separate user identities before launch.

## Platform limits
Android can offer an optional overlay only after clear user consent and appropriate permissions. iOS does not allow a persistent interactive bubble over arbitrary other apps; use supported notifications and system call integration.
