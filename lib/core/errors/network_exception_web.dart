/// Equivalente seguro para Web (donde dart:io SocketException no está disponible).
class SinSenalWebException implements Exception {
  const SinSenalWebException(this.message);

  final String message;

  @override
  String toString() => 'SinSenalWebException: $message';
}

Never lanzarErrorRedSinSenal(String detalle) {
  throw SinSenalWebException(detalle);
}

bool esErrorSinSenal(Object error) => error is SinSenalWebException;
