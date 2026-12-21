# DroidPad Mobile App

## Generate native platform scaffolding
This repository stores Flutter's shared Dart application source. Generate the Android and iOS runner projects once:
```bash
flutter create --platforms=android,ios --project-name=droidpad --org=com.droidpad .
python3 tool/configure_platform_permissions.py
flutter pub get
flutter run
```

## Local network permissions
The phone proves knowledge of the six-digit TV code with an HMAC challenge; the code itself is not sent over Wi-Fi. The permission script adds Android INTERNET, ACCESS_NETWORK_STATE and CHANGE_WIFI_MULTICAST_STATE permissions. On iOS it adds NSLocalNetworkUsageDescription and Bonjour service _droidpad._udp. to Runner/Info.plist. iOS multicast discovery may also require Apple's multicast networking entitlement for the selected distribution profile; test on a physical iPhone/iPad.

## Connect
1. Install and open DroidPad Receiver on the TV.
2. Put phone and TV on the same Wi-Fi network (not a guest network with client isolation).
3. In the controller app, open the Wi-Fi icon and scan.
4. Select DroidPad TV, enter the six-digit code displayed on the TV, and tap Pair & Connect.

The receiver currently authenticates and displays input packets. A game integration API and per-game testing are still needed before arbitrary third-party games can be controlled.
