import 'dart:io';

/// En plataformas nativas (Android/iOS/Desktop/VM) lanza SocketException real de dart:io.
Never lanzarErrorRedSinSenal(String detalle) {
  throw SocketException(detalle);
}

bool esErrorSinSenal(Object error) => error is SocketException;
