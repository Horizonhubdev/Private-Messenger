# Private Messenger

A privacy-first, Zangi-inspired cross-platform messenger for Android and iOS. Development uses the main branch.

## Product goals
- Account creation and sign-in using a generated unique Messenger ID plus password; no phone number or personal email is required.
- Private one-to-one text messaging with realtime updates.
- Initial WebRTC voice/video call screen and signaling.
- Optional Android floating chat shortcut only where permissions and platform policy allow it.
- iOS notifications and supported system-call integration rather than an always-on cross-app overlay.
- Secure-by-default database access, documented configuration, and automated checks.

## Current implementation
- Flutter client foundation, Messenger ID/password onboarding, profile editing, and sign-out.
- Supabase Edge Function for creating an account with a server-generated Messenger ID and a basic per-IP registration rate limit.
- Supabase PostgreSQL schema, RLS policies, direct-conversation RPCs, and message Realtime setup.
- Inbox, direct chat creation, and realtime text-message UI.
- Initial WebRTC signaling tables/RPCs, voice/video UI, and an in-app incoming-call prompt while the app is running.
- GitHub Actions workflow for Flutter analysis, tests, and Android debug APK build.

This is an early prototype, not a complete Zangi replacement. End-to-end encryption, reliable TURN relay, background/terminated-state calls, push notifications, cross-device recovery, attachments, and release signing are not complete. Do not use it for sensitive conversations until E2EE and independent security review are complete.

## Setup
1. Install Flutter stable and the Android toolchain. Building/signing iOS requires macOS and Xcode.
2. Generate native platform files and call permissions by running: bash tool/bootstrap_platforms.sh.
3. Create a Supabase project and configure its project URL and publishable/anon key for the mobile app.
4. Apply all migrations in supabase/migrations in lexical order using the Supabase SQL editor or Supabase CLI.
5. Deploy the registration Edge Function with: supabase functions deploy register.
6. Verify in a disposable Supabase project that the reserved internal alias accounts work with your Auth configuration. The alias domain is not a contact email.
7. Run flutter pub get, then run Flutter with SUPABASE_URL and SUPABASE_ANON_KEY supplied using Dart defines.
8. Run flutter analyze --fatal-infos and flutter test. GitHub Actions is configured to generate platform scaffolding and build an Android debug APK.

Never place the Supabase service-role key in Flutter, the repository, or a client-side build variable. The Edge Function uses it only on the server.

## Security status
- User-facing login is Messenger ID + password; no phone number/email is required.
- Cross-device recovery, account deletion, and device revocation are not implemented.
- Message bodies are stored as plaintext in the database; they are not end-to-end encrypted.
- Calls use public STUN only and are not verified across real mobile networks. Production calls need TURN, short-lived credentials, and background call handling.
- Public launch requires stronger abuse controls, privacy/retention flows, monitoring, and independent security review.
- TURN traffic, storage, and production infrastructure may incur costs.

See docs/ROADMAP.md, docs/ARCHITECTURE.md, and docs/SECURITY.md.
