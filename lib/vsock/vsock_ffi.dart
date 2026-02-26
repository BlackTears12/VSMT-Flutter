import 'dart:ffi';
import 'dart:io';

// --- Native Signatures (C-style) ---
typedef VSockConnectNative = Int32 Function(Uint32 cid, Uint32 port);
typedef VSockReadNative =
    Int32 Function(Int32 fd, Pointer<Uint8> buffer, Int32 maxLen);
typedef VSockWriteNative =
    Int32 Function(Int32 fd, Pointer<Uint8> data, Int32 len);
typedef VSockCloseNative = Void Function(Int32 fd);

// --- Dart Signatures (Dart-style) ---
typedef VSockConnect = int Function(int cid, int port);
typedef VSockRead = int Function(int fd, Pointer<Uint8> buffer, int maxLen);
typedef VSockWrite = int Function(int fd, Pointer<Uint8> data, int len);
typedef VSockClose = void Function(int fd);

class VSockFFI {
  late final DynamicLibrary _lib;

  late final VSockConnect connect;
  late final VSockRead read;
  late final VSockWrite write;
  late final VSockClose close;

  VSockFFI() {
    // 1. Open the dynamic library
    if (Platform.isLinux) {
      _lib = DynamicLibrary.open('libvsock_utils.so');
    } else if (Platform.isAndroid) {
      _lib = DynamicLibrary.open('libvsock_utils.so');
    } else {
      throw UnsupportedError("vsock is only supported on Linux/Android");
    }

    // 2. Perform the lookups
    connect = _lib
        .lookup<NativeFunction<VSockConnectNative>>('vsock_connect')
        .asFunction();

    read = _lib
        .lookup<NativeFunction<VSockReadNative>>('vsock_read')
        .asFunction();

    write = _lib
        .lookup<NativeFunction<VSockWriteNative>>('vsock_write')
        .asFunction();

    close = _lib
        .lookup<NativeFunction<VSockCloseNative>>('vsock_close')
        .asFunction();
  }
}
