import '../../domain/entities/animal.dart';

/// Modelo de datos (DTO) que adapta la entidad Animal hacia/desde SQLite y JSON.
class AnimalModel extends Animal {
  const AnimalModel({
    required super.idAnimal,
    required super.idHatoFK,
    required super.numeroCaravana,
    required super.raza,
    required super.sexo,
    required super.fechaNacimiento,
    required super.pesoActualKg,
    super.estado,
    super.estadoSync,
    required super.fechaActualizacion,
  });

  factory AnimalModel.fromEntity(Animal entity) => AnimalModel(
        idAnimal: entity.idAnimal,
        idHatoFK: entity.idHatoFK,
        numeroCaravana: entity.numeroCaravana,
        raza: entity.raza,
        sexo: entity.sexo,
        fechaNacimiento: entity.fechaNacimiento,
        pesoActualKg: entity.pesoActualKg,
        estado: entity.estado,
        estadoSync: entity.estadoSync,
        fechaActualizacion: entity.fechaActualizacion,
      );

  factory AnimalModel.fromMap(Map<String, Object?> map) => AnimalModel(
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
}
