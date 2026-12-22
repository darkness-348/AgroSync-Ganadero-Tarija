import '../../domain/entities/animal.dart';

/// Modelo de datos (DTO) que adapta la entidad Animal hacia/desde SQLite, localStorage y ASP.NET Core Sync API.
class AnimalModel extends Animal {
  AnimalModel({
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
    super.remoteId,
    super.syncStatus,
    super.updatedAtMs,
    super.isDeleted,
    super.fotoPath,
    super.notas,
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
        remoteId: entity.remoteId,
        syncStatus: entity.syncStatus,
        updatedAtMs: entity.updatedAtMs,
        isDeleted: entity.isDeleted,
        fotoPath: entity.fotoPath,
        notas: entity.notas,
      );

  factory AnimalModel.fromMap(Map<String, Object?> map) {
    final estadoSync = (map['estadoSync'] as String?) ?? 'PENDIENTE';
    final syncIdx = (map['syncStatus'] as num?)?.toInt();
    final syncStatus =
        syncIdx != null && syncIdx >= 0 && syncIdx < SyncStatus.values.length
            ? SyncStatus.values[syncIdx]
            : (estadoSync == 'SINCRONIZADO'
                  ? SyncStatus.synced
                  : SyncStatus.pendingInsert);
    final fechaAct = DateTime.parse(map['fechaActualizacion'] as String);
    final rawDeleted = map['isDeleted'];
    final isDeleted = rawDeleted is bool
        ? rawDeleted
        : ((rawDeleted as num?)?.toInt() ?? 0) == 1;

    return AnimalModel(
      idAnimal: map['idAnimal'] as String,
      idHatoFK: map['idHatoFK'] as String,
      numeroCaravana: map['numeroCaravana'] as String,
      raza: map['raza'] as String,
      sexo: map['sexo'] as String,
      fechaNacimiento: DateTime.parse(map['fechaNacimiento'] as String),
      pesoActualKg: (map['pesoActualKg'] as num).toDouble(),
      estado: (map['estado'] as String?) ?? 'Activo',
      estadoSync: estadoSync,
      fechaActualizacion: fechaAct,
      remoteId: map['remoteId'] as String?,
      syncStatus: syncStatus,
      updatedAtMs:
          (map['updatedAtMs'] as num?)?.toInt() ??
          fechaAct.toUtc().millisecondsSinceEpoch,
      isDeleted: isDeleted,
      fotoPath: map['fotoPath'] as String?,
      notas: map['notas'] as String?,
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
        'remoteId': remoteId,
        'syncStatus': syncStatus.index,
        'updatedAtMs': updatedAtMs,
        'isDeleted': isDeleted ? 1 : 0,
        'fotoPath': fotoPath,
        'notas': notas,
      };

  /// Serialización exacta hacia el DTO de ASP.NET Core (`AnimalSyncDto`).
  Map<String, Object?> toSyncDtoJson() => {
        'id': idAnimal,
        'idHatoFk': idHatoFK,
        'numeroCaravana': numeroCaravana,
        'raza': raza,
        'sexo': sexo,
        'fechaNacimientoIso': fechaNacimiento.toUtc().toIso8601String(),
        'pesoActualKg': pesoActualKg,
        'estado': estado,
        'updatedAtMs': updatedAtMs,
        'isDeleted': isDeleted,
      };

  /// Deserialización exacta desde `GET /api/sync/pull` de ASP.NET Core.
  factory AnimalModel.fromSyncDtoJson(Map<String, dynamic> json) {
    final id = json['id'] as String;
    final updatedAtMs = (json['updatedAtMs'] as num).toInt();
    final fechaAct = DateTime.fromMillisecondsSinceEpoch(
      updatedAtMs,
      isUtc: true,
    ).toLocal();
    final fechaNacStr = (json['fechaNacimientoIso'] as String?) ?? '';
    final fechaNac = DateTime.tryParse(fechaNacStr) ?? DateTime(2024, 1, 1);
    final isDeleted = (json['isDeleted'] as bool?) ?? false;

    return AnimalModel(
      idAnimal: id,
      remoteId: id,
      idHatoFK: (json['idHatoFk'] as String?) ?? 'hato-norte-01',
      numeroCaravana: (json['numeroCaravana'] as String?) ?? 'SIN-CARAVANA',
      raza: (json['raza'] as String?) ?? 'Criollo',
      sexo: (json['sexo'] as String?) ?? 'Macho',
      fechaNacimiento: fechaNac,
      pesoActualKg: (json['pesoActualKg'] as num).toDouble(),
      estado: (json['estado'] as String?) ?? 'Activo',
      estadoSync: 'SINCRONIZADO',
      syncStatus: SyncStatus.synced,
      fechaActualizacion: fechaAct,
      updatedAtMs: updatedAtMs,
      isDeleted: isDeleted,
    );
  }
}
