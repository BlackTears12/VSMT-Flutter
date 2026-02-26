import 'package:vsmt_app/data/client_config.dart';
import 'package:vsmt_app/model/model_base.dart';

class ClientConfigModel extends ModelBase {
  final List<ClientConfig> _configs = [HostConfig()];

  factory ClientConfigModel() => _instance;

  List<ClientConfig> getConfigs() => _configs;

  static final ClientConfigModel _instance = ClientConfigModel._create();
  ClientConfigModel._create();
}
