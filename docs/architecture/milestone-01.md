# Milestone 01 — Controller UI

## Goal
Validate controller ergonomics and local input semantics before networking.

## Input model
- Each analog stick is an independent normalized vector in [-1, 1].
- Positive Y means up in the logical controller model.
- Buttons have stable string identifiers.
- Stick widgets track their own pointer IDs.
- Button widgets track active pointer IDs and allow concurrent holds.
- Stick release returns that stick to neutral.
- Dead-zone and sensitivity are applied before values are stored.

## Acceptance criteria
1. Both sticks move independently and return to neutral on release.
2. Multiple controls can remain pressed concurrently.
3. Pointer cancellation releases its control.
4. Tests cover independent sticks, simultaneous buttons, and dead-zone behavior.
5. No network or universal TV compatibility claims are made.

## Known gaps
- Persistent draggable layout editing is not implemented; current toggle is a placeholder.
- Sensitivity and dead-zone UI is not implemented yet.
- Flutter tests and device layout validation must be run in a Flutter-enabled environment.
