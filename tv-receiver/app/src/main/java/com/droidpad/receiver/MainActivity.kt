package com.droidpad.receiver

import android.app.Activity
import android.content.Intent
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
import java.security.SecureRandom
import java.util.UUID
import java.util.concurrent.Executors
import javax.crypto.Mac
import javax.crypto.spec.SecretKeySpec

class MainActivity : Activity() {
    private val port = 47777
    private lateinit var status: TextView
    private lateinit var pinView: TextView
    private lateinit var inputView: TextView
    private lateinit var nsd: NsdManager
    private var registration: NsdManager.RegistrationListener? = null
    private var socket: DatagramSocket? = null
    @Volatile private var running = false
    @Volatile private var pin = ""
    @Volatile private var pinCreatedAt = 0L
    @Volatile private var failedPinAttempts = 0
    @Volatile private var activeSession = ""
    @Volatile private var sessionKey: ByteArray? = null
    @Volatile private var lastSequence = 0L
    @Volatile private var lastInputAt = 0L
    private val executor = Executors.newSingleThreadExecutor()

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        window.decorView.setBackgroundColor(Color.rgb(8, 13, 20))
        val root = LinearLayout(this).apply { orientation=LinearLayout.VERTICAL; gravity=Gravity.CENTER; setPadding(40,24,40,24) }
        fun label(value:String,size:Float,color:Int,bold:Boolean=false)=TextView(this).apply {
            text=value;textSize=size;setTextColor(color);gravity=Gravity.CENTER
            if(bold)setTypeface(null,android.graphics.Typeface.BOLD)
            setPadding(0,10,0,10)
        }
        root.addView(label("D R O I D P A D   R E C E I V E R",22f,Color.rgb(85,230,217),true))
        root.addView(label("Keep this screen open while connecting your phone.",14f,Color.LTGRAY))
        pinView=label("PAIRING CODE\n------",34f,Color.WHITE,true);root.addView(pinView)
        status=label("Starting local receiver…",16f,Color.rgb(85,230,217));root.addView(status)
        inputView=label("Waiting for controller input",13f,Color.GRAY);root.addView(inputView)
        root.addView(label("DroidPad-enabled games can consume this receiver input. Third-party game compatibility varies.",12f,Color.LTGRAY))
        setContentView(root)
        nsd=getSystemService(NSD_SERVICE) as NsdManager
        startReceiver()
    }

    private fun newPin():String {
        pinCreatedAt=System.currentTimeMillis()
        failedPinAttempts=0
        return (100000+SecureRandom().nextInt(900000)).toString()
    }
    private fun hmac(key:ByteArray,data:String):ByteArray {
        val mac=Mac.getInstance("HmacSHA256")
        mac.init(SecretKeySpec(key,"HmacSHA256"))
        return mac.doFinal(data.toByteArray(Charsets.UTF_8))
    }
    private fun hex(bytes:ByteArray)=bytes.joinToString(""){"%02x".format(it)}
    private fun startReceiver() {
        pin=newPin();pinView.text="PAIRING CODE\n$pin";running=true
        executor.execute {
            try {
                val server=DatagramSocket(port);server.soTimeout=500;socket=server
                runOnUiThread { status.text="Discoverable on this Wi-Fi · UDP $port" }
                registerService()
                val buffer=ByteArray(2048)
                while(running) {
                    try {
                        val packet=DatagramPacket(buffer,buffer.size);server.receive(packet)
                        val outer=JSONObject(String(packet.data,0,packet.length,Charsets.UTF_8))
                        when(outer.optString("type")) {
                            "pair_request" -> {
                                val clientNonce=outer.optString("clientNonce")
                                val expectedClientProof=hex(hmac(pin.toByteArray(),"client:$clientNonce"))
                                if(System.currentTimeMillis()-pinCreatedAt>120000) {
                                    pin=newPin()
                                    runOnUiThread { pinView.text="PAIRING CODE\\n$pin";status.text="Pairing code expired · use the new code" }
                                } else if(outer.optString("proof")==expectedClientProof) {
                                    val serverNonce=UUID.randomUUID().toString().replace("-","")
                                    activeSession=UUID.randomUUID().toString()
                                    val key=hmac(pin.toByteArray(),"$clientNonce|$serverNonce|$activeSession")
                                    sessionKey=key;lastSequence=0;lastInputAt=System.currentTimeMillis()
                                    val reply=JSONObject().put("type","pair_ok").put("session",activeSession)
                                        .put("serverNonce",serverNonce).put("proof",hex(hmac(key,"server:$activeSession")))
                                    val bytes=reply.toString().toByteArray()
                                    server.send(DatagramPacket(bytes,bytes.size,packet.address,packet.port))
                                    pin=newPin();runOnUiThread { pinView.text="PAIRING CODE\n$pin";status.text="Phone paired · authenticated session" }
                                } else {
                                    failedPinAttempts++
                                    if(failedPinAttempts>=5) {
                                        pin=newPin()
                                        runOnUiThread { pinView.text="PAIRING CODE\\n$pin";status.text="Too many attempts · code rotated" }
                                    }
                                }
                            }
                            "input" -> {
                                val body=outer.optString("body")
                                val key=sessionKey
                                if(key!=null && outer.optString("mac")==hex(hmac(key,body))) {
                                    val input=JSONObject(body)
                                    val seq=input.optLong("seq",-1)
                                    val left=input.optJSONObject("left")
                                    val right=input.optJSONObject("right")
                                    val axes=listOf(
                                        left?.optDouble("x",0.0) ?: 0.0,
                                        left?.optDouble("y",0.0) ?: 0.0,
                                        right?.optDouble("x",0.0) ?: 0.0,
                                        right?.optDouble("y",0.0) ?: 0.0
                                    )
                                    if(input.optString("session")==activeSession && seq>lastSequence && axes.all { it in -1.0..1.0 }) {
                                        lastSequence=seq;lastInputAt=System.currentTimeMillis()
                                        val buttons=input.optJSONArray("buttons")
                                        val names=mutableListOf<String>()
                                        if(buttons!=null)for(i in 0 until buttons.length())names.add(buttons.optString(i))
                                        val left=input.optJSONObject("left")
                                        val right=input.optJSONObject("right")
                                        sendBroadcast(Intent("com.droidpad.receiver.INPUT")
                                            .putExtra("buttons",names.toTypedArray())
                                            .putExtra("leftX",left?.optDouble("x",0.0) ?: 0.0)
                                            .putExtra("leftY",left?.optDouble("y",0.0) ?: 0.0)
                                            .putExtra("rightX",right?.optDouble("x",0.0) ?: 0.0)
                                            .putExtra("rightY",right?.optDouble("y",0.0) ?: 0.0)
                                            .putExtra("sequence",seq))
                                        runOnUiThread { inputView.text="Buttons: ${names.joinToString(" · ").ifEmpty { "none" }}\nPacket #$seq" }
                                    }
                                }
                            }
                        }
                    } catch (_: java.net.SocketTimeoutException) {
                        if(System.currentTimeMillis()-pinCreatedAt>120000) {
                            pin=newPin()
                            runOnUiThread { pinView.text="PAIRING CODE\\n$pin";status.text="New pairing code generated" }
                        }
                        if(sessionKey!=null && System.currentTimeMillis()-lastInputAt>2500) {
                            sessionKey=null;activeSession="";lastSequence=0
                            sendBroadcast(Intent("com.droidpad.receiver.INPUT")
                                .putExtra("buttons", emptyArray<String>())
                                .putExtra("leftX",0.0).putExtra("leftY",0.0)
                                .putExtra("rightX",0.0).putExtra("rightY",0.0))
                            runOnUiThread { status.text="Controller disconnected · controls released";inputView.text="Waiting for controller input" }
                        }
                    } catch (_: Exception) {}
                }
            } catch(e:Exception) { if(running)runOnUiThread{status.text="Receiver error: ${e.message}"} }
        }
    }
    private fun registerService() {
        val info=NsdServiceInfo().apply { serviceName="DroidPad TV";serviceType="_droidpad._udp.";port=this@MainActivity.port }
        registration=object:NsdManager.RegistrationListener {
            override fun onServiceRegistered(serviceInfo:NsdServiceInfo){}
            override fun onRegistrationFailed(serviceInfo:NsdServiceInfo,errorCode:Int){runOnUiThread{status.text="Discovery registration failed ($errorCode)"}}
            override fun onServiceUnregistered(serviceInfo:NsdServiceInfo){}
            override fun onUnregistrationFailed(serviceInfo:NsdServiceInfo,errorCode:Int){}
        }
        try{nsd.registerService(info,NsdManager.PROTOCOL_DNS_SD,registration)}catch(_:Exception){}
    }
    override fun onDestroy() {
        running=false;sessionKey=null
        try{registration?.let{nsd.unregisterService(it)}}catch(_:Exception){}
        socket?.close();executor.shutdownNow();super.onDestroy()
    }
}