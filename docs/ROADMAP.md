# Roadmap

## Milestone 0 — repository foundation
- [x] Establish a main-branch-only repository and project documentation.
- [x] Add Flutter client entry point, configuration handling, and first-run screen.
- [x] Add initial Supabase schema with row-level security policies.
- [x] Add static CI workflow and basic configuration tests.
- [ ] Generate and validate native Android/iOS projects with the Flutter SDK.
- [ ] Run CI on GitHub and fix issues shown by real logs.

## Milestone 1 — identity without phone/email
- [x] Prototype phone-free first-run identity creation.
- [ ] Implement portable unique-ID + password/passphrase sign-in and secure recovery.
- [ ] Add multi-device sessions, device revocation, and identity-key verification.
- [ ] Add anti-enumeration controls, registration rate limits, and abuse reporting.
- [ ] Do not claim anonymous identities are portable across devices.

## Milestone 2 — contacts and messaging
- [ ] Find users by exact Messenger ID with rate limits and privacy controls.
- [ ] Create one-to-one conversations transactionally.
- [ ] Build inbox, chat screen, pagination, delivery/read receipts, and typing status.
- [ ] Add message edits/deletes, block/report, and attachment upload limits.
- [ ] Add integration tests for access control and concurrent requests.

## Milestone 3 — end-to-end encryption
- [ ] Select a reviewed protocol/library suitable for Flutter and multi-device messaging.
- [ ] Implement per-device identity keys, session establishment, key rotation, and safety-number verification.
- [ ] Encrypt attachments client-side and handle key backup/recovery safely.
- [ ] Add protocol tests and arrange independent security review before sensitive use.

## Milestone 4 — voice and video
- [ ] Implement WebRTC audio/video UI and a call state machine.
- [ ] Add authenticated signaling and expiring call tokens.
- [ ] Configure STUN/TURN; test carrier NATs, Wi-Fi/mobile handoff, and failure recovery.
- [ ] Add Android foreground-service and iOS CallKit/push handling where permitted.
- [ ] Test permissions, interruptions, Bluetooth, speaker, camera switching, and backgrounding.

## Milestone 5 — platform polish and release
- [ ] Android optional floating chat shortcut only with explicit user permission and policy compliance.
- [ ] iOS notification and system-call experience; no general overlay across other apps.
- [ ] Accessibility, localization, battery/data use, and privacy-reviewed crash reporting.
- [ ] Privacy policy, terms, retention/deletion/export, moderation, rate limits, incident response.
- [ ] Android release signing and iOS signing/TestFlight/App Store checks.
- [ ] Load, penetration, dependency, and backup/restore tests.

## Definition of done
A feature is complete only when implementation, automated tests, platform behavior, and failure paths have been checked. A green compile alone does not establish production readiness.
