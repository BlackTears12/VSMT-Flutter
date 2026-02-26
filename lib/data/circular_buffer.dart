import 'package:vsmt_app/data/constants.dart';

class CircularBuffer<T> {
  late final List<T> _buffer;
  int _offset = 0;

  CircularBuffer({int size = Constants.seriesSize, required T defaultValue}) {
    _buffer = List.filled(size, defaultValue);
  }

  T at(int idx) => _buffer[_index(idx)];

  void pushFront(T val) {
    _buffer[_offset] = val;
    _offset = (_offset + 1) % _buffer.length;
  }

  T last() => _buffer[_index(_buffer.length - 1)];

  List<T> flatten() =>
      List.generate(_buffer.length, (idx) => _buffer[_index(idx)]);

  List<R> flattenWith<R>(R Function(T) extractor) =>
      List.generate(_buffer.length, (idx) => extractor(_buffer[_index(idx)]));

  int _index(int idx) => (idx + _offset) % _buffer.length;
}
