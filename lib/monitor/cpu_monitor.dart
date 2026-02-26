import 'dart:io';

import 'package:vsmt_app/data/metrics.dart';
import 'package:vsmt_app/monitor/sys_file_parser.dart';

class CpuMonitor {
  late CpuInfo _cpuInfo;
  late List<int> _previousIdleTimes;
  late List<int> _previousTotalTimes;

  CpuInfo get cpuInfo => _cpuInfo;

  CpuMonitor() {
    _cpuInfo = _gatherProcessorInfo();
    _previousIdleTimes = List.filled(_cpuInfo.cores, 0);
    _previousTotalTimes = List.filled(_cpuInfo.cores, 0);
  }

  CpuInfo _gatherProcessorInfo() {
    try {
      final parser = SysFileParser('/proc/cpuinfo');
      final modelFull =
          parser.valueAt('model name')?.join(' ') ??
          'Not Available@Not Available';
      final modelIndex = modelFull.lastIndexOf('@');
      final model = modelFull.substring(0, modelIndex);
      final speed = modelFull.substring(modelIndex + 1);
      final cores = int.parse(parser.valueAt('processor')?.last ?? '0') + 1;
      return CpuInfo(model, speed, cores);
    } catch (e) {
      print('File not found: /proc/cpuinfo');
      return CpuInfo('Unknown', 'Unknown', 0);
    }
  }

  List<double> gatherCoreLoads() {
    final file = File('/proc/stat');
    if (!file.existsSync()) {
      print('Cannot open /proc/stat');
      return [];
    }
    final lines = file.readAsLinesSync();
    if (lines.isEmpty) return [];

    // Discard first line
    final coreLines = lines.sublist(1);

    final loads = <double>[];
    for (int i = 0; i < _cpuInfo.cores && i < coreLines.length; i++) {
      final parts = coreLines[i]
          .split(RegExp(r'\s+'))
          .where((e) => e.isNotEmpty)
          .toList();
      if (parts.length < 9) continue;
      final data = parts.sublist(1, 9).map(int.parse).toList();
      loads.add(_calculateLoadForCore(data, i));
    }
    return loads;
  }

  double _calculateLoadForCore(List<int> data, int coreIdx) {
    final idleTime = data[3] + data[4];
    final totalTime = data.reduce((a, b) => a + b);

    final idleDelta = idleTime - _previousIdleTimes[coreIdx];
    final totalDelta = totalTime - _previousTotalTimes[coreIdx];

    _previousIdleTimes[coreIdx] = idleTime;
    _previousTotalTimes[coreIdx] = totalTime;

    if (totalDelta <= 0) return 0.0;
    return ((totalDelta - idleDelta) / totalDelta) * 100.0;
  }
}
