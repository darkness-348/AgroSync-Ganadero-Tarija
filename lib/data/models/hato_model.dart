import '../../domain/entities/hato.dart';

/// Modelo de datos (DTO) que adapta la entidad Hato hacia/desde SQLite y JSON.
class HatoModel extends Hato {
  const HatoModel({
    required super.idHato,
    required super.idPredioFK,
    required super.nombre,
    required super.capacidadMaxima,
    super.estadoSync,
    required super.fechaActualizacion,
  });

  factory HatoModel.fromEntity(Hato entity) => HatoModel(
        idHato: entity.idHato,
        idPredioFK: entity.idPredioFK,
        nombre: entity.nombre,
        capacidadMaxima: entity.capacidadMaxima,
        estadoSync: entity.estadoSync,
        fechaActualizacion: entity.fechaActualizacion,
      );

  factory HatoModel.fromMap(Map<String, Object?> map) => HatoModel(
        idHato: map['idHato'] as String,
        idPredioFK: map['idPredioFK'] as String,
        nombre: map['nombre'] as String,
        capacidadMaxima: (map['capacidadMaxima'] as num).toInt(),
        estadoSync: (map['estadoSync'] as String?) ?? 'PENDIENTE',
        fechaActualizacion: DateTime.parse(map['fechaActualizacion'] as String),
      );

  Map<String, Object?> toMap() => {
        'idHato': idHato,
        'idPredioFK': idPredioFK,
        'nombre': nombre,
        'capacidadMaxima': capacidadMaxima,
        'estadoSync': estadoSync,
        'fechaActualizacion': fechaActualizacion.toIso8601String(),
      };
}
