import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../models/animal_model.dart';
import '../models/hato_model.dart';
import '../models/predio_model.dart';
import 'agro_local_datasource.dart';
import 'datos_semilla_agrosync.dart';

/// Fuente de datos local real en SQLite (Android, iOS, Desktop y Tests).
/// Fiel al modelo relacional (PK/FK, ISO 8601 y estadoSync) de la Actividad 3.
class SqliteLocalDataSource implements AgroLocalDataSource {
  SqliteLocalDataSource({this.rutaPersonalizadaDb});

  final String? rutaPersonalizadaDb;
  Database? _db;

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
      version: 1,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: (db, version) async {
        await _crearEsquema(db);
        await _sembrarDatosIniciales(db);
      },
    );

    return _db!;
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
        idHatoFK TEXT NOT NULL,
        numeroCaravana TEXT NOT NULL UNIQUE,
        raza TEXT NOT NULL,
        sexo TEXT NOT NULL,
        fechaNacimiento TEXT NOT NULL,
        pesoActualKg REAL NOT NULL,
        estado TEXT NOT NULL DEFAULT 'Activo',
        estadoSync TEXT NOT NULL DEFAULT 'PENDIENTE',
        fechaActualizacion TEXT NOT NULL,
        FOREIGN KEY (idHatoFK) REFERENCES Hato(idHato)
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
  }

  Future<void> _sembrarDatosIniciales(Database db) async {
    await db.insert('Usuario', DatosSemillaAgroSync.usuarioInicial());

    for (final predio in DatosSemillaAgroSync.prediosIniciales()) {
      await db.insert('Predio', predio.toMap());
    }

    for (final hato in DatosSemillaAgroSync.hatosIniciales()) {
      await db.insert('Hato', hato.toMap());
    }

    for (final animal in DatosSemillaAgroSync.animalesIniciales()) {
      await db.insert('Animal', animal.toMap());
    }
  }

  @override
  Future<void> inicializar() async {
    await _obtenerDb();
  }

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
    final condiciones = <String>[];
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
      where: condiciones.isEmpty ? null : condiciones.join(' AND '),
      whereArgs: argumentos.isEmpty ? null : argumentos,
      orderBy: 'fechaActualizacion DESC, numeroCaravana ASC',
    );

    return filas.map(AnimalModel.fromMap).toList();
  }

  @override
  Future<AnimalModel> crearAnimal(AnimalModel animal) async {
    final db = await _obtenerDb();
    final registro = AnimalModel.fromEntity(
      animal.copyWith(
        estadoSync: 'PENDIENTE',
        fechaActualizacion: DateTime.now(),
      ),
    );
    await db.insert(
      'Animal',
      registro.toMap(),
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
    return registro;
  }

  @override
  Future<AnimalModel> actualizarAnimal(AnimalModel animal) async {
    final db = await _obtenerDb();
    final actualizado = AnimalModel.fromEntity(
      animal.copyWith(fechaActualizacion: DateTime.now()),
    );
    final afectados = await db.update(
      'Animal',
      actualizado.toMap(),
      where: 'idAnimal = ?',
      whereArgs: [actualizado.idAnimal],
    );
    if (afectados == 0) {
      throw StateError(
        'No se encontró el animal con ID ${actualizado.idAnimal}.',
      );
    }
    return actualizado;
  }

  @override
  Future<void> eliminarAnimal(String idAnimal) async {
    final db = await _obtenerDb();
    await db.delete(
      'Animal',
      where: 'idAnimal = ?',
      whereArgs: [idAnimal],
    );
  }

  @override
  Future<int> sincronizarPendientes() async {
    final db = await _obtenerDb();
    final ahora = DateTime.now().toIso8601String();
    return db.update(
      'Animal',
      {
        'estadoSync': 'SINCRONIZADO',
        'fechaActualizacion': ahora,
      },
      where: 'estadoSync = ?',
      whereArgs: ['PENDIENTE'],
    );
  }

  @override
  Future<void> cerrar() async {
    if (_db != null && _db!.isOpen) {
      await _db!.close();
    }
    _db = null;
  }
}
