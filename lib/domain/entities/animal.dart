import 'package:equatable/equatable.dart';

/// Entidad pura de dominio: Ficha individual bovina (Actividad 3 - RF-02).
class Animal extends Equatable {
  const Animal({
    required this.idAnimal,
    required this.idHatoFK,
    required this.numeroCaravana,
    required this.raza,
    required this.sexo,
    required this.fechaNacimiento,
    required this.pesoActualKg,
    this.estado = 'Activo',
    this.estadoSync = 'PENDIENTE',
    required this.fechaActualizacion,
  });

  final String idAnimal;
  final String idHatoFK;
  final String numeroCaravana;
  final String raza;
  final String sexo;
  final DateTime fechaNacimiento;
  final double pesoActualKg;
  final String estado;
  final String estadoSync;
  final DateTime fechaActualizacion;

  Animal copyWith({
    String? idAnimal,
    String? idHatoFK,
    String? numeroCaravana,
    String? raza,
    String? sexo,
    DateTime? fechaNacimiento,
    double? pesoActualKg,
    String? estado,
    String? estadoSync,
    DateTime? fechaActualizacion,
  }) {
    return Animal(
      idAnimal: idAnimal ?? this.idAnimal,
      idHatoFK: idHatoFK ?? this.idHatoFK,
      numeroCaravana: numeroCaravana ?? this.numeroCaravana,
      raza: raza ?? this.raza,
      sexo: sexo ?? this.sexo,
      fechaNacimiento: fechaNacimiento ?? this.fechaNacimiento,
      pesoActualKg: pesoActualKg ?? this.pesoActualKg,
      estado: estado ?? this.estado,
      estadoSync: estadoSync ?? this.estadoSync,
      fechaActualizacion: fechaActualizacion ?? this.fechaActualizacion,
    );
  }

  @override
  List<Object?> get props => [
        idAnimal,
        idHatoFK,
        numeroCaravana,
        raza,
        sexo,
        fechaNacimiento,
        pesoActualKg,
        estado,
        estadoSync,
        fechaActualizacion,
      ];
}
