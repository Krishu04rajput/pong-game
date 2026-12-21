# DroidPad Android Game Input Bridge

DroidPad Receiver publishes sanitized input snapshots after a packet passes session, HMAC and sequence validation.

Broadcast action: com.droidpad.receiver.INPUT

Extras:
- buttons: String[]
- leftX, leftY: Double in [-1, 1]
- rightX, rightY: Double in [-1, 1]
- sequence: Long

Example receiver registration (AndroidX Core):
```kotlin
private val inputReceiver = object : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        val buttons = intent.getStringArrayExtra("buttons").orEmpty().toSet()
        val leftX = intent.getDoubleExtra("leftX", 0.0).toFloat()
        val leftY = intent.getDoubleExtra("leftY", 0.0).toFloat()
        // Map these values to your own game's input system.
    }
}

ContextCompat.registerReceiver(
    context,
    inputReceiver,
    IntentFilter("com.droidpad.receiver.INPUT"),
    ContextCompat.RECEIVER_EXPORTED
)
```

Unregister the receiver when the game leaves the foreground. Treat incoming broadcasts as input data, clamp axis values, and clear held controls when an empty buttons array arrives. This bridge is for games that intentionally integrate DroidPad; it does not inject events into unrelated third-party games.

The broadcast is currently an integration prototype. A versioned AAR SDK with a safer bound-service API is planned before public release.
