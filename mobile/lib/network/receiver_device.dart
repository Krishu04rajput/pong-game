class ReceiverDevice {
  const ReceiverDevice({required this.name,required this.host,required this.port,required this.instance});
  final String name;
  final String host;
  final int port;
  final String instance;
  String get address => '$host:$port';
}