import '../../domain/entities/animal.dart';
import '../models/animal_model.dart';
import '../models/hato_model.dart';
import '../models/predio_model.dart';

/// Datos semilla del contexto ganadero de Tarija (Actividad 3) con UUID v4 válidos para SQL Server.
class DatosSemillaAgroSync {
  static const String idUsuarioBase = 'usr-tarija-001';

  static final DateTime _fechaBase = DateTime.utc(2026, 12, 1, 12, 30);

  static Map<String, Object?> usuarioInicial() => {
        'idUsuario': idUsuarioBase,
        'nombreCompleto': 'Douglas Salinas Prudencio',
        'rol': 'Ganadero',
        'telefono': '72900112',
        'estadoSync': 'SINCRONIZADO',
        'fechaActualizacion': _fechaBase.toIso8601String(),
      };

  static List<PredioModel> prediosIniciales() => [
        PredioModel(
          idPredio: 'pred-palmar-01',
          idUsuarioFK: idUsuarioBase,
          nombre: 'Estancia El Palmar',
          ubicacion: 'Villa Montes – Chaco Tarijeño',
          tipoActividad: 'Ganadero',
          estadoSync: 'SINCRONIZADO',
          fechaActualizacion: _fechaBase,
        ),
        PredioModel(
          idPredio: 'pred-concepcion-02',
          idUsuarioFK: idUsuarioBase,
          nombre: 'Finca La Concepción',
          ubicacion: 'Uriondo – Valle Central',
          tipoActividad: 'Mixto',
          estadoSync: 'SINCRONIZADO',
          fechaActualizacion: _fechaBase,
        ),
      ];

  static List<HatoModel> hatosIniciales() => [
        HatoModel(
          idHato: 'hato-norte-01',
          idPredioFK: 'pred-palmar-01',
          nombre: 'Potrero Norte – Engorde',
          capacidadMaxima: 80,
          estadoSync: 'SINCRONIZADO',
          fechaActualizacion: _fechaBase,
        ),
        HatoModel(
          idHato: 'hato-sur-02',
          idPredioFK: 'pred-palmar-01',
          nombre: 'Potrero Sur – Cría',
          capacidadMaxima: 60,
          estadoSync: 'SINCRONIZADO',
          fechaActualizacion: _fechaBase,
        ),
        HatoModel(
          idHato: 'hato-valle-03',
          idPredioFK: 'pred-concepcion-02',
          nombre: 'Corral Valle – Sinergia Vid',
          capacidadMaxima: 40,
          estadoSync: 'SINCRONIZADO',
          fechaActualizacion: _fechaBase,
        ),
      ];

  static List<AnimalModel> animalesIniciales() => [
        AnimalModel(
          idAnimal: '11111111-1111-4111-8111-111111111101',
          idHatoFK: 'hato-norte-01',
          numeroCaravana: 'TJ-001',
          raza: 'Nelore',
          sexo: 'Macho',
          fechaNacimiento: DateTime(2024, 5, 14),
          pesoActualKg: 425.5,
          estado: 'Activo',
          estadoSync: 'PENDIENTE',
          syncStatus: SyncStatus.pendingInsert,
          fechaActualizacion: _fechaBase,
          updatedAtMs: _fechaBase.millisecondsSinceEpoch,
          isDeleted: false,
        ),
        AnimalModel(
          idAnimal: '11111111-1111-4111-8111-111111111102',
          remoteId: '11111111-1111-4111-8111-111111111102',
          idHatoFK: 'hato-sur-02',
          numeroCaravana: 'TJ-002',
          raza: 'Brahman',
          sexo: 'Hembra',
          fechaNacimiento: DateTime(2023, 11, 20),
          pesoActualKg: 380.0,
          estado: 'Activo',
          estadoSync: 'SINCRONIZADO',
          syncStatus: SyncStatus.synced,
          fechaActualizacion: _fechaBase,
          updatedAtMs: _fechaBase.millisecondsSinceEpoch,
          isDeleted: false,
        ),
        AnimalModel(
          idAnimal: '11111111-1111-4111-8111-111111111103',
          idHatoFK: 'hato-valle-03',
          numeroCaravana: 'TJ-003',
          raza: 'Criollo Chaqueño',
          sexo: 'Hembra',
          fechaNacimiento: DateTime(2024, 2, 8),
          pesoActualKg: 342.0,
          estado: 'Activo',
          estadoSync: 'PENDIENTE',
          syncStatus: SyncStatus.pendingInsert,
          fechaActualizacion: _fechaBase,
          updatedAtMs: _fechaBase.millisecondsSinceEpoch,
          isDeleted: false,
        ),
      ];
}
