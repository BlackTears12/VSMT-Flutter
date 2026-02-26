import 'package:vsmt_app/data/metrics.dart';
import 'package:vsmt_app/model/syncronizable.dart';

typedef DeathCallback = void Function(Set<ClientID>);

extension SetMinus<T> on Set<T> {
  Set<T> minus(Set<T> rhs) => where((c) => !rhs.contains(c)).toSet();
}

class HeartbeatMonitor extends Syncronizable {
  Set<ClientID> _liveClients = {};
  Set<ClientID> _allClients = {};
  DeathCallback _deathCallback;

  HeartbeatMonitor(this._deathCallback);

  void registerClient(ClientID id) async {
    synchronized(() {
      _allClients.add(id);
      _liveClients.add(id);
    });
  }

  void onHeartbeat(ClientID id) {
    synchronized(() {
      _liveClients.add(id);
    });
  }

  void _onTimeout() {
    var deadClients = synchronizedSync(() => _allClients.minus(_liveClients));
  }
}
