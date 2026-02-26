import 'dart:async';
import 'dart:ffi';
import 'dart:typed_data';
import 'package:ffi/ffi.dart';
import 'package:vsmt_app/vsock/vsock_ffi.dart';

class ContextID {
  static const int any = -1;
  static const int hypervisor = 0;
  static const int host = 2;
}

class VSockAddress {
  final int cid;
  final int port;

  VSockAddress(this.cid, this.port);
}

class VSockClient {
  final StreamController<Uint8List> _controller = StreamController<Uint8List>();
  final VSockFFI ffi = VSockFFI();
  bool _isListening = false;
  late final int fd;

  VSockClient(VSockAddress address) {
    fd = ffi.connect(address.cid, address.port);
  }

  bool ok() => fd > 0;

  Stream<Uint8List> get stream => _controller.stream;

  void startListening() {
    _isListening = true;
    _poll();
  }

  void stopListening() {
    _isListening = false;
    ffi.close(fd);
    _controller.close();
  }

  void send() {}

  void _poll() async {
    final Pointer<Uint8> buffer = malloc.allocate<Uint8>(4096);

    while (_isListening) {
      // Use FFI to call vsock_read
      final bytesRead = ffi.read(fd, buffer, 4096);

      if (bytesRead > 0) {
        _controller.add(buffer.asTypedList(bytesRead).sublist(0));
      } else if (bytesRead < 0) {
        // Handle error or would-block
      }

      // Small delay to prevent 100% CPU usage
      await Future.delayed(Duration(milliseconds: 10));
    }
    malloc.free(buffer);
  }
}
