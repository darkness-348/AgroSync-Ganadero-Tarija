import 'dart:convert';
import 'dart:io';

import 'package:agrosync_ganadero_tarija/core/errors/agro_failure.dart';
import 'package:agrosync_ganadero_tarija/data/datasources/sqlite_local_datasource.dart';
import 'package:agrosync_ganadero_tarija/data/repositories/agro_repository_impl.dart';
import 'package:agrosync_ganadero_tarija/data/services/sync_engine.dart';
import 'package:agrosync_ganadero_tarija/domain/entities/animal.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:path/path.dart' as p;

void main() {
  late Directory tempDir;
  late String dbPath;

  setUp(() {
    tempDir = Directory.systemTemp.createTempSync('agrosync_chaos_test_');
    dbPath = p.join(tempDir.path, 'chaos_test.db');
  });

  tearDown(() {
    if (tempDir.existsSync()) {
      tempDir.deleteSync(recursive: true);
    }
  });

  test(
    'Laboratorio del Caos (4 escenarios): Offline + PUSH/PULL + Idempotencia + LWW/SoftDelete sobre SQLite real',
    () async {
      // Estado simulado de la BD Central en Windows (SQL Server)
      final servidorWindows = <String, Map<String, dynamic>>{};
      var servidorEncendido = false;

      http.Client crearClienteMock() => MockClient((request) async {
        if (!servidorEncendido) {
          throw http.ClientException('Connection refused (API apagada)');
        }

        if (request.method == 'POST' && request.url.path.endsWith('/push')) {
          final lote = jsonDecode(request.body) as List<dynamic>;
          var ins = 0;
          var act = 0;
          var lww = 0;

          for (final raw in lote) {
            final dto = Map<String, dynamic>.from(raw as Map);
            final id = dto['id'] as String;
            final existente = servidorWindows[id];
            if (existente == null) {
              if (dto['isDeleted'] == true) continue;
              servidorWindows[id] = dto;
              ins++;
            } else {
              if ((dto['updatedAtMs'] as num).toInt() >
                  (existente['updatedAtMs'] as num).toInt()) {
                servidorWindows[id] = dto;
                act++;
              } else {
                lww++;
              }
            }
          }

          return http.Response(
            jsonEncode({
              'insertados': ins,
              'actualizados': act,
              'conflictosServidorGana': lww,
              'serverTimeMs': DateTime.now().toUtc().millisecondsSinceEpoch,
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        }

        if (request.method == 'GET' && request.url.path.endsWith('/pull')) {
          final since =
              int.tryParse(request.url.queryParameters['since'] ?? '0') ?? 0;
          final cambios = servidorWindows.values
              .where((r) => (r['updatedAtMs'] as num).toInt() > since)
              .toList();
          return http.Response(
            jsonEncode(cambios),
            200,
            headers: {'content-type': 'application/json'},
          );
        }

        return http.Response('Not Found', 404);
      });

      // === ESCENARIO 1: SUPERVIVENCIA OFFLINE ===
      final repo1 = AgroRepositoryImpl(
        localDataSource: SqliteLocalDataSource(rutaPersonalizadaDb: dbPath),
      );
      await repo1.inicializar();

      const uuidA = 'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaa1';
      const uuidB = 'bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbb2';
      await repo1.crearAnimal(
        Animal(
          idAnimal: uuidA,
          idHatoFK: 'hato-norte-01',
          numeroCaravana: 'TJ-C01',
          raza: 'Nelore',
          sexo: 'Macho',
          fechaNacimiento: DateTime(2024, 4, 1),
          pesoActualKg: 400.0,
          fechaActualizacion: DateTime.now(),
        ),
      );
      await repo1.crearAnimal(
        Animal(
          idAnimal: uuidB,
          idHatoFK: 'hato-sur-02',
          numeroCaravana: 'TJ-C02',
          raza: 'Brahman',
          sexo: 'Hembra',
          fechaNacimiento: DateTime(2024, 6, 15),
          pesoActualKg: 350.0,
          fechaActualizacion: DateTime.now(),
        ),
      );
      // Editar 1 offline
      final aParaEditar = (await repo1.obtenerAnimales(consulta: 'TJ-C01')).first;
      await repo1.actualizarAnimal(aParaEditar.copyWith(pesoActualKg: 415.0));

      // Intentar sincronizar con Web API apagada -> falla sin crashear
      final engineOffline = SyncEngine(
        repository: repo1,
        httpClient: crearClienteMock(),
      );
      await expectLater(engineOffline.synchronize(), throwsA(isA<AgroFailure>()));
      await repo1.cerrar();

      // Reabrir SQLite desde disco -> sobreviven los 2 creados + edición como PENDIENTE
      final repo2 = AgroRepositoryImpl(
        localDataSource: SqliteLocalDataSource(rutaPersonalizadaDb: dbPath),
      );
      await repo2.inicializar();
      final recuperadoA = (await repo2.obtenerAnimales(consulta: 'TJ-C01')).first;
      expect(recuperadoA.pesoActualKg, 415.0);
      expect(recuperadoA.syncStatus, SyncStatus.pendingInsert);

      // === ESCENARIO 2: CONVERGENCIA PUSH / PULL ===
      servidorEncendido = true;
      final engineOnline = SyncEngine(
        repository: repo2,
        httpClient: crearClienteMock(),
      );
      final resSync1 = await engineOnline.synchronize();
      expect(resSync1.insertadosPush, greaterThanOrEqualTo(2));
      expect(servidorWindows.containsKey(uuidA), isTrue);
      expect(servidorWindows.containsKey(uuidB), isTrue);

      final postSyncA = (await repo2.obtenerAnimales(consulta: 'TJ-C01')).first;
      expect(postSyncA.syncStatus, SyncStatus.synced);
      expect(postSyncA.remoteId, uuidA);

      // === ESCENARIO 3: IDEMPOTENCIA (reenvío del mismo UUID) ===
      final clientIdemp = crearClienteMock();
      final pushRepetido = await clientIdemp.post(
        Uri.parse('http://localhost:5050/api/sync/push'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode([servidorWindows[uuidA]]),
      );
      final respIdemp = jsonDecode(pushRepetido.body) as Map<String, dynamic>;
      expect(respIdemp['insertados'], 0);
      expect(respIdemp['conflictosServidorGana'], 1);

      // === ESCENARIO 4: CONFLICTO LWW + SOFT DELETE DESDE WINDOWS ===
      // Modificar uuidA offline con peso 420 y modificar en Windows con UpdatedAtMs MAYOR (peso 500)
      await repo2.actualizarAnimal(postSyncA.copyWith(pesoActualKg: 420.0));
      final ahoraMayor =
          DateTime.now().toUtc().millisecondsSinceEpoch + 60000;
      servidorWindows[uuidA] = {
        ...servidorWindows[uuidA]!,
        'pesoActualKg': 500.0,
        'updatedAtMs': ahoraMayor,
        'isDeleted': false,
      };
      // Marcar uuidB como Soft Delete en Windows
      servidorWindows[uuidB] = {
        ...servidorWindows[uuidB]!,
        'updatedAtMs': ahoraMayor,
        'isDeleted': true,
      };

      final resSync2 = await engineOnline.synchronize();
      expect(resSync2.conflictosServidorGana, 1);

      // Verificar LWW: gana Windows (500.0 kg) y Soft Delete eliminó uuidB localmente
      final ganadorA = (await repo2.obtenerAnimales(consulta: 'TJ-C01')).first;
      expect(ganadorA.pesoActualKg, 500.0);
      expect(ganadorA.syncStatus, SyncStatus.synced);
      final borradoB = await repo2.obtenerAnimales(consulta: 'TJ-C02');
      expect(borradoB, isEmpty);

      await repo2.cerrar();
    },
  );
}
