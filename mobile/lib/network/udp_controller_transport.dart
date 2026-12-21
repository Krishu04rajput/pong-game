import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'package:crypto/crypto.dart';
import '../input/controller_state.dart';
import 'receiver_device.dart';

class UdpControllerTransport {
  RawDatagramSocket? _socket;
  ReceiverDevice? _device;
  Timer? _heartbeat;
  List<int>? _sessionKey;
  String? _session;
  int _sequence = 0;
  bool get isConnected => _socket != null && _device != null && _sessionKey != null;

  Future<void> connect(ReceiverDevice device, {required String pairingCode}) async {
    await disconnect();
    if (!RegExp(r'^\d{6}$').hasMatch(pairingCode)) {
      throw const FormatException('Enter the six-digit code shown on your TV.');
    }
    final socket = await RawDatagramSocket.bind(InternetAddress.anyIPv4,0);
    _socket = socket;
    _device = device;
    final clientNonce = List.generate(16, (_) => Random.secure().nextInt(256).toRadixString(16).padLeft(2,'0')).join();
    final completer = Completer<Map<String,dynamic>>();
    late StreamSubscription<RawSocketEvent> subscription;
    subscription = socket.listen((event) {
      if (event == RawSocketEvent.read) {
        final datagram = socket.receive();
        if (datagram == null) return;
        try {
          final decoded = jsonDecode(utf8.decode(datagram.data)) as Map<String,dynamic>;
          if (decoded['type'] == 'pair_ok' && !completer.isCompleted) completer.complete(decoded);
        } catch (_) {}
      }
    });
    final clientProof = Hmac(sha256,utf8.encode(pairingCode)).convert(utf8.encode('client:$clientNonce')).toString();
    final request = utf8.encode(jsonEncode({'type':'pair_request','clientNonce':clientNonce,'proof':clientProof}));
    socket.send(request,InternetAddress(device.host),device.port);
    try {
      final response = await completer.future.timeout(const Duration(seconds:4));
      final session = response['session'] as String;
      final serverNonce = response['serverNonce'] as String;
      final key = Hmac(sha256,utf8.encode(pairingCode)).convert(utf8.encode('$clientNonce|$serverNonce|$session')).bytes;
      final proof = Hmac(sha256,key).convert(utf8.encode('server:$session')).toString();
      if (proof != response['proof']) throw const FormatException('TV pairing proof did not match.');
      _session = session;
      _sessionKey = key;
      _sequence = 0;
    } catch (_) {
      await subscription.cancel();
      await disconnect();
      rethrow;
    }
    await subscription.cancel();
  }

  void send(ControllerSnapshot snapshot) {
    final socket = _socket;
    final device = _device;
    final key = _sessionKey;
    final session = _session;
    if (socket == null || device == null || key == null || session == null) return;
    final body = jsonEncode(<String,Object>{
      'v':1,'type':'input','session':session,'seq':++_sequence,
      'sentAt':DateTime.now().millisecondsSinceEpoch,
      'buttons':snapshot.pressed.toList(),
      'left':{'x':snapshot.left.x,'y':snapshot.left.y},
      'right':{'x':snapshot.right.x,'y':snapshot.right.y},
    });
    final mac = Hmac(sha256,key).convert(utf8.encode(body)).toString();
    final bytes = utf8.encode(jsonEncode({'type':'input','body':body,'mac':mac}));
    if (bytes.length <= 1200) socket.send(bytes,InternetAddress(device.host),device.port);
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
    _session=null;
    _sessionKey=null;
  }
}).hasMatch(pairingCode)) {
      throw const FormatException('Enter the six-digit code shown on your TV.');
    }
    final socket = await RawDatagramSocket.bind(InternetAddress.anyIPv4,0);
    _socket = socket;
    _device = device;
    final clientNonce = List.generate(16, (_) => Random.secure().nextInt(256).toRadixString(16).padLeft(2,'0')).join();
    final completer = Completer<Map<String,dynamic>>();
    late StreamSubscription<RawSocketEvent> subscription;
    subscription = socket.listen((event) {
      if (event == RawSocketEvent.read) {
        final datagram = socket.receive();
        if (datagram == null) return;
        try {
          final decoded = jsonDecode(utf8.decode(datagram.data)) as Map<String,dynamic>;
          if (decoded['type'] == 'pair_ok' && !completer.isCompleted) completer.complete(decoded);
        } catch (_) {}
      }
    });
    final request = utf8.encode(jsonEncode({'type':'pair_request','code':pairingCode,'clientNonce':clientNonce}));
    socket.send(request,InternetAddress(device.host),device.port);
    try {
      final response = await completer.future.timeout(const Duration(seconds:4));
      final session = response['session'] as String;
      final serverNonce = response['serverNonce'] as String;
      final key = Hmac(sha256,utf8.encode(pairingCode)).convert(utf8.encode('$clientNonce|$serverNonce|$session')).bytes;
      final proof = Hmac(sha256,key).convert(utf8.encode('server:$session')).toString();
      if (proof != response['proof']) throw const FormatException('TV pairing proof did not match.');
      _session = session;
      _sessionKey = key;
      _sequence = 0;
    } catch (_) {
      await subscription.cancel();
      await disconnect();
      rethrow;
    }
    await subscription.cancel();
  }

  void send(ControllerSnapshot snapshot) {
    final socket = _socket;
    final device = _device;
    final key = _sessionKey;
    final session = _session;
    if (socket == null || device == null || key == null || session == null) return;
    final body = jsonEncode(<String,Object>{
      'v':1,'type':'input','session':session,'seq':++_sequence,
      'sentAt':DateTime.now().millisecondsSinceEpoch,
      'buttons':snapshot.pressed.toList(),
      'left':{'x':snapshot.left.x,'y':snapshot.left.y},
      'right':{'x':snapshot.right.x,'y':snapshot.right.y},
    });
    final mac = Hmac(sha256,key).convert(utf8.encode(body)).toString();
    final bytes = utf8.encode(jsonEncode({'type':'input','body':body,'mac':mac}));
    if (bytes.length <= 1200) socket.send(bytes,InternetAddress(device.host),device.port);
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
    _session=null;
    _sessionKey=null;
  }
}