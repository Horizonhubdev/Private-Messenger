# Private Messenger

A privacy-first, Zangi-inspired cross-platform messenger for Android and iOS. Development uses the main branch.

## Current implementation
- Flutter client foundation, Messenger ID/password onboarding, profile editing, and sign-out.
- Supabase Edge Functions for account registration and short-lived TURN credentials.
- PostgreSQL schema, RLS policies, direct-chat RPCs, message Realtime, and call signaling.
- Inbox, direct chat creation, realtime text-message UI, and an initial WebRTC voice/video call screen.
- Basic registration throttling and GitHub Actions workflow for analysis, tests, and Android debug APK build.

This is an early prototype, not a complete Zangi replacement. End-to-end encryption, background/terminated-state calls, push notifications, cross-device recovery, attachments, and release signing are not complete. Do not use it for sensitive conversations until E2EE and independent security review are complete.

## Setup
1. Install Flutter stable and the Android toolchain. Building/signing iOS requires macOS and Xcode.
2. Generate native platform files and call permissions: bash tool/bootstrap_platforms.sh.
3. Create a Supabase project and supply its project URL and publishable/anon key to Flutter using Dart defines.
4. Apply all migrations in supabase/migrations in lexical order.
5. Deploy the Edge Functions: supabase functions deploy register and supabase functions deploy turn-credentials.
6. Configure TURN on a server/provider that supports coturn REST credentials. Set TURN_URLS and TURN_SHARED_SECRET as Supabase function secrets. Never put TURN_SHARED_SECRET in Flutter or GitHub.
7. Verify in a disposable Supabase project that the reserved internal alias accounts work with your Auth configuration. The alias domain is not a contact email.
8. Run flutter pub get, flutter analyze --fatal-infos, and flutter test. GitHub Actions is configured to generate platform scaffolding and build an Android debug APK.

Never place the Supabase service-role key in Flutter, the repository, or a client-side build variable. The Edge Functions use privileged secrets only server-side.

## Security status
- User-facing login is Messenger ID + password; no phone number/email is required.
- Cross-device recovery, account deletion, and device revocation are not implemented.
- Message bodies are stored as plaintext in the database; they are not end-to-end encrypted.
- Calls require a TURN server for reliable connectivity. The code requests short-lived credentials but cannot provision the relay itself.
- Background calls, push notifications, privacy/retention flows, monitoring, and independent security review remain outstanding.
- TURN traffic, storage, and production infrastructure may incur costs.

See docs/ROADMAP.md, docs/ARCHITECTURE.md, docs/SECURITY.md, and docs/DECISIONS_REQUIRED.md for current limitations and the human decisions needed before production.
