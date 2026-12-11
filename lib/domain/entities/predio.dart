import 'package:equatable/equatable.dart';

/// Entidad pura de dominio: Predio (Actividad 3 - RF-01).
/// Sin dependencias de frameworks ni de serialización SQLite/JSON.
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
