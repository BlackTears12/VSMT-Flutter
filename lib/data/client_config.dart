import 'package:vsmt_app/data/metrics.dart';
import 'package:vsmt_app/vsock/vsock_client.dart';

class ClientConfig {
  final ClientID id;
  final VSockAddress address;

  ClientConfig(this.id, this.address);

  bool isHost() => false;
}

class HostConfig extends ClientConfig {
  HostConfig() : super("Host", VSockAddress(ContextID.host, 0));

  @override
  bool isHost() => true;
}
