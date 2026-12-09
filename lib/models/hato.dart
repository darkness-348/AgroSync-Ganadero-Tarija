import 'package:equatable/equatable.dart';

/// Entidad Hato (Actividad 3 - RF-01): Agrupación lógica o potrero dentro de un Predio.
class Hato extends Equatable {
  const Hato({
    required this.idHato,
    required this.idPredioFK,
    required this.nombre,
    required this.capacidadMaxima,
    this.estadoSync = 'PENDIENTE',
    required this.fechaActualizacion,
  });

  final String idHato;
  final String idPredioFK;
  final String nombre;
  final int capacidadMaxima;
  final String estadoSync;
  final DateTime fechaActualizacion;

  Map<String, Object?> toMap() => {
        'idHato': idHato,
        'idPredioFK': idPredioFK,
        'nombre': nombre,
        'capacidadMaxima': capacidadMaxima,
        'estadoSync': estadoSync,
        'fechaActualizacion': fechaActualizacion.toIso8601String(),
      };

  factory Hato.fromMap(Map<String, Object?> map) => Hato(
        idHato: map['idHato'] as String,
        idPredioFK: map['idPredioFK'] as String,
        nombre: map['nombre'] as String,
        capacidadMaxima: (map['capacidadMaxima'] as num).toInt(),
        estadoSync: (map['estadoSync'] as String?) ?? 'PENDIENTE',
        fechaActualizacion: DateTime.parse(map['fechaActualizacion'] as String),
      );

  @override
  List<Object?> get props => [
        idHato,
        idPredioFK,
        nombre,
        capacidadMaxima,
        estadoSync,
        fechaActualizacion,
      ];
}
