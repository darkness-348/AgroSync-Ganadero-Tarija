import 'dart:convert';
import 'dart:io';

import 'package:agrosync_ganadero_tarija/core/media/foto_animal_provider.dart';
import 'package:agrosync_ganadero_tarija/data/datasources/sqlite_local_datasource.dart';
import 'package:agrosync_ganadero_tarija/data/models/animal_model.dart';
import 'package:agrosync_ganadero_tarija/data/repositories/agro_repository_impl.dart';
import 'package:agrosync_ganadero_tarija/domain/entities/animal.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

void main() {
  group('Foto de galería (fotoPath) — adjunto local, no sincronizado', () {
    test('AnimalModel conserva fotoPath en el round-trip toMap/fromMap', () {
      final modelo = AnimalModel(
        idAnimal: 'ani-foto-001',
        idHatoFK: 'hato-norte-01',
        numeroCaravana: 'TJ-FOTO-01',
        raza: 'Nelore',
        sexo: 'Hembra',
        fechaNacimiento: DateTime(2023, 1, 1),
        pesoActualKg: 300.0,
        fechaActualizacion: DateTime.now(),
        fotoPath: '/datos/app/fotos/tj-foto-01.jpg',
      );

      final reconstruido = AnimalModel.fromMap(modelo.toMap());
      expect(reconstruido.fotoPath, '/datos/app/fotos/tj-foto-01.jpg');
    });

    test(
      'AnimalModel.fromMap acepta fotoPath ausente (filas antiguas sin la columna)',
      () {
        final sinFoto = AnimalModel(
          idAnimal: 'ani-foto-002',
          idHatoFK: 'hato-norte-01',
          numeroCaravana: 'TJ-FOTO-02',
          raza: 'Brahman',
          sexo: 'Macho',
          fechaNacimiento: DateTime(2023, 1, 1),
          pesoActualKg: 310.0,
          fechaActualizacion: DateTime.now(),
        );
        final mapa = sinFoto.toMap()..remove('fotoPath');
        final reconstruido = AnimalModel.fromMap(mapa);
        expect(reconstruido.fotoPath, isNull);
      },
    );

    test(
      'no viaja al DTO de sincronización: toSyncDtoJson omite la foto a propósito',
      () {
        final conFoto = AnimalModel(
          idAnimal: 'ani-foto-003',
          idHatoFK: 'hato-norte-01',
          numeroCaravana: 'TJ-FOTO-03',
          raza: 'Criollo',
          sexo: 'Macho',
          fechaNacimiento: DateTime(2023, 1, 1),
          pesoActualKg: 320.0,
          fechaActualizacion: DateTime.now(),
          fotoPath: '/datos/app/fotos/tj-foto-03.jpg',
        );
        expect(conFoto.toSyncDtoJson().containsKey('fotoPath'), isFalse);
      },
    );

    test('fotoAnimalProvider resuelve un data URI en base64 a MemoryImage', () {
      final bytesFalsos = base64Encode(List<int>.filled(16, 1));
      final uri = 'data:image/jpeg;base64,$bytesFalsos';
      final provider = fotoAnimalProvider(uri);
      expect(provider, isA<MemoryImage>());
    });

    test('fotoAnimalProvider devuelve null sin foto o con archivo inexistente', () {
      expect(fotoAnimalProvider(null), isNull);
      expect(fotoAnimalProvider(''), isNull);
      expect(fotoAnimalProvider('/ruta/que/no/existe.jpg'), isNull);
    });

    test(
      'SQLite persiste la foto del bovino y sobrevive a cerrar y reabrir la BD',
      () async {
        final tempDir = Directory.systemTemp.createTempSync(
          'agrosync_foto_test_',
        );
        final dbPath = p.join(tempDir.path, 'agrosync_foto.db');
        addTearDown(() {
          if (tempDir.existsSync()) tempDir.deleteSync(recursive: true);
        });

        final repo1 = AgroRepositoryImpl(
          localDataSource: SqliteLocalDataSource(rutaPersonalizadaDb: dbPath),
        );
        await repo1.inicializar();

        final nuevo = Animal(
          idAnimal: 'ani-foto-sqlite-01',
          idHatoFK: 'hato-norte-01',
          numeroCaravana: 'TJ-FOTO-SQL',
          raza: 'Nelore',
          sexo: 'Macho',
          fechaNacimiento: DateTime(2024, 1, 1),
          pesoActualKg: 410.0,
          fechaActualizacion: DateTime.now(),
          fotoPath: '/datos/app/fotos/tj-foto-sql.jpg',
        );
        await repo1.crearAnimal(nuevo);
        await repo1.cerrar();

        final repo2 = AgroRepositoryImpl(
          localDataSource: SqliteLocalDataSource(rutaPersonalizadaDb: dbPath),
        );
        await repo2.inicializar();
        final recuperado = (await repo2.obtenerAnimales(
          consulta: 'TJ-FOTO-SQL',
        )).first;
        expect(recuperado.fotoPath, '/datos/app/fotos/tj-foto-sql.jpg');
        await repo2.cerrar();
      },
    );
  });
}
