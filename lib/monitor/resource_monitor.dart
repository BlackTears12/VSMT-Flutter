import 'dart:io';
import 'dart:convert';
import 'package:vsmt_app/data/metrics.dart';
import 'package:vsmt_app/monitor/sys_file_parser.dart';
import 'package:vsmt_app/monitor/cpu_monitor.dart';

class ResourceMonitor {
  final CpuMonitor _cpuMonitor = CpuMonitor();
  Map<String, _NetworkLoad> _previousLoads = {};
  final Map<String, _NetworkLoad> _currentLoads = {};

  ResourceMonitor();

  List<NetworkInterfaceInfo> _gatherNetworkInfo() {
    _updateCurrentLoads();
    // In Dart, no direct QNetworkInterface, so parse /proc/net/dev as done
    final interfaces = _currentLoads.keys.map((name) {
      final prev = _previousLoads[name] ?? _NetworkLoad(0, 0);
      final current = _currentLoads[name]!;
      return NetworkInterfaceInfo(
        name,
        NetworkInterfaceType.unknown, // Can't get type easily
        current.rx - prev.rx,
        current.tx - prev.tx,
      );
    }).toList();
    return interfaces;
  }

  void _updateCurrentLoads() {
    _previousLoads = Map.from(_currentLoads);
    _currentLoads.clear();
    final file = File('/proc/net/dev');
    if (!file.existsSync()) {
      print('Cannot open /proc/net/dev');
      return;
    }
    final lines = file.readAsLinesSync();
    if (lines.length < 3) return;
    for (final line in lines.sublist(2)) {
      final trimmed = line.trim();
      final parts = trimmed.split(':');
      if (parts.length < 2) continue;
      final values = parts[1]
          .trim()
          .split(RegExp(r'\s+'))
          .where((e) => e.isNotEmpty)
          .toList();
      if (values.length < 16) continue;
      _currentLoads[parts[0].trim()] = _NetworkLoad(
        int.parse(values[0]),
        int.parse(values[8]),
      );
    }
  }

  SystemInfo gatherSystemInfo() {
    return SystemInfo(
      _cpuMonitor.cpuInfo,
      'Linux ${Platform.operatingSystem}',
      'Unknown', // No direct equivalent
    );
  }

  MemoryInfo _gatherMemoryInfo() {
    try {
      final parser = SysFileParser('/proc/meminfo');
      final total = int.parse(parser.valueAt('MemTotal')?.first ?? '100');
      final available = int.parse(parser.valueAt('MemAvailable')?.first ?? '0');
      final used = total - available;
      return MemoryInfo(total, used);
    } catch (e) {
      print('File not found: /proc/meminfo');
      return MemoryInfo(0, 0);
    }
  }

  Future<List<ProcessInfo>> _gatherProcessInfo() async {
    final result = await Process.run('ps', [
      '--no-headings',
      '-w',
      '-e',
      '-o',
      'pid,state,pcpu,pmem,comm,args',
    ]);
    if (result.exitCode != 0) {
      print('Cannot exec ps');
      return [];
    }
    final lines = LineSplitter.split(result.stdout as String);
    return lines.map(_parsePSCommandRow).toList();
  }

  ProcessInfo _parsePSCommandRow(String line) {
    final parts = line
        .split(RegExp(r'\s+'))
        .where((e) => e.isNotEmpty)
        .toList();
    if (parts.length < 6) {
      return ProcessInfo(0, ProcessStatus.unknown, 0.0, 0.0, '', '');
    }
    return ProcessInfo(
      int.parse(parts[0]),
      parts[1].toProcessStatus(),
      double.parse(parts[2]),
      double.parse(parts[3]),
      parts[4],
      parts.sublist(5).join(' '),
    );
  }

  Future<List<StorageInfo>> _gatherStorageInfo() async {
    final result = await Process.run('df', [
      '-B1',
      '--output=source,fstype,size,avail,target',
    ]);
    if (result.exitCode != 0) {
      print('Cannot exec df');
      return [];
    }
    final lines = LineSplitter.split(result.stdout as String).skip(1);
    return lines
        .map((line) {
          final parts = line
              .split(RegExp(r'\s+'))
              .where((e) => e.isNotEmpty)
              .toList();
          if (parts.length < 5) return null;
          final device = parts[0];
          final fsType = parts[1];
          final total = int.parse(parts[2]);
          final avail = int.parse(parts[3]);
          final name = parts[4];
          return StorageInfo(
            name,
            fsType,
            device,
            (total / (1024 * 1024)).round(),
            (avail / (1024 * 1024)).round(),
          );
        })
        .whereType<StorageInfo>()
        .toList();
  }

  Future<RuntimeMetric> gatherRuntimeMetric() async {
    final coreLoads = _cpuMonitor.gatherCoreLoads();
    final memoryInfo = _gatherMemoryInfo();
    final processes = await _gatherProcessInfo();
    final storage = await _gatherStorageInfo();
    final network = _gatherNetworkInfo();
    return RuntimeMetric(memoryInfo, coreLoads, storage, processes, network);
  }
}

class _NetworkLoad {
  final int rx;
  final int tx;
  _NetworkLoad(this.rx, this.tx);
}
