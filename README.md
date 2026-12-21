# Private Messenger

A privacy-first, Zangi-inspired messenger for Android and iOS. The project is being built in public with a main-branch-only workflow.

## Product goals

- Account creation and sign-in using a generated unique Messenger ID; no phone number required.
- Private one-to-one text messaging with live updates.
- A foundation for voice/video calling using WebRTC.
- Android-only optional floating chat shortcut where Android permissions and platform policy allow it.
- iOS-native notifications and call experiences instead of an always-on cross-app overlay (iOS does not permit general-purpose overlays over other apps).
- Secure-by-default database access, documented configuration, and automated checks.

## Current implementation status

This repository is being initialized. The first milestone is a runnable Flutter client foundation, Supabase schema and row-level security, and CI checks. Voice/video calling and end-to-end encryption must not be represented as complete until their implementation and security testing are finished.

## Stack

- Flutter / Dart mobile client
- Supabase Auth, PostgreSQL, Row Level Security and Realtime
- WebRTC for planned peer-to-peer calling; TURN relay configuration is required for reliable calls across restrictive networks
- GitHub Actions for static checks

## Local setup

1. Install Flutter stable and the Android toolchain. For iOS builds, a Mac with Xcode is required.
2. Create a Supabase project.
3. Apply SQL files in `supabase/migrations` in lexical order using the Supabase SQL editor or Supabase CLI.
4. Supply the Supabase project URL and **publishable/anon** key through Dart defines. Never put a service-role key in the app.
5. Run `flutter pub get`, then `flutter analyze` and `flutter test`.

Example:

```sh
flutter run --dart-define=SUPABASE_URL=https://YOUR_PROJECT.supabase.co --dart-define=SUPABASE_ANON_KEY=YOUR_PUBLIC_ANON_KEY
```

## Security notes

- Never commit API secrets, service-role keys, private signing keys, TURN credentials, or real user data.
- Client access is restricted by PostgreSQL RLS; do not disable RLS to make the app appear to work.
- The initial messaging foundation is not yet end-to-end encrypted. Do not use it for highly sensitive conversations until E2EE is implemented and independently reviewed.
- Public production launch requires abuse controls, rate limits, account recovery design, privacy policy, retention/deletion handling, monitoring, and incident response.

## License

No license has been selected yet. Until one is added, all rights are reserved by default.