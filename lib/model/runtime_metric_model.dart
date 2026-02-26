import 'package:vsmt_app/model/series_data_provider.dart';
import 'package:vsmt_app/data/metrics.dart';

class RuntimeMetricModel extends SeriesDataProvider<RuntimeMetric> {
  factory RuntimeMetricModel() => _instance;

  static final RuntimeMetricModel _instance = RuntimeMetricModel._create();
  RuntimeMetricModel._create()
    : super(
        RuntimeMetric(
          MemoryInfo(0, 0),
          <double>[0.0],
          <StorageInfo>[],
          <ProcessInfo>[],
          <NetworkInterfaceInfo>[],
        ),
      );
}
