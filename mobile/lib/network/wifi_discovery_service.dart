import 'dart:async';
import 'dart:io';
import 'package:multicast_dns/multicast_dns.dart';
import 'receiver_device.dart';

class WifiDiscoveryService {
  static const serviceType = '_droidpad._udp.local';
  final MDnsClient _client = MDnsClient();
  bool _started = false;

  Future<List<ReceiverDevice>> discover({Duration timeout = const Duration(seconds: 6)}) async {
    final found = <String, ReceiverDevice>{};
    await _client.start();
    _started = true;
    try {
      final browse = _client.lookup<PtrResourceRecord>(ResourceRecordQuery.serverPointer(serviceType));
      await for (final ptr in browse.timeout(timeout, onTimeout: (sink) => sink.close())) {
        await for (final srv in _client.lookup<SrvResourceRecord>(ResourceRecordQuery.service(ptr.domainName)).timeout(const Duration(seconds: 2), onTimeout: (sink) => sink.close())) {
          await for (final ip in _client.lookup<IPAddressResourceRecord>(ResourceRecordQuery.addressIPv4(srv.target)).timeout(const Duration(seconds: 2), onTimeout: (sink) => sink.close())) {
            final instance = ptr.domainName;
            final label = instance.split('.').first;
            final name = label.replaceAll(r'\\032', ' ').replaceAll('_', ' ');
            final device = ReceiverDevice(name: name.isEmpty ? 'DroidPad TV' : name,host: ip.address.address,port: srv.port,instance: instance);
            found[device.address] = device;
          }
        }
      }
    } on TimeoutException {
      // A quiet network simply returns the devices discovered so far.
    } finally {
      stop();
    }
    return found.values.toList()..sort((a,b)=>a.name.compareTo(b.name));
  }

  void stop() {
    if (_started) {
      _client.stop();
      _started = false;
    }
  }
}