import 'dart:async';
import 'dart:convert';

import 'package:equatable/equatable.dart';
import 'package:http/http.dart' as http;

import '../../core/errors/agro_failure.dart';
import '../../core/errors/network_exception.dart';
import '../../domain/repositories/agro_repository.dart';
import '../models/animal_model.dart';

/// Resultado inmutable de un ciclo completo de sincronización bidireccional PUSH + PULL.
class ResultadoSyncHibrida extends Equatable {
  const ResultadoSyncHibrida({
    required this.insertadosPush,
    required this.actualizadosPush,
    required this.conflictosServidorGana,
    required this.descargadosPull,
    required this.aplicadosPull,
    required this.lastSyncMs,
  });

  final int insertadosPush;
  final int actualizadosPush;
  final int conflictosServidorGana;
  final int descargadosPull;
  final int aplicadosPull;
  final int lastSyncMs;

  String get resumenTexto =>
      'PUSH (+$insertadosPush ins, ~$actualizadosPush act, $conflictosServidorGana LWW) • PULL ($aplicadosPull/$descargadosPull aplicados)';

  @override
  List<Object?> get props => [
        insertadosPush,
        actualizadosPush,
        conflictosServidorGana,
        descargadosPull,
        aplicadosPull,
        lastSyncMs,
      ];
}

/// Motor de sincronización bidireccional Offline-First (Nodo 3 Flutter ↔ Nodo 2 ASP.NET Core ↔ Nodo 1 SQL Server).
/// Regla crítica: TODAS las peticiones HTTP se ejecutan FUERA de las transacciones SQLite.
class SyncEngine {
  SyncEngine({
    required this.repository,
    this.baseUrl = 'http://localhost:5050/api/sync',
    http.Client? httpClient,
    this.timeout = const Duration(seconds: 5),
  }) : _client = httpClient ?? http.Client();

  final AgroRepository repository;
  final http.Client _client;
  final Duration timeout;
  String baseUrl;

  Future<ResultadoSyncHibrida> synchronize() async {
    final urlLimpia = baseUrl.trim().replaceAll(RegExp(r'/+$'), '');
    var insPush = 0;
    var actPush = 0;
    var lwwPush = 0;

    try {
      // 1. PUSH: Enviar todos los registros pendientes locales (incluye Soft Delete)
      final pending = await repository.obtenerPendientesSync();
      if (pending.isNotEmpty) {
        final payload = pending
            .map((a) => AnimalModel.fromEntity(a).toSyncDtoJson())
            .toList();

        final pushResp = await _client
            .post(
              Uri.parse('$urlLimpia/push'),
              headers: const {'Content-Type': 'application/json'},
              body: jsonEncode(payload),
            )
            .timeout(timeout);

        if (pushResp.statusCode < 200 || pushResp.statusCode >= 300) {
          throw AgroFailure(
            'La Web API rechazó el PUSH (HTTP ${pushResp.statusCode}). Tus datos siguen seguros localmente.',
          );
        }

        final data = jsonDecode(pushResp.body) as Map<String, dynamic>;
        insPush = (data['insertados'] as num?)?.toInt() ?? 0;
        actPush = (data['actualizados'] as num?)?.toInt() ?? 0;
        lwwPush = (data['conflictosServidorGana'] as num?)?.toInt() ?? 0;

        // Solo tras confirmación HTTP 200 OK se actualiza SQLite en transacción atómica
        await repository.confirmarPushExitoso(pending);
      }

      // 2. PULL: Descargar cambios de Windows posteriores a lastSyncMs
      final lastSyncMs = await repository.obtenerLastSyncMs();
      final pullResp = await _client
          .get(Uri.parse('$urlLimpia/pull?since=$lastSyncMs'))
          .timeout(timeout);

      if (pullResp.statusCode < 200 || pullResp.statusCode >= 300) {
        throw AgroFailure(
          'La Web API rechazó el PULL (HTTP ${pullResp.statusCode}).',
        );
      }

      final listaCruda = jsonDecode(pullResp.body) as List<dynamic>;
      final remotos = listaCruda
          .map((item) => AnimalModel.fromSyncDtoJson(item as Map<String, dynamic>))
          .toList();

      final aplicadosPull = await repository.aplicarCambiosPull(remotos);

      var nuevoLastSyncMs = lastSyncMs;
      for (final r in remotos) {
        if (r.updatedAtMs > nuevoLastSyncMs) {
          nuevoLastSyncMs = r.updatedAtMs;
        }
      }
      if (nuevoLastSyncMs > lastSyncMs) {
        await repository.guardarLastSyncMs(nuevoLastSyncMs);
      }

      return ResultadoSyncHibrida(
        insertadosPush: insPush,
        actualizadosPush: actPush,
        conflictosServidorGana: lwwPush,
        descargadosPull: remotos.length,
        aplicadosPull: aplicadosPull,
        lastSyncMs: nuevoLastSyncMs,
      );
    } on TimeoutException catch (e) {
      throw AgroFailure(
        'Tiempo de espera agotado al conectar con $urlLimpia (${timeout.inSeconds}s). Tus datos permanecen seguros offline.',
        causa: e,
      );
    } on http.ClientException catch (e) {
      throw AgroFailure(
        'Web API inaccesible en $urlLimpia (modo offline). Tus registros permanecen seguros en BD local.',
        causa: e,
      );
    } catch (e) {
      if (e is AgroFailure) rethrow;
      if (esErrorSinSenal(e)) {
        throw AgroFailure(
          'Sin conexión con la Web API en Windows ($urlLimpia). Tus registros siguen seguros localmente.',
          causa: e,
        );
      }
      throw AgroFailure('Error al sincronizar con la Web API: $e', causa: e);
    }
  }

  void dispose() {
    _client.close();
  }
}
