package com.droidpad.receiver

import android.app.Activity
import android.os.Bundle
import android.graphics.Color
import android.view.Gravity
import android.widget.LinearLayout
import android.widget.TextView
import android.net.nsd.NsdManager
import android.net.nsd.NsdServiceInfo
import org.json.JSONObject
import java.net.DatagramPacket
import java.net.DatagramSocket
import java.net.InetAddress
import java.security.SecureRandom
import java.util.UUID
import java.util.concurrent.Executors

class MainActivity : Activity() {
    private val port = 47777
    private lateinit var status: TextView
    private lateinit var pinView: TextView
    private lateinit var inputView: TextView
    private lateinit var nsd: NsdManager
    private var registration: NsdManager.RegistrationListener? = null
    private var socket: DatagramSocket? = null
    private var running = false
    private var pin = ""
    private var activeSession = ""
    private var lastSequence = 0L
    private val executor = Executors.newSingleThreadExecutor()

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        window.decorView.setBackgroundColor(Color.rgb(8, 13, 20))
        val root = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            gravity = Gravity.CENTER
            setPadding(40, 24, 40, 24)
        }
        fun label(value: String, size: Float, color: Int, bold: Boolean = false) =
            TextView(this).apply {
                text = value; textSize = size; setTextColor(color)
                gravity = Gravity.CENTER
                if (bold) setTypeface(null, android.graphics.Typeface.BOLD)
                setPadding(0, 10, 0, 10)
            }
        root.addView(label("D R O I D P A D   R E C E I V E R", 22f, Color.rgb(85,230,217), true))
        root.addView(label("Keep this screen open while connecting your phone.", 14f, Color.LTGRAY))
        pinView = label("PAIRING CODE\n------", 34f, Color.WHITE, true)
        root.addView(pinView)
        status = label("Starting local receiver…", 16f, Color.rgb(85,230,217))
        root.addView(status)
        inputView = label("Waiting for controller input", 13f, Color.GRAY)
        root.addView(inputView)
        root.addView(label("This receiver accepts DroidPad protocol input for compatible games. It cannot inject controls into every third-party TV game.", 12f, Color.LTGRAY))
        setContentView(root)
        nsd = getSystemService(NSD_SERVICE) as NsdManager
        startReceiver()
    }

    private fun startReceiver() {
        pin = (100000 + SecureRandom().nextInt(900000)).toString()
        pinView.text = "PAIRING CODE\n$pin"
        running = true
        executor.execute {
            try {
                val server = DatagramSocket(port)
                socket = server
                runOnUiThread { status.text = "Discoverable on this Wi-Fi · UDP $port" }
                registerService()
                val buffer = ByteArray(2048)
                while (running) {
                    val packet = DatagramPacket(buffer, buffer.size)
                    server.receive(packet)
                    val message = JSONObject(String(packet.data, 0, packet.length, Charsets.UTF_8))
                    when (message.optString("type")) {
                        "pair_request" -> {
                            if (message.optString("code") == pin) {
                                activeSession = UUID.randomUUID().toString()
                                lastSequence = 0
                                val reply = JSONObject().put("type", "pair_ok").put("session", activeSession)
                                val bytes = reply.toString().toByteArray()
                                server.send(DatagramPacket(bytes, bytes.size, packet.address, packet.port))
                                runOnUiThread { status.text = "Phone paired · session active" }
                            }
                        }
                        "input" -> {
                            val seq = message.optLong("seq", -1)
                            if (message.optString("session") == activeSession && seq > lastSequence) {
                                lastSequence = seq
                                val buttons = message.optJSONArray("buttons")
                                val names = mutableListOf<String>()
                                if (buttons != null) for (i in 0 until buttons.length()) names.add(buttons.optString(i))
                                runOnUiThread { inputView.text = "Buttons: ${names.joinToString(" · ").ifEmpty { "none" }}\nPacket #$seq" }
                            }
                        }
                    }
                }
            } catch (e: Exception) {
                if (running) runOnUiThread { status.text = "Receiver error: ${e.message}" }
            }
        }
    }

    private fun registerService() {
        val info = NsdServiceInfo().apply {
            serviceName = "DroidPad TV"
            serviceType = "_droidpad._udp."
            port = this@MainActivity.port
        }
        registration = object : NsdManager.RegistrationListener {
            override fun onServiceRegistered(serviceInfo: NsdServiceInfo) {}
            override fun onRegistrationFailed(serviceInfo: NsdServiceInfo, errorCode: Int) {
                runOnUiThread { status.text = "Discovery registration failed ($errorCode)" }
            }
            override fun onServiceUnregistered(serviceInfo: NsdServiceInfo) {}
            override fun onUnregistrationFailed(serviceInfo: NsdServiceInfo, errorCode: Int) {}
        }
        try { nsd.registerService(info, NsdManager.PROTOCOL_DNS_SD, registration) } catch (_: Exception) {}
    }

    override fun onDestroy() {
        running = false
        try { registration?.let { nsd.unregisterService(it) } } catch (_: Exception) {}
        socket?.close()
        executor.shutdownNow()
        super.onDestroy()
    }
}