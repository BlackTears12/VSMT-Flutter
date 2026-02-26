typedef ClientID = String;

String hostID = "Host";

class CpuInfo {
  final String model;
  final String speed;
  final int cores;

  CpuInfo(this.model, this.speed, this.cores);
}

class SystemInfo {
  CpuInfo cpuInfo;
  String platform;
  String distribution;

  SystemInfo(this.cpuInfo, this.platform, this.distribution);
}

class MemoryInfo {
  final int total;
  final int used;

  MemoryInfo(this.total, this.used);

  double get usedPercent => (used / total) * 100.0;
}

class StorageInfo {
  final String name;
  final String fileSystemType;
  final String device;
  final int mbytesTotal;
  final int mbytesFree;

  StorageInfo(
    this.name,
    this.fileSystemType,
    this.device,
    this.mbytesTotal,
    this.mbytesFree,
  );

  double get usedPercent => ((mbytesTotal - mbytesFree) / mbytesTotal) * 100.0;
  int get mbytesUsed => mbytesTotal - mbytesFree;
}

enum ProcessStatus { running, sleeping, zombie, stopped, dead, idle, unknown }

extension StringToProcessStatus on String {
  ProcessStatus toProcessStatus() {
    switch (this) {
      case "R":
        return ProcessStatus.running;
      case "S":
      case "D":
        return ProcessStatus.sleeping;
      case "Z":
        return ProcessStatus.zombie;
      case "X":
        return ProcessStatus.dead;
      case "I":
        return ProcessStatus.idle;
      default:
        return ProcessStatus.unknown;
    }
  }
}

class ProcessInfo {
  final int pid;
  final ProcessStatus status;
  final double processorUsage;
  final double memoryPercent;
  final String executable;
  final String args;

  ProcessInfo(
    this.pid,
    this.status,
    this.processorUsage,
    this.memoryPercent,
    this.executable,
    this.args,
  );
}

enum NetworkInterfaceType { unknown, loopback, ethernet, wifi }

class NetworkInterfaceInfo {
  final String name;
  final NetworkInterfaceType type;
  final int rxBytes;
  final int txBytes;

  NetworkInterfaceInfo(this.name, this.type, this.rxBytes, this.txBytes);
}

class RuntimeMetric {
  final MemoryInfo memoryInfo;
  final List<double> coreLoads;
  final List<StorageInfo> storageDevices;
  final List<ProcessInfo> processes;
  final List<NetworkInterfaceInfo> networkInterfaces;

  RuntimeMetric(
    this.memoryInfo,
    this.coreLoads,
    this.storageDevices,
    this.processes,
    this.networkInterfaces,
  );
}
