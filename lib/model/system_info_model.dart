import 'package:vsmt_app/data/metrics.dart';
import 'package:vsmt_app/model/model_base.dart';

class SystemInfoModel extends ModelBase {
  final Map<ClientID, SystemInfo> _data = {};

  factory SystemInfoModel() => _instance;

  SystemInfo get(ClientID id) => _data[id]!;

  void update(ClientID id, SystemInfo info) {
    synchronized(() => _data[id] = info);
    notify();
  }

  void remove(ClientID id) {
    synchronized(() => _data.remove(id));
    notify();
  }

  static final SystemInfoModel _instance = SystemInfoModel._create();
  SystemInfoModel._create();
}
