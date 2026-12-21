# Roadmap

## Milestone 0 — repository foundation
- [x] Establish a main-branch-only repository and project documentation.
- [x] Add Flutter client entry point, configuration handling, and first-run screens.
- [x] Add Supabase schema, row-level security policies, and RPCs.
- [x] Add static CI workflow, tests, and Android debug-build step.
- [ ] Confirm CI actually runs and passes on GitHub.
- [ ] Generate and verify Android/iOS platform projects and permissions on real toolchains.

## Milestone 1 — identity without phone/email
- [x] Add a server-generated Messenger ID plus password account flow.
- [x] Add a registration Edge Function with basic per-IP rate limiting.
- [ ] Verify reserved internal email aliases work with the actual Supabase Auth configuration.
- [ ] Add robust registration/login rate limits, password reset/recovery, and anti-enumeration controls.
- [ ] Add multi-device sessions, device revocation, and identity-key verification.
- [ ] Add secure cross-device recovery; users currently must preserve their ID and password.

## Milestone 2 — contacts and messaging
- [x] Find users by exact Messenger ID through a limited RPC.
- [x] Create one-to-one conversations transactionally.
- [x] Add inbox and direct chat UI.
- [x] Add text-message send/read stream foundation.
- [ ] Verify Realtime, RLS, and cross-user isolation using two real test accounts.
- [ ] Add delivery/read receipts, typing status, message edits/deletes, blocking, reporting, and attachments.

## Milestone 3 — end-to-end encryption
- [ ] Select and integrate a reviewed protocol/library suitable for Flutter and multi-device messaging.
- [ ] Implement per-device identity keys, session establishment, key rotation, and safety-number verification.
- [ ] Encrypt attachments client-side and handle key backup/recovery safely.
- [ ] Add protocol tests and arrange independent security review before sensitive use.

## Milestone 4 — voice and video
- [x] Add initial WebRTC call screen and Supabase signaling tables/RPCs.
- [x] Add in-app incoming-call prompt while the app is running.
- [ ] Test audio/video on physical Android and iOS devices.
- [ ] Configure authenticated TURN relay credentials; current prototype only configures public STUN.
- [ ] Add background/terminated-state incoming-call push and platform call integrations.
- [ ] Test interruptions, Bluetooth, speaker, camera switching, and network handoff.

## Milestone 5 — platform polish and release
- [ ] Android optional floating chat shortcut with explicit permission and policy compliance.
- [ ] iOS notifications and supported system-call experience; no general overlay across other apps.
- [ ] Accessibility, localization, battery/data use, and privacy-reviewed crash reporting.
- [ ] Privacy policy, terms, retention/deletion/export, moderation, and incident response.
- [ ] Android release signing and iOS signing/TestFlight/App Store checks.
- [ ] Load, penetration, dependency, and backup/restore tests.

## Definition of done
A feature is complete only when implementation, automated tests, platform behavior, and failure paths have been checked. A green compile alone does not establish production readiness.
