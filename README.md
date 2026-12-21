# Private Messenger

A privacy-first, Zangi-inspired cross-platform messenger for Android and iOS. The project is built on the main branch.

## Product goals
- Account creation and sign-in using a generated unique Messenger ID plus password; no phone number or personal email is required.
- Private one-to-one text messaging with realtime updates.
- A foundation for voice/video calling using WebRTC.
- Optional Android floating chat shortcut only where permissions and platform policy allow it.
- iOS notifications and supported system-call integration rather than an always-on cross-app overlay.
- Secure-by-default database access, documented configuration, and automated checks.

## Current implementation
- Flutter client foundation and ID/password onboarding UI.
- Supabase Edge Function for creating an account with a server-generated Messenger ID.
- Supabase PostgreSQL schema, RLS policies, direct-conversation RPCs, and message Realtime setup.
- Inbox, direct chat creation, and realtime text-message UI.
- GitHub Actions workflow for Flutter static analysis and tests.

This is still an early prototype. Voice/video calling, end-to-end encryption, cross-device recovery, attachments, push notifications, and release signing are not complete. Do not use it for sensitive conversations until E2EE and independent security review are complete.

## Setup

1. Install Flutter stable and the Android toolchain. Building/signing iOS requires macOS and Xcode.
2. Create a Supabase project and configure its project URL and publishable/anon key for the mobile app.
3. Apply all migrations in supabase/migrations in lexical order using the Supabase SQL editor or Supabase CLI.
4. Deploy the registration Edge Function with the command: supabase functions deploy register.
5. Ensure the Supabase Auth settings permit the function-created, confirmed internal alias accounts. The alias domain is reserved and is not a contact email. Test this in a disposable Supabase project before real use.
6. Run flutter pub get, then flutter run with SUPABASE_URL and SUPABASE_ANON_KEY supplied using Dart defines.
7. Enable Realtime for the messages table if your project configuration does not automatically include it, then run flutter analyze --fatal-infos and flutter test.

Never place the Supabase service-role key in Flutter, the repository, or a client-side build variable. The Edge Function uses it only on the server.

## Security status
- User-facing login is Messenger ID + password; no phone number/email is required.
- The current account system does not yet support secure cross-device recovery, account deletion, or device revocation.
- Message bodies are stored as plaintext in the database; they are not end-to-end encrypted.
- Public launch requires registration/login rate limits, anti-enumeration protections, moderation/reporting, privacy/retention flows, monitoring, and independent security review.
- STUN/TURN traffic, storage, and production infrastructure may incur costs.

See docs/ROADMAP.md, docs/ARCHITECTURE.md, and docs/SECURITY.md.
