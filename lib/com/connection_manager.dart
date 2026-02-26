import 'package:vsmt_app/com/client_dispatcher.dart';
import 'package:vsmt_app/data/constants.dart';
import 'package:vsmt_app/data/metrics.dart';
import 'package:vsmt_app/model/system_info_model.dart';
import 'package:vsmt_app/model/runtime_metric_model.dart';

class ConnectionManager {
  static const Duration timeoutInterval = Duration(seconds: 10);

  final Map<ClientID, ClientDispatcher> connectedClients = {};

  factory ConnectionManager() => _instance;

  void connect(ClientID id) {
    ClientDispatcher dispatcher = RemoteClientDispatcher(
      id,
      _onSystemInfoReceived,
      _onRuntimeMetricReceived,
    );
    if (dispatcher.ok()) {
      connectedClients[id] = dispatcher;
    }
  }

  void _onSystemInfoReceived(ClientID id, SystemInfo info) {
    SystemInfoModel().update(id, info);
  }

  void _onRuntimeMetricReceived(ClientID id, RuntimeMetric metric) {
    RuntimeMetricModel().update(id, metric);
  }

  static final ConnectionManager _instance = ConnectionManager._create();
  ConnectionManager._create() {
    connectedClients[Constants.hostID] = HostDispatcher(
      _onSystemInfoReceived,
      _onRuntimeMetricReceived,
    );
  }
}
