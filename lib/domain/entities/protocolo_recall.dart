import 'package:equatable/equatable.dart';

/// Niveles de autoevaluación del módulo Active Recall (Actividad 5 - Paso 3).
enum CalificacionRecall {
  olvidado('Olvidado', 'Se repite pronto'),
  bien('Bien', 'Vuelve al final'),
  facil('Fácil', 'Protocolo dominado');

  const CalificacionRecall(this.etiqueta, this.descripcion);

  final String etiqueta;
  final String descripcion;
}

/// Entidad pura de dominio: tarjeta de verificación activa de protocolos ganaderos.
class ProtocoloRecall extends Equatable {
  const ProtocoloRecall({
    required this.id,
    required this.categoria,
    required this.pregunta,
    required this.parametroClave,
    required this.respuestaOficial,
    required this.fuenteNormativa,
  });

  final String id;
  final String categoria;
  final String pregunta;
  final String parametroClave;
  final String respuestaOficial;
  final String fuenteNormativa;

  @override
  List<Object?> get props => [
        id,
        categoria,
        pregunta,
        parametroClave,
        respuestaOficial,
        fuenteNormativa,
      ];
}
