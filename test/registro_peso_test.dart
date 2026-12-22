import 'dart:io';

import 'package:agrosync_ganadero_tarija/data/datasources/sqlite_local_datasource.dart';
import 'package:agrosync_ganadero_tarija/data/repositories/agro_repository_impl.dart';
import 'package:agrosync_ganadero_tarija/domain/entities/animal.dart';
import 'package:agrosync_ganadero_tarija/domain/entities/registro_peso.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

void main() {
  group('Historial de peso (RegistroPeso) — RF-09', () {
    late Directory tempDir;
    late String dbPath;
    late AgroRepositoryImpl repo;

    setUp(() async {
      tempDir = Directory.systemTemp.createTempSync('agrosync_peso_test_');
      dbPath = p.join(tempDir.path, 'agrosync_peso.db');
      repo = AgroRepositoryImpl(
        localDataSource: SqliteLocalDataSource(rutaPersonalizadaDb: dbPath),
      );
      await repo.inicializar();
      await repo.crearAnimal(
        Animal(
          idAnimal: 'ani-peso-01',
          idHatoFK: 'hato-norte-01',
          numeroCaravana: 'TJ-PESO-01',
          raza: 'Nelore',
          sexo: 'Macho',
          fechaNacimiento: DateTime(2023, 1, 1),
          pesoActualKg: 300.0,
          fechaActualizacion: DateTime.now(),
        ),
      );
    });

    tearDown(() async {
      await repo.cerrar();
      if (tempDir.existsSync()) tempDir.deleteSync(recursive: true);
    });

    test(
      'agregarRegistroPeso persiste el pesaje y obtenerHistorialPeso lo recupera',
      () async {
        await repo.agregarRegistroPeso(
          RegistroPeso(
            idRegistro: 'reg-01',
            idAnimalFK: 'ani-peso-01',
            fecha: DateTime(2026, 1, 10),
            pesoKg: 310.0,
          ),
        );

        final historial = await repo.obtenerHistorialPeso('ani-peso-01');
        expect(historial, hasLength(1));
        expect(historial.first.pesoKg, 310.0);
        expect(historial.first.fecha, DateTime(2026, 1, 10));
      },
    );

    test('el historial se devuelve ordenado por fecha ascendente', () async {
      await repo.agregarRegistroPeso(
        RegistroPeso(
          idRegistro: 'reg-b',
          idAnimalFK: 'ani-peso-01',
          fecha: DateTime(2026, 3, 1),
          pesoKg: 340.0,
        ),
      );
      await repo.agregarRegistroPeso(
        RegistroPeso(
          idRegistro: 'reg-a',
          idAnimalFK: 'ani-peso-01',
          fecha: DateTime(2026, 1, 1),
          pesoKg: 320.0,
        ),
      );

      final historial = await repo.obtenerHistorialPeso('ani-peso-01');
      expect(historial.map((r) => r.idRegistro).toList(), ['reg-a', 'reg-b']);
    });

    test(
      'eliminarRegistroPeso quita el pesaje del historial',
      () async {
        await repo.agregarRegistroPeso(
          RegistroPeso(
            idRegistro: 'reg-eliminar',
            idAnimalFK: 'ani-peso-01',
            fecha: DateTime(2026, 2, 1),
            pesoKg: 330.0,
          ),
        );
        await repo.eliminarRegistroPeso('reg-eliminar');

        final historial = await repo.obtenerHistorialPeso('ani-peso-01');
        expect(historial, isEmpty);
      },
    );

    test(
      'el historial de peso sobrevive a cerrar y reabrir la base de datos',
      () async {
        await repo.agregarRegistroPeso(
          RegistroPeso(
            idRegistro: 'reg-persistente',
            idAnimalFK: 'ani-peso-01',
            fecha: DateTime(2026, 4, 1),
            pesoKg: 350.0,
          ),
        );
        await repo.cerrar();

        final repo2 = AgroRepositoryImpl(
          localDataSource: SqliteLocalDataSource(rutaPersonalizadaDb: dbPath),
        );
        await repo2.inicializar();
        final historial = await repo2.obtenerHistorialPeso('ani-peso-01');
        expect(historial, hasLength(1));
        expect(historial.first.pesoKg, 350.0);
        await repo2.cerrar();
      },
    );
  });
}
