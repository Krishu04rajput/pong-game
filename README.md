# DroidPad

Cross-platform virtual game controller for Android and iOS, with a native Fire TV / Android TV receiver.

## Current implementation
- Flutter landscape controller UI with multitouch buttons and dual analog sticks.
- mDNS/DNS-SD discovery for receivers advertising _droidpad._udp.local.
- Six-digit TV pairing code and HMAC-SHA256 authenticated UDP session.
- Approximately 30 Hz controller updates sent directly over the local network.
- Kotlin Android TV receiver: advertises its service, displays a rotating pairing code, validates paired input packets, rejects stale sequence numbers, and clears the session after a 2.5 second timeout.
- Vercel-hosted public dashboard.

## Run the phone app
Install Flutter stable, then:
```bash
cd mobile
flutter create --platforms=android,ios --project-name=droidpad --org=com.droidpad .
flutter pub get
flutter run
```
On iOS, add Local Network permission and Bonjour service _droidpad._udp. to Runner/Info.plist. Android requires INTERNET, ACCESS_NETWORK_STATE and CHANGE_WIFI_MULTICAST_STATE permissions.

## Build the TV receiver
Open tv-receiver/ in Android Studio and build the app module, or use Gradle 8.9 with JDK 17:
```bash
cd tv-receiver
gradle :app:assembleDebug
```
Install the receiver on Fire TV / Android TV and leave it open. The pairing code appears on the TV. Both devices must use the same Wi-Fi network with client isolation disabled.

## Web dashboard
Live: https://droidpad-krishna-rajputs-projects.vercel.app
Source: https://github.com/Krishu04rajput/pong-game
Vercel is linked to this repository and builds web-dashboard from main.

## Network architecture
- Discovery: mDNS DNS-SD, service _droidpad._udp.local.
- Transport: authenticated UDP datagrams on the receiver's advertised port.
- Pairing: one-time six-digit code, fresh nonces, derived session key and HMAC-SHA256 packet authentication.
- Disconnect: receiver invalidates the session after 2.5 seconds without valid packets.
- Cloud: Vercel hosts the dashboard and future bootstrap/account features only. Live gameplay packets never pass through Vercel.

## Compatibility boundary
The receiver currently validates and displays controller input. It does not inject gamepad events into arbitrary third-party games. Android restricts global input injection for ordinary apps. A supported game integration SDK and real-device/game compatibility testing are still required before claiming gameplay support across all titles.

## Repository layout
- mobile/ — Flutter phone controller
- tv-receiver/ — Kotlin Fire TV / Android TV receiver
- shared/protocol/ — packet and security protocol
- web-dashboard/ — Vercel dashboard
- docs/ — architecture and milestones
