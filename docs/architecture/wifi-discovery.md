# DroidPad Wi-Fi Discovery and Play Architecture

1. Install/open DroidPad on phone and DroidPad Receiver on TV.
2. Put both devices on the same Wi-Fi network. Guest/client-isolated networks are unsupported.
3. Phone taps Find TVs and browses DNS-SD mDNS service _droidpad._udp.local.
4. Results show TV name, receiver version and pairing state. User selects a TV.
5. TV shows a one-time pairing code and approval prompt. Phone enters code; both sides derive a short-lived session key.
6. Controller sends compact, authenticated UDP input packets directly to TV.
7. Receiver validates packet size, protocol version, session, HMAC, sequence and axis bounds, then forwards state to DroidPad-enabled game integrations.
8. On timeout/disconnect, receiver clears all held controls.

mDNS avoids scanning every address in the subnet and avoids requiring the user to know the TV IP. Some routers disable multicast or isolate Wi-Fi clients; later add manual IP fallback.

Flutter mobile: mDNS discovery, device list, pairing UI, UDP client and controller packet sender.
Android TV receiver: NSD advertisement, pairing UI, UDP server and input SDK.
Vercel: public dashboard, release metadata, optional account and bootstrap endpoints.
Gameplay: direct LAN packets only. Vercel is not involved in button/joystick updates.

Security: explicit TV approval for every new controller; short-lived one-time code; per-session key; authenticate every packet; reject replay; release all controls on disconnect; never expose receiver ports to public internet.