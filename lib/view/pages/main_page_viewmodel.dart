import 'package:flutter/widgets.dart';
import 'package:vsmt_app/data/client_config.dart';
import 'package:vsmt_app/model/client_config_model.dart';
import 'package:vsmt_app/view/widgets/utilization_gauge_model.dart';

class MainPageViewmodel extends ValueNotifier {
  final UtilizationGaugeModel _cpuGaugeModel = UtilizationGaugeModel();
  final UtilizationGaugeModel _memoryGaugeModel = UtilizationGaugeModel();

  MainPageViewmodel() : super(null);

  int getConfigsSize() => ClientConfigModel().getConfigs().length;
  ClientConfig getConifg(int idx) => ClientConfigModel().getConfigs()[idx];

  UtilizationGaugeModel getCpuGaugeModel() => _cpuGaugeModel;
  UtilizationGaugeModel getMemoryGaugeModel() => _memoryGaugeModel;
  String getClientName() => "Host";
}
