import 'package:equatable/equatable.dart';

/// Estado granular de sincronización Offline-First (Actividad 7 - Criterio 2).
enum SyncStatus {
  synced,
  pendingInsert,
  pendingUpdate,
  pendingDelete,
}

/// Entidad pura de dominio: Ficha individual bovina con los 5 metadatos de resiliencia:
/// idAnimal (UUID), remoteId, syncStatus, updatedAtMs (Epoch UTC ms) e isDeleted (Soft Delete).
class Animal extends Equatable {
  Animal({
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
    this.remoteId,
    SyncStatus? syncStatus,
    int? updatedAtMs,
    this.isDeleted = false,
    this.fotoPath,
    this.notas,
  }) : syncStatus =
           syncStatus ??
           (estadoSync == 'SINCRONIZADO'
               ? SyncStatus.synced
               : SyncStatus.pendingInsert),
       updatedAtMs =
           updatedAtMs ?? fechaActualizacion.toUtc().millisecondsSinceEpoch;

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

  // Metadatos de Resiliencia (Ecosistema Híbrido Offline-First)
  final String? remoteId;
  final SyncStatus syncStatus;
  final int updatedAtMs;
  final bool isDeleted;

  /// Ruta local (o data URI en Web) de la foto del bovino. Adjunto local: no viaja al backend de sincronización.
  final String? fotoPath;

  /// Observaciones de campo (vacunas, tratamientos, incidencias). Adjunto local: no viaja al backend de sincronización.
  final String? notas;

  bool get estaSincronizado => syncStatus == SyncStatus.synced;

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
    Object? remoteId = _sinCambio,
    SyncStatus? syncStatus,
    int? updatedAtMs,
    bool? isDeleted,
    Object? fotoPath = _sinCambio,
    Object? notas = _sinCambio,
  }) {
    final nuevoSyncStatus =
        syncStatus ??
        (estadoSync != null
            ? (estadoSync == 'SINCRONIZADO'
                  ? SyncStatus.synced
                  : (this.syncStatus == SyncStatus.synced
                        ? SyncStatus.pendingUpdate
                        : this.syncStatus))
            : this.syncStatus);
    final nuevoEstadoSync =
        estadoSync ??
        (nuevoSyncStatus == SyncStatus.synced ? 'SINCRONIZADO' : 'PENDIENTE');
    final nuevaFecha = fechaActualizacion ?? this.fechaActualizacion;

    return Animal(
      idAnimal: idAnimal ?? this.idAnimal,
      idHatoFK: idHatoFK ?? this.idHatoFK,
      numeroCaravana: numeroCaravana ?? this.numeroCaravana,
      raza: raza ?? this.raza,
      sexo: sexo ?? this.sexo,
      fechaNacimiento: fechaNacimiento ?? this.fechaNacimiento,
      pesoActualKg: pesoActualKg ?? this.pesoActualKg,
      estado: estado ?? this.estado,
      estadoSync: nuevoEstadoSync,
      fechaActualizacion: nuevaFecha,
      remoteId: identical(remoteId, _sinCambio)
          ? this.remoteId
          : remoteId as String?,
      syncStatus: nuevoSyncStatus,
      updatedAtMs:
          updatedAtMs ??
          (fechaActualizacion != null
              ? fechaActualizacion.toUtc().millisecondsSinceEpoch
              : this.updatedAtMs),
      isDeleted: isDeleted ?? this.isDeleted,
      fotoPath: identical(fotoPath, _sinCambio)
          ? this.fotoPath
          : fotoPath as String?,
      notas: identical(notas, _sinCambio) ? this.notas : notas as String?,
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
        remoteId,
        syncStatus,
        updatedAtMs,
        isDeleted,
        fotoPath,
        notas,
      ];
}

const Object _sinCambio = Object();
