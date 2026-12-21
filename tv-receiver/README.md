# DroidPad TV Receiver — Android / Fire TV

Native TV-side companion. It advertises _droidpad._udp.local. using Android Network Service Discovery (NSD), displays a rotating six-digit pairing code, receives authenticated local UDP packets, and shows current input state.

## Build
Open this folder in Android Studio, or run Gradle 8.9 with JDK 17:
- gradle :app:assembleDebug

Application id: com.droidpad.receiver. minSdk 23. Fire TV is the first target. Java and Kotlin compile targets are both JDK 17.

## Pairing and input
- TV displays a short-lived six-digit pairing code.
- Phone pairs using fresh client and server nonces.
- Both sides derive a session key with HMAC-SHA256; every input packet is authenticated.
- Receiver rejects invalid MACs, wrong sessions and stale sequence numbers.
- A 2.5 second receive timeout clears the active session.

## Important platform boundary
The current receiver validates and displays controller input. A normal third-party Fire TV / Android TV app cannot inject arbitrary gamepad events into every unrelated game: Android input injection APIs are privileged. A supported game integration SDK and per-game compatibility testing are required for actual gameplay in third-party titles. Do not claim universal game compatibility.

## Current status
Native receiver foundation and pairing protocol are implemented in source. Build, install, pairing and packet round-trip still need verification on a real Fire TV / Android TV device.