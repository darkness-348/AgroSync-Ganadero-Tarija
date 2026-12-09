import 'package:equatable/equatable.dart';

/// Entidad principal Animal (Actividad 3 - RF-02): Ficha individual de cada cabeza de ganado.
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

  Map<String, Object?> toMap() => {
        'idAnimal': idAnimal,
        'idHatoFK': idHatoFK,
        'numeroCaravana': numeroCaravana,
        'raza': raza,
        'sexo': sexo,
        'fechaNacimiento': fechaNacimiento.toIso8601String(),
        'pesoActualKg': pesoActualKg,
        'estado': estado,
        'estadoSync': estadoSync,
        'fechaActualizacion': fechaActualizacion.toIso8601String(),
      };

  factory Animal.fromMap(Map<String, Object?> map) => Animal(
        idAnimal: map['idAnimal'] as String,
        idHatoFK: map['idHatoFK'] as String,
        numeroCaravana: map['numeroCaravana'] as String,
        raza: map['raza'] as String,
        sexo: map['sexo'] as String,
        fechaNacimiento: DateTime.parse(map['fechaNacimiento'] as String),
        pesoActualKg: (map['pesoActualKg'] as num).toDouble(),
        estado: (map['estado'] as String?) ?? 'Activo',
        estadoSync: (map['estadoSync'] as String?) ?? 'PENDIENTE',
        fechaActualizacion: DateTime.parse(map['fechaActualizacion'] as String),
      );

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
