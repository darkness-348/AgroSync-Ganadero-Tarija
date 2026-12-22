import '../../domain/entities/registro_peso.dart';

/// Modelo de datos (DTO) que adapta RegistroPeso hacia/desde SQLite y localStorage.
class RegistroPesoModel extends RegistroPeso {
  const RegistroPesoModel({
    required super.idRegistro,
    required super.idAnimalFK,
    required super.fecha,
    required super.pesoKg,
  });

  factory RegistroPesoModel.fromEntity(RegistroPeso entity) =>
      RegistroPesoModel(
        idRegistro: entity.idRegistro,
        idAnimalFK: entity.idAnimalFK,
        fecha: entity.fecha,
        pesoKg: entity.pesoKg,
      );

  factory RegistroPesoModel.fromMap(Map<String, Object?> map) =>
      RegistroPesoModel(
        idRegistro: map['idRegistro'] as String,
        idAnimalFK: map['idAnimalFK'] as String,
        fecha: DateTime.parse(map['fecha'] as String),
        pesoKg: (map['pesoKg'] as num).toDouble(),
      );

  Map<String, Object?> toMap() => {
        'idRegistro': idRegistro,
        'idAnimalFK': idAnimalFK,
        'fecha': fecha.toIso8601String(),
        'pesoKg': pesoKg,
        'fechaActualizacion': DateTime.now().toUtc().toIso8601String(),
      };
}
