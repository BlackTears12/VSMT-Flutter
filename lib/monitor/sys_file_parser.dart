import 'dart:io';

class SysFileParser {
  final Map<String, List<String>> values = {};

  SysFileParser(String fileName) {
    final file = File(fileName);
    if (!file.existsSync()) {
      throw FileSystemException('File not found', fileName);
    }
    final lines = file.readAsLinesSync();
    for (final line in lines) {
      _parseLine(line.trim());
    }
  }

  List<String>? valueAt(String key) {
    return values[key];
  }

  void _parseLine(String line) {
    final parts = line.split(':');
    if (parts.length < 2) return;

    final vals = parts[1]
        .split(' ')
        .where((e) => e.isNotEmpty)
        .map((e) => e.trim())
        .toList();
    final key = parts[0].trim();
    values[key] = vals;
  }
}
