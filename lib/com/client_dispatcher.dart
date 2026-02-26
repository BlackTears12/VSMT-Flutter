import 'dart:async';
import 'package:vsmt_app/data/metrics.dart';
import 'package:vsmt_app/model/client_address_model.dart';
import 'package:vsmt_app/monitor/resource_monitor.dart';
import 'package:vsmt_app/vsock/vsock_client.dart';

abstract class ClientDispatcher {
  late final void Function(ClientID, SystemInfo) onSystemInfoReceived;
  late final void Function(ClientID, RuntimeMetric) onRuntimeMetricReceived;

  ClientDispatcher(this.onSystemInfoReceived, this.onRuntimeMetricReceived);

  bool ok();
}

class RemoteClientDispatcher extends ClientDispatcher {
  late final VSockClient _vSockClient;
  late final ClientID id;

  RemoteClientDispatcher(
    this.id,
    super.onSystemInfoReceived,
    super.onRuntimeMetricReceived,
  ) {
    _vSockClient = VSockClient(ClientAddressModel().lookupAddress(id));
    _vSockClient.startListening();
  }

  @override
  bool ok() => _vSockClient.ok();
}

class HostDispatcher extends ClientDispatcher {
  static const Duration metricFrequency = Duration(seconds: 1);

  late final Timer rtMetricTimer;

  HostDispatcher(super.onSystemInfoReceived, super.onRuntimeMetricReceived) {
    rtMetricTimer = Timer.periodic(metricFrequency, _onMetricDue);
    onSystemInfoReceived(hostID, ResourceMonitor().gatherSystemInfo());
  }

  @override
  bool ok() => true;

  void _onMetricDue(Timer tmr) async {
    onRuntimeMetricReceived(
      hostID,
      await ResourceMonitor().gatherRuntimeMetric(),
    );
  }
}
