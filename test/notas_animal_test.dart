import 'dart:io';

import 'package:agrosync_ganadero_tarija/data/datasources/sqlite_local_datasource.dart';
import 'package:agrosync_ganadero_tarija/data/models/animal_model.dart';
import 'package:agrosync_ganadero_tarija/data/repositories/agro_repository_impl.dart';
import 'package:agrosync_ganadero_tarija/domain/entities/animal.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

void main() {
  group('Notas / observaciones de campo — adjunto local, no sincronizado', () {
    test('AnimalModel conserva notas en el round-trip toMap/fromMap', () {
      final modelo = AnimalModel(
        idAnimal: 'ani-notas-001',
        idHatoFK: 'hato-norte-01',
        numeroCaravana: 'TJ-NOTAS-01',
        raza: 'Nelore',
        sexo: 'Hembra',
        fechaNacimiento: DateTime(2023, 1, 1),
        pesoActualKg: 300.0,
        fechaActualizacion: DateTime.now(),
        notas: 'Vacuna aftosa aplicada 10/12/2026.',
      );

      final reconstruido = AnimalModel.fromMap(modelo.toMap());
      expect(reconstruido.notas, 'Vacuna aftosa aplicada 10/12/2026.');
    });

    test(
      'AnimalModel.fromMap acepta notas ausente (filas antiguas sin la columna)',
      () {
        final sinNotas = AnimalModel(
          idAnimal: 'ani-notas-002',
          idHatoFK: 'hato-norte-01',
          numeroCaravana: 'TJ-NOTAS-02',
          raza: 'Brahman',
          sexo: 'Macho',
          fechaNacimiento: DateTime(2023, 1, 1),
          pesoActualKg: 310.0,
          fechaActualizacion: DateTime.now(),
        );
        final mapa = sinNotas.toMap()..remove('notas');
        final reconstruido = AnimalModel.fromMap(mapa);
        expect(reconstruido.notas, isNull);
      },
    );

    test(
      'no viaja al DTO de sincronización: toSyncDtoJson omite las notas a propósito',
      () {
        final conNotas = AnimalModel(
          idAnimal: 'ani-notas-003',
          idHatoFK: 'hato-norte-01',
          numeroCaravana: 'TJ-NOTAS-03',
          raza: 'Criollo',
          sexo: 'Macho',
          fechaNacimiento: DateTime(2023, 1, 1),
          pesoActualKg: 320.0,
          fechaActualizacion: DateTime.now(),
          notas: 'Cojera leve en pata trasera izquierda.',
        );
        expect(conNotas.toSyncDtoJson().containsKey('notas'), isFalse);
      },
    );

    test(
      'SQLite persiste las notas del bovino y sobrevive a cerrar y reabrir la BD',
      () async {
        final tempDir = Directory.systemTemp.createTempSync(
          'agrosync_notas_test_',
        );
        final dbPath = p.join(tempDir.path, 'agrosync_notas.db');
        addTearDown(() {
          if (tempDir.existsSync()) tempDir.deleteSync(recursive: true);
        });

        final repo1 = AgroRepositoryImpl(
          localDataSource: SqliteLocalDataSource(rutaPersonalizadaDb: dbPath),
        );
        await repo1.inicializar();

        final nuevo = Animal(
          idAnimal: 'ani-notas-sqlite-01',
          idHatoFK: 'hato-norte-01',
          numeroCaravana: 'TJ-NOTAS-SQL',
          raza: 'Nelore',
          sexo: 'Macho',
          fechaNacimiento: DateTime(2024, 1, 1),
          pesoActualKg: 410.0,
          fechaActualizacion: DateTime.now(),
          notas: 'Observación de prueba de persistencia.',
        );
        await repo1.crearAnimal(nuevo);
        await repo1.cerrar();

        final repo2 = AgroRepositoryImpl(
          localDataSource: SqliteLocalDataSource(rutaPersonalizadaDb: dbPath),
        );
        await repo2.inicializar();
        final recuperado = (await repo2.obtenerAnimales(
          consulta: 'TJ-NOTAS-SQL',
        )).first;
        expect(recuperado.notas, 'Observación de prueba de persistencia.');
        await repo2.cerrar();
      },
    );
  });
}
