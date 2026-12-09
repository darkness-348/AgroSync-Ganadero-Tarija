import 'package:equatable/equatable.dart';

/// Entidad Predio (Actividad 3 - RF-01): Propiedad ganadera o vitivinícola en Tarija.
class Predio extends Equatable {
  const Predio({
    required this.idPredio,
    required this.idUsuarioFK,
    required this.nombre,
    required this.ubicacion,
    required this.tipoActividad,
    this.estadoSync = 'PENDIENTE',
    required this.fechaActualizacion,
  });

  final String idPredio;
  final String idUsuarioFK;
  final String nombre;
  final String ubicacion;
  final String tipoActividad;
  final String estadoSync;
  final DateTime fechaActualizacion;

  Map<String, Object?> toMap() => {
        'idPredio': idPredio,
        'idUsuarioFK': idUsuarioFK,
        'nombre': nombre,
        'ubicacion': ubicacion,
        'tipoActividad': tipoActividad,
        'estadoSync': estadoSync,
        'fechaActualizacion': fechaActualizacion.toIso8601String(),
      };

  factory Predio.fromMap(Map<String, Object?> map) => Predio(
        idPredio: map['idPredio'] as String,
        idUsuarioFK: map['idUsuarioFK'] as String,
        nombre: map['nombre'] as String,
        ubicacion: map['ubicacion'] as String,
        tipoActividad: map['tipoActividad'] as String,
        estadoSync: (map['estadoSync'] as String?) ?? 'PENDIENTE',
        fechaActualizacion: DateTime.parse(map['fechaActualizacion'] as String),
      );

  @override
  List<Object?> get props => [
        idPredio,
        idUsuarioFK,
        nombre,
        ubicacion,
        tipoActividad,
        estadoSync,
        fechaActualizacion,
      ];
}
