import 'package:equatable/equatable.dart';

/// Entidad pura de dominio: Hato / potrero dentro de un Predio (Actividad 3 - RF-01).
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
