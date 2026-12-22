import 'dart:async';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../../domain/entities/animal.dart';
import '../models/animal_model.dart';
import '../models/hato_model.dart';
import '../models/predio_model.dart';
import '../models/registro_peso_model.dart';
import 'agro_local_datasource.dart';
import 'datos_semilla_agrosync.dart';

/// Fuente de datos local real en SQLite (Android, iOS, Desktop y Tests).
/// Implementa los 5 metadatos de resiliencia, Soft Delete, transacciones batch y Stream reactivo.
class SqliteLocalDataSource implements AgroLocalDataSource {
  SqliteLocalDataSource({this.rutaPersonalizadaDb});

  final String? rutaPersonalizadaDb;
  Database? _db;
  final _animalesController = StreamController<List<AnimalModel>>.broadcast();

  static bool _ffiInicializado = false;

  Future<Database> _obtenerDb() async {
    if (_db != null && _db!.isOpen) return _db!;

    if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
      if (!_ffiInicializado) {
        sqfliteFfiInit();
        _ffiInicializado = true;
      }
      databaseFactory = databaseFactoryFfi;
    }

    final ruta = rutaPersonalizadaDb ??
        p.join(await getDatabasesPath(), 'agrosync_ganadero_tarija.db');

    _db = await openDatabase(
      ruta,
      version: 4,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: (db, version) async {
        await _crearEsquema(db);
        await _sembrarDatosIniciales(db);
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute('ALTER TABLE Animal ADD COLUMN remoteId TEXT');
          await db.execute(
            'ALTER TABLE Animal ADD COLUMN syncStatus INTEGER NOT NULL DEFAULT 1',
          );
          await db.execute(
            'ALTER TABLE Animal ADD COLUMN updatedAtMs INTEGER NOT NULL DEFAULT 0',
          );
          await db.execute(
            'ALTER TABLE Animal ADD COLUMN isDeleted INTEGER NOT NULL DEFAULT 0',
          );
          await db.execute('''
            CREATE TABLE IF NOT EXISTS SyncMetadata (
              clave TEXT PRIMARY KEY,
              valorInt INTEGER NOT NULL
            )
          ''');
        }
        if (oldVersion < 3) {
          await db.execute('ALTER TABLE Animal ADD COLUMN fotoPath TEXT');
        }
        if (oldVersion < 4) {
          await db.execute('ALTER TABLE Animal ADD COLUMN notas TEXT');
          await db.execute('''
            CREATE TABLE IF NOT EXISTS RegistroPeso (
              idRegistro TEXT PRIMARY KEY,
              idAnimalFK TEXT NOT NULL,
              fecha TEXT NOT NULL,
              pesoKg REAL NOT NULL,
              fechaActualizacion TEXT NOT NULL,
              FOREIGN KEY (idAnimalFK) REFERENCES Animal(idAnimal) ON DELETE CASCADE
            )
          ''');
        }
      },
    );

    return _db!;
  }

  Future<void> _emitirSnapshotActual() async {
    if (_animalesController.isClosed) return;
    final lista = await obtenerAnimales();
    if (!_animalesController.isClosed) {
      _animalesController.add(List<AnimalModel>.unmodifiable(lista));
    }
  }

  Future<void> _crearEsquema(Database db) async {
    await db.execute('''
      CREATE TABLE Usuario (
        idUsuario TEXT PRIMARY KEY,
        nombreCompleto TEXT NOT NULL,
        rol TEXT NOT NULL,
        telefono TEXT NOT NULL,
        estadoSync TEXT NOT NULL DEFAULT 'PENDIENTE',
        fechaActualizacion TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE Predio (
        idPredio TEXT PRIMARY KEY,
        idUsuarioFK TEXT NOT NULL,
        nombre TEXT NOT NULL,
        ubicacion TEXT NOT NULL,
        tipoActividad TEXT NOT NULL,
        estadoSync TEXT NOT NULL DEFAULT 'PENDIENTE',
        fechaActualizacion TEXT NOT NULL,
        FOREIGN KEY (idUsuarioFK) REFERENCES Usuario(idUsuario)
      )
    ''');

    await db.execute('''
      CREATE TABLE Hato (
        idHato TEXT PRIMARY KEY,
        idPredioFK TEXT NOT NULL,
        nombre TEXT NOT NULL,
        capacidadMaxima INTEGER NOT NULL,
        estadoSync TEXT NOT NULL DEFAULT 'PENDIENTE',
        fechaActualizacion TEXT NOT NULL,
        FOREIGN KEY (idPredioFK) REFERENCES Predio(idPredio) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE Animal (
        idAnimal TEXT PRIMARY KEY,
        remoteId TEXT,
        idHatoFK TEXT NOT NULL,
        numeroCaravana TEXT NOT NULL,
        raza TEXT NOT NULL,
        sexo TEXT NOT NULL,
        fechaNacimiento TEXT NOT NULL,
        pesoActualKg REAL NOT NULL,
        estado TEXT NOT NULL DEFAULT 'Activo',
        estadoSync TEXT NOT NULL DEFAULT 'PENDIENTE',
        syncStatus INTEGER NOT NULL DEFAULT 1,
        fechaActualizacion TEXT NOT NULL,
        updatedAtMs INTEGER NOT NULL,
        isDeleted INTEGER NOT NULL DEFAULT 0,
        fotoPath TEXT,
        notas TEXT,
        FOREIGN KEY (idHatoFK) REFERENCES Hato(idHato)
      )
    ''');

    await db.execute('''
      CREATE TABLE RegistroPeso (
        idRegistro TEXT PRIMARY KEY,
        idAnimalFK TEXT NOT NULL,
        fecha TEXT NOT NULL,
        pesoKg REAL NOT NULL,
        fechaActualizacion TEXT NOT NULL,
        FOREIGN KEY (idAnimalFK) REFERENCES Animal(idAnimal) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE EventoSanitario (
        idEvento TEXT PRIMARY KEY,
        idAnimalFK TEXT NOT NULL,
        idUsuarioFK TEXT NOT NULL,
        tipoEvento TEXT NOT NULL,
        productoAplicado TEXT,
        dosis TEXT,
        validadoVeterinario INTEGER NOT NULL DEFAULT 0,
        fechaEvento TEXT NOT NULL,
        proximoRecordatorio TEXT,
        estadoSync TEXT NOT NULL DEFAULT 'PENDIENTE',
        fechaActualizacion TEXT NOT NULL,
        FOREIGN KEY (idAnimalFK) REFERENCES Animal(idAnimal) ON DELETE CASCADE,
        FOREIGN KEY (idUsuarioFK) REFERENCES Usuario(idUsuario)
      )
    ''');

    await db.execute('''
      CREATE TABLE SyncMetadata (
        clave TEXT PRIMARY KEY,
        valorInt INTEGER NOT NULL
      )
    ''');
  }

  Future<void> _sembrarDatosIniciales(Database db) async {
    await db.transaction((txn) async {
      final batch = txn.batch();
      batch.insert('Usuario', DatosSemillaAgroSync.usuarioInicial());

      for (final predio in DatosSemillaAgroSync.prediosIniciales()) {
        batch.insert('Predio', predio.toMap());
      }
      for (final hato in DatosSemillaAgroSync.hatosIniciales()) {
        batch.insert('Hato', hato.toMap());
      }
      for (final animal in DatosSemillaAgroSync.animalesIniciales()) {
        batch.insert('Animal', animal.toMap());
      }
      batch.insert('SyncMetadata', {'clave': 'lastSyncMs', 'valorInt': 0});
      await batch.commit(noResult: true);
    });
  }

  @override
  Future<void> inicializar() async {
    await _obtenerDb();
    await _emitirSnapshotActual();
  }

  @override
  Stream<List<AnimalModel>> observarAnimales() => _animalesController.stream;

  @override
  Future<List<PredioModel>> obtenerPredios() async {
    final db = await _obtenerDb();
    final filas = await db.query('Predio', orderBy: 'nombre ASC');
    return filas.map(PredioModel.fromMap).toList();
  }

  @override
  Future<List<HatoModel>> obtenerHatos() async {
    final db = await _obtenerDb();
    final filas = await db.query('Hato', orderBy: 'nombre ASC');
    return filas.map(HatoModel.fromMap).toList();
  }

  @override
  Future<List<AnimalModel>> obtenerAnimales({
    String? consulta,
    String? estadoSync,
  }) async {
    final db = await _obtenerDb();
    final condiciones = <String>['isDeleted = 0'];
    final argumentos = <Object?>[];

    if (consulta != null && consulta.trim().isNotEmpty) {
      final patron = '%${consulta.trim().toLowerCase()}%';
      condiciones.add('(LOWER(numeroCaravana) LIKE ? OR LOWER(raza) LIKE ?)');
      argumentos.addAll([patron, patron]);
    }

    if (estadoSync != null && estadoSync.trim().isNotEmpty) {
      condiciones.add('estadoSync = ?');
      argumentos.add(estadoSync);
    }

    final filas = await db.query(
      'Animal',
      where: condiciones.join(' AND '),
      whereArgs: argumentos.isEmpty ? null : argumentos,
      orderBy: 'updatedAtMs DESC, numeroCaravana ASC',
    );

    return filas.map(AnimalModel.fromMap).toList();
  }

  @override
  Future<AnimalModel> crearAnimal(AnimalModel animal) async {
    final db = await _obtenerDb();
    final duplicada = await db.query(
      'Animal',
      where: 'LOWER(numeroCaravana) = ? AND isDeleted = 0',
      whereArgs: [animal.numeroCaravana.trim().toLowerCase()],
      limit: 1,
    );
    if (duplicada.isNotEmpty) {
      throw StateError(
        'Ya existe un bovino activo con la caravana "${animal.numeroCaravana}".',
      );
    }

    final ahora = DateTime.now().toUtc();
    final registro = AnimalModel.fromEntity(
      animal.copyWith(
        estadoSync: 'PENDIENTE',
        syncStatus: SyncStatus.pendingInsert,
        fechaActualizacion: ahora.toLocal(),
        updatedAtMs: ahora.millisecondsSinceEpoch,
        isDeleted: false,
      ),
    );
    await db.insert(
      'Animal',
      registro.toMap(),
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
    await _emitirSnapshotActual();
    return registro;
  }

  @override
  Future<int> crearAnimalesEnLote(List<AnimalModel> animales) async {
    if (animales.isEmpty) return 0;
    final db = await _obtenerDb();
    var insertados = 0;
    final ahora = DateTime.now().toUtc();

    await db.transaction((txn) async {
      final batch = txn.batch();
      for (final animal in animales) {
        final registro = AnimalModel.fromEntity(
          animal.copyWith(
            estadoSync: 'PENDIENTE',
            syncStatus: SyncStatus.pendingInsert,
            fechaActualizacion: ahora.toLocal(),
            updatedAtMs: ahora.millisecondsSinceEpoch,
            isDeleted: false,
          ),
        );
        batch.insert(
          'Animal',
          registro.toMap(),
          conflictAlgorithm: ConflictAlgorithm.ignore,
        );
      }
      final resultados = await batch.commit(noResult: false);
      insertados = resultados.where((id) => id is int && id > 0).length;
    });

    await _emitirSnapshotActual();
    return insertados;
  }

  @override
  Future<AnimalModel> actualizarAnimal(AnimalModel animal) async {
    final db = await _obtenerDb();
    final existentes = await db.query(
      'Animal',
      where: 'idAnimal = ?',
      whereArgs: [animal.idAnimal],
      limit: 1,
    );
    if (existentes.isEmpty) {
      throw StateError(
        'No se encontró el animal con ID ${animal.idAnimal}.',
      );
    }

    final actual = AnimalModel.fromMap(existentes.first);
    final nuevoSyncStatus = actual.syncStatus == SyncStatus.pendingInsert
        ? SyncStatus.pendingInsert
        : SyncStatus.pendingUpdate;
    final ahora = DateTime.now().toUtc();

    final actualizado = AnimalModel.fromEntity(
      animal.copyWith(
        estadoSync: 'PENDIENTE',
        syncStatus: nuevoSyncStatus,
        remoteId: actual.remoteId,
        fechaActualizacion: ahora.toLocal(),
        updatedAtMs: ahora.millisecondsSinceEpoch,
        isDeleted: false,
      ),
    );

    await db.update(
      'Animal',
      actualizado.toMap(),
      where: 'idAnimal = ?',
      whereArgs: [actualizado.idAnimal],
    );
    await _emitirSnapshotActual();
    return actualizado;
  }

  @override
  Future<void> eliminarAnimal(String idAnimal) async {
    final db = await _obtenerDb();
    final filas = await db.query(
      'Animal',
      where: 'idAnimal = ?',
      whereArgs: [idAnimal],
      limit: 1,
    );
    if (filas.isEmpty) return;

    final existente = AnimalModel.fromMap(filas.first);
    if (existente.syncStatus == SyncStatus.pendingInsert &&
        existente.remoteId == null) {
      await db.delete('Animal', where: 'idAnimal = ?', whereArgs: [idAnimal]);
    } else {
      // Soft Delete (borrado lógico) para propagar eliminación al servidor Windows
      final ahora = DateTime.now().toUtc();
      await db.update(
        'Animal',
        {
          'isDeleted': 1,
          'syncStatus': SyncStatus.pendingDelete.index,
          'estadoSync': 'PENDIENTE',
          'updatedAtMs': ahora.millisecondsSinceEpoch,
          'fechaActualizacion': ahora.toLocal().toIso8601String(),
        },
        where: 'idAnimal = ?',
        whereArgs: [idAnimal],
      );
    }
    await _emitirSnapshotActual();
  }

  @override
  Future<int> sincronizarPendientes() async {
    final db = await _obtenerDb();
    final ahora = DateTime.now().toUtc();
    final actualizados = await db.update(
      'Animal',
      {
        'estadoSync': 'SINCRONIZADO',
        'syncStatus': SyncStatus.synced.index,
        'fechaActualizacion': ahora.toLocal().toIso8601String(),
      },
      where: 'estadoSync = ? AND isDeleted = 0',
      whereArgs: ['PENDIENTE'],
    );
    if (actualizados > 0) {
      await _emitirSnapshotActual();
    }
    return actualizados;
  }

  @override
  Future<List<AnimalModel>> obtenerPendientesSync() async {
    final db = await _obtenerDb();
    final filas = await db.query(
      'Animal',
      where: 'syncStatus != ?',
      whereArgs: [SyncStatus.synced.index],
    );
    return filas.map(AnimalModel.fromMap).toList();
  }

  @override
  Future<void> confirmarPushExitoso(List<AnimalModel> confirmados) async {
    if (confirmados.isEmpty) return;
    final db = await _obtenerDb();

    await db.transaction((txn) async {
      for (final item in confirmados) {
        if (item.isDeleted) {
          await txn.delete(
            'Animal',
            where: 'idAnimal = ?',
            whereArgs: [item.idAnimal],
          );
        } else {
          await txn.update(
            'Animal',
            {
              'remoteId': item.idAnimal,
              'syncStatus': SyncStatus.synced.index,
              'estadoSync': 'SINCRONIZADO',
            },
            where: 'idAnimal = ?',
            whereArgs: [item.idAnimal],
          );
        }
      }
    });

    await _emitirSnapshotActual();
  }

  @override
  Future<int> aplicarCambiosPull(List<AnimalModel> remotos) async {
    if (remotos.isEmpty) return 0;
    final db = await _obtenerDb();
    var aplicados = 0;

    final hatos = await obtenerHatos();
    final hatoDefault = hatos.isNotEmpty ? hatos.first.idHato : 'hato-norte-01';
    final idsHatosValidos = hatos.map((h) => h.idHato).toSet();

    await db.transaction((txn) async {
      for (final remoto in remotos) {
        final filas = await txn.query(
          'Animal',
          where: 'idAnimal = ?',
          whereArgs: [remoto.idAnimal],
          limit: 1,
        );
        final local = filas.isEmpty ? null : AnimalModel.fromMap(filas.first);

        if (remoto.isDeleted) {
          if (local != null) {
            await txn.delete(
              'Animal',
              where: 'idAnimal = ?',
              whereArgs: [remoto.idAnimal],
            );
            aplicados++;
          }
        } else if (local == null ||
            local.syncStatus == SyncStatus.synced ||
            remoto.updatedAtMs > local.updatedAtMs) {
          final idHatoSeguro = idsHatosValidos.contains(remoto.idHatoFK)
              ? remoto.idHatoFK
              : hatoDefault;
          final registro = AnimalModel.fromEntity(
            remoto.copyWith(
              idHatoFK: idHatoSeguro,
              remoteId: remoto.idAnimal,
              syncStatus: SyncStatus.synced,
              estadoSync: 'SINCRONIZADO',
              isDeleted: false,
            ),
          );
          await txn.insert(
            'Animal',
            registro.toMap(),
            conflictAlgorithm: ConflictAlgorithm.replace,
          );
          aplicados++;
        }
      }
    });

    await _emitirSnapshotActual();
    return aplicados;
  }

  @override
  Future<int> obtenerLastSyncMs() async {
    final db = await _obtenerDb();
    final filas = await db.query(
      'SyncMetadata',
      where: 'clave = ?',
      whereArgs: ['lastSyncMs'],
      limit: 1,
    );
    if (filas.isEmpty) return 0;
    return (filas.first['valorInt'] as num).toInt();
  }

  @override
  Future<void> guardarLastSyncMs(int epochMs) async {
    final db = await _obtenerDb();
    await db.insert(
      'SyncMetadata',
      {'clave': 'lastSyncMs', 'valorInt': epochMs},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<void> cerrar() async {
    if (!_animalesController.isClosed) {
      await _animalesController.close();
    }
    if (_db != null && _db!.isOpen) {
      await _db!.close();
    }
    _db = null;
  }

  @override
  Future<List<RegistroPesoModel>> obtenerHistorialPeso(
    String idAnimalFK,
  ) async {
    final db = await _obtenerDb();
    final filas = await db.query(
      'RegistroPeso',
      where: 'idAnimalFK = ?',
      whereArgs: [idAnimalFK],
      orderBy: 'fecha ASC',
    );
    return filas.map(RegistroPesoModel.fromMap).toList();
  }

  @override
  Future<RegistroPesoModel> agregarRegistroPeso(
    RegistroPesoModel registro,
  ) async {
    final db = await _obtenerDb();
    await db.insert('RegistroPeso', registro.toMap());
    return registro;
  }

  @override
  Future<void> eliminarRegistroPeso(String idRegistro) async {
    final db = await _obtenerDb();
    await db.delete(
      'RegistroPeso',
      where: 'idRegistro = ?',
      whereArgs: [idRegistro],
    );
  }
}
