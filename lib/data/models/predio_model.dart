import '../../domain/entities/predio.dart';

/// Modelo de datos (DTO) que adapta la entidad Predio hacia/desde SQLite y JSON.
class PredioModel extends Predio {
  const PredioModel({
    required super.idPredio,
    required super.idUsuarioFK,
    required super.nombre,
    required super.ubicacion,
    required super.tipoActividad,
    super.estadoSync,
    required super.fechaActualizacion,
  });

  factory PredioModel.fromEntity(Predio entity) => PredioModel(
        idPredio: entity.idPredio,
        idUsuarioFK: entity.idUsuarioFK,
        nombre: entity.nombre,
        ubicacion: entity.ubicacion,
        tipoActividad: entity.tipoActividad,
        estadoSync: entity.estadoSync,
        fechaActualizacion: entity.fechaActualizacion,
      );

  factory PredioModel.fromMap(Map<String, Object?> map) => PredioModel(
        idPredio: map['idPredio'] as String,
        idUsuarioFK: map['idUsuarioFK'] as String,
        nombre: map['nombre'] as String,
        ubicacion: map['ubicacion'] as String,
        tipoActividad: map['tipoActividad'] as String,
        estadoSync: (map['estadoSync'] as String?) ?? 'PENDIENTE',
        fechaActualizacion: DateTime.parse(map['fechaActualizacion'] as String),
      );

  Map<String, Object?> toMap() => {
        'idPredio': idPredio,
        'idUsuarioFK': idUsuarioFK,
        'nombre': nombre,
        'ubicacion': ubicacion,
        'tipoActividad': tipoActividad,
        'estadoSync': estadoSync,
        'fechaActualizacion': fechaActualizacion.toIso8601String(),
      };
}
