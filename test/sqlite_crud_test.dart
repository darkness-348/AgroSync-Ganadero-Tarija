import 'dart:io';

import 'package:agrosync_ganadero_tarija/data/datasources/sqlite_local_datasource.dart';
import 'package:agrosync_ganadero_tarija/data/repositories/agro_repository_impl.dart';
import 'package:agrosync_ganadero_tarija/domain/entities/animal.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

void main() {
  late Directory tempDir;
  late String dbPath;

  setUp(() {
    tempDir = Directory.systemTemp.createTempSync('agrosync_sqlite_test_');
    dbPath = p.join(tempDir.path, 'agrosync_test.db');
  });

  tearDown(() {
    if (tempDir.existsSync()) {
      tempDir.deleteSync(recursive: true);
    }
  });

  test(
    'SQLite CRUD completo + persistencia comprobada tras cerrar y reabrir la BD',
    () async {
      final repo1 = AgroRepositoryImpl(
        localDataSource: SqliteLocalDataSource(rutaPersonalizadaDb: dbPath),
      );
      await repo1.inicializar();

      final iniciales = await repo1.obtenerAnimales();
      expect(iniciales.length, 3);

      // CREATE
      final nuevo = Animal(
        idAnimal: 'ani-test-099',
        idHatoFK: 'hato-norte-01',
        numeroCaravana: 'TJ-099',
        raza: 'Brangus',
        sexo: 'Macho',
        fechaNacimiento: DateTime(2024, 3, 10),
        pesoActualKg: 460.0,
        estado: 'Activo',
        estadoSync: 'PENDIENTE',
        fechaActualizacion: DateTime.now(),
      );
      await repo1.crearAnimal(nuevo);

      // READ con búsqueda y filtro estadoSync
      final porRaza = await repo1.obtenerAnimales(consulta: 'brangus');
      expect(porRaza.length, 1);
      expect(porRaza.first.numeroCaravana, 'TJ-099');
      expect(porRaza.first.estadoSync, 'PENDIENTE');

      // Cerrar BD simulando cierre completo de la app
      await repo1.cerrar();

      // Reabrir BD desde cero y confirmar supervivencia del registro
      final repo2 = AgroRepositoryImpl(
        localDataSource: SqliteLocalDataSource(rutaPersonalizadaDb: dbPath),
      );
      await repo2.inicializar();

      final recuperados = await repo2.obtenerAnimales(consulta: 'TJ-099');
      expect(recuperados.length, 1);
      expect(recuperados.first.pesoActualKg, 460.0);

      // UPDATE
      await repo2.actualizarAnimal(
        recuperados.first.copyWith(pesoActualKg: 485.5, estado: 'Vendido'),
      );
      final editado = (await repo2.obtenerAnimales(consulta: 'TJ-099')).first;
      expect(editado.pesoActualKg, 485.5);
      expect(editado.estado, 'Vendido');

      // DELETE
      await repo2.eliminarAnimal(editado.idAnimal);
      final trasEliminar = await repo2.obtenerAnimales(consulta: 'TJ-099');
      expect(trasEliminar, isEmpty);

      await repo2.cerrar();
    },
  );
}
