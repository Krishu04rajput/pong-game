# DroidPad

Cross-platform virtual game controller. This repository is being repurposed from the original Pong prototype for DroidPad development.

## Milestone 01 — Flutter controller prototype
This milestone establishes the Flutter app shell, landscape gamepad UI, local multi-touch input model, and initial tests. Networking, Bluetooth HID, TV receiver input injection, cloud pairing, and persistent layout editing are intentionally not implemented yet.

### Structure
- `mobile/` — Flutter application
- `shared/protocol/` — future shared input protocol
- `tv-receiver/` — future native Kotlin TV receiver
- `web-dashboard/` — future Vercel dashboard
- `docs/` — architecture and milestone notes

### Run locally
Install Flutter stable, then:
```bash
cd mobile
flutter pub get
flutter run
flutter test
```

### Scope and compatibility note
The connection panel is a local UI placeholder. A TV receiver cannot be assumed to inject gamepad events into arbitrary third-party games on every Fire TV / Android TV device. Compatibility must be validated on real hardware and per game.

### Development rule
Complete, build, and validate each milestone before starting the next.
