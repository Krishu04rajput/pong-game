# DroidPad Local Protocol v1

## Discovery
Receiver advertises DNS-SD service _droidpad._udp.local. with service name DroidPad TV and UDP port 47777.

## Pairing
1. TV displays a six-digit pairing code.
2. Phone discovers the TV using mDNS and sends pair_request with a fresh client nonce and HMAC-SHA256(pairingCode, client:clientNonce); the six-digit code itself is never sent.
3. TV generates a fresh server nonce and random session ID.
4. Both sides derive a session key: HMAC-SHA256(key=pairingCode, message=clientNonce|serverNonce|sessionId).
5. TV proves possession with HMAC-SHA256(sessionKey, server:sessionId). Phone verifies before sending input.
6. TV rotates the pairing code after successful pairing.

## Authenticated input
Phone creates a compact JSON body with protocol version, session, monotonically increasing sequence, timestamp, pressed controls and two stick vectors. It sends an outer UDP envelope containing body and HMAC-SHA256(sessionKey, body). Receiver validates MAC, session and increasing sequence before accepting input. Datagram size is capped at 1200 bytes.

## Disconnect safety
Controller sends updates at approximately 30 Hz. If no valid packet arrives for 2.5 seconds, receiver invalidates the session and releases its active input state. Phone should send a neutral snapshot before a normal disconnect.

## Transport
UDP remains local-only. No Vercel function, cloud database, or internet relay sits between phone and TV during play.

## Security note
HMAC authenticates packets but does not encrypt their contents. The pairing code is short-lived and must only be displayed on the TV. Do not reuse it as an account password or persistent credential.