import 'dart:async';
import 'dart:convert';
import 'dart:io';
import '../input/controller_state.dart';
import 'receiver_device.dart';

class UdpControllerTransport {
  RawDatagramSocket? _socket;
  ReceiverDevice? _device;
  Timer? _heartbeat;
  int _sequence = 0;
  bool get isConnected => _socket != null && _device != null;

  Future<void> connect(ReceiverDevice device) async {
    await disconnect();
    _device = device;
    _socket = await RawDatagramSocket.bind(InternetAddress.anyIPv4,0);
  }

  void send(ControllerSnapshot snapshot) {
    final socket = _socket;
    final device = _device;
    if (socket == null || device == null) return;
    final payload = <String,Object>{
      'v':1,'type':'input','seq':++_sequence,
      'sentAt':DateTime.now().millisecondsSinceEpoch,
      'buttons':snapshot.pressed.toList(),
      'left':{'x':snapshot.left.x,'y':snapshot.left.y},
      'right':{'x':snapshot.right.x,'y':snapshot.right.y},
    };
    final bytes = utf8.encode(jsonEncode(payload));
    if (bytes.length <= 1200) {
      socket.send(bytes,InternetAddress(device.host),device.port);
    }
  }

  void startHeartbeat(ControllerState state) {
    _heartbeat?.cancel();
    _heartbeat=Timer.periodic(const Duration(milliseconds:33),(_)=>send(state.snapshot()));
  }

  Future<void> disconnect() async {
    _heartbeat?.cancel();
    _heartbeat=null;
    _socket?.close();
    _socket=null;
    _device=null;
  }
}