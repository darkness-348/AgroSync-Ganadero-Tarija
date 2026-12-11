/// Excepción tipada de dominio/persistencia para separar errores técnicos de mensajes de usuario.
class AgroFailure implements Exception {
  const AgroFailure(this.mensaje, {this.causa});

  final String mensaje;
  final Object? causa;

  @override
  String toString() => 'AgroFailure: $mensaje';
}
