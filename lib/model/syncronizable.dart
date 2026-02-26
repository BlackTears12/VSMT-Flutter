import 'dart:async';
import 'package:synchronized/synchronized.dart';

class Syncronizable {
  final Lock _lock = Lock();

  Future<T> synchronized<T>(FutureOr<T> Function() function) =>
      _lock.synchronized(function);

  FutureOr<T> synchronizedSync<T>(T Function() function) =>
      _lock.synchronizedSync(function);
}
