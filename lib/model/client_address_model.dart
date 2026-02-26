import 'package:vsmt_app/data/metrics.dart';
import 'package:vsmt_app/model/model_base.dart';
import 'package:vsmt_app/vsock/vsock_client.dart';

class ClientAddressModel extends ModelBase {
  final Map<ClientID, VSockAddress> _lookup = {};

  factory ClientAddressModel() => _instance;

  VSockAddress lookupAddress(ClientID id) => _lookup[id]!;

  static final ClientAddressModel _instance = ClientAddressModel._create();
  ClientAddressModel._create();
}
