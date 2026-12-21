# Human decisions and external setup required

This file tracks blockers that cannot be responsibly resolved by guessing.

## 1. End-to-end encryption library license

Messages currently travel as plaintext in the database. Before calling this app private or launching it, we must integrate a reviewed Signal-Protocol-compatible implementation with durable secure stores, key verification, and protocol tests.

One candidate, the current libsignal Dart wrapper, is documented as AGPL-3.0; its package notes that the underlying bundled Signal library has its own AGPL terms and that the wrapper's app-store permission does not automatically extend to that underlying library. Sources: https://pub.dev/packages/libsignal and https://github.com/signalapp/libsignal.

**Decision needed:** Is the project intended to be fully open-source under a copyleft license such as AGPL, or must it use a permissive/commercially compatible license? Do not add the library or claim E2EE until this is resolved and the chosen implementation's storage and security requirements are met.

## 2. Supabase project

The repository contains migrations and Edge Functions, but no live backend is connected. Connect the Supabase integration in ChatGPT or create a Supabase project manually. Then apply migrations 0001 through 0006 and deploy the register and turn-credentials functions. Verify that the reserved internal email alias works with the project's Auth configuration.

Never paste a service-role key into chat or commit it. Only the publishable/anon key belongs in the mobile build configuration.

## 3. TURN relay

The app can request expiring TURN credentials, but it cannot provision a relay. Configure a coturn-compatible provider/server, then set TURN_URLS and TURN_SHARED_SECRET as Supabase function secrets. Without TURN, calls may fail on restrictive mobile networks.

## 4. Build verification

A GitHub Actions workflow is committed, but the connected GitHub integration currently reports no workflow runs or status checks for the latest commit. Open the repository's Actions tab, enable Actions if prompted, and manually run Flutter CI. Resolve any failures before calling the app buildable.

## 5. Release-only verification

Physical Android and iOS tests, camera/microphone permissions, APNs/FCM push setup, iOS signing, and app-store distribution require device/account setup that cannot be truthfully verified from this repository alone.
