# Architecture

## Current foundation
- Flutter is the shared Android/iOS client.
- Supabase anonymous identities are used only for the initial phone-free prototype.
- PostgreSQL stores profiles, conversations, memberships, and messages.
- Row-level security is enabled for all user-facing tables.
- GitHub Actions runs Dart analysis and tests on pushes and pull requests to main.

## Intended production architecture
1. The mobile client creates and protects device identity keys in Android Keystore / iOS Keychain.
2. Account creation uses a user-visible Messenger ID plus a strong passphrase or carefully designed recovery credential; no phone number is mandatory.
3. A trusted backend validates login, throttles attempts, and issues short-lived sessions. A public account system must not be unauthenticated.
4. The client encrypts message payloads before upload; database rows and push notifications contain no plaintext message content.
5. Realtime distributes encrypted events only to authorized conversation members.
6. WebRTC handles media; authenticated signaling coordinates offers, answers, and ICE. STUN/TURN is required for reliable real-world connectivity.
7. Push notifications wake clients; iOS calls use supported system integrations. Android overlay behavior is optional and permission-gated.

## Non-goals
- Copying Zangi branding, proprietary assets, or private implementation.
- Promising free unlimited production usage. TURN traffic, storage, push infrastructure, and scale can create costs.
