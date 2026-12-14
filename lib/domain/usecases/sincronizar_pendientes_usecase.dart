import 'dart:async';

import '../../core/errors/agro_failure.dart';
import '../../core/errors/network_exception.dart';
import '../entities/lote_procesamiento.dart';
import '../repositories/agro_repository.dart';

/// Caso de Uso con control explícito de red y timeouts (Actividad 6 - Paso 4.1).
/// Aplica Future.timeout() + manejo diferenciado de TimeoutException y SocketException.
class SincronizarPendientesUseCase {
  const SincronizarPendientesUseCase(this._repository);

  final AgroRepository _repository;

  Future<int> call({
    TipoFalloRedSimulado falloSimulado = TipoFalloRedSimulado.ninguno,
    Duration tiempoLimite = const Duration(seconds: 3),
    Duration latenciaNormal = const Duration(milliseconds: 250),
  }) async {
    try {
      await _simularPeticionRed(
        falloSimulado: falloSimulado,
        latenciaNormal: latenciaNormal,
      ).timeout(tiempoLimite);

      return await _repository.sincronizarPendientes();
    } on TimeoutException catch (e) {
      throw AgroFailure(
        'Red lenta en campo: tiempo de espera agotado (${tiempoLimite.inSeconds}s). Tus datos siguen seguros en BD local.',
        causa: e,
      );
    } catch (e) {
      if (esErrorSinSenal(e)) {
        throw AgroFailure(
          'Sin señal en campo (SocketException). Tus registros siguen seguros localmente.',
          causa: e,
        );
      }
      if (e is AgroFailure) rethrow;
      throw AgroFailure(
        'Error controlado durante la sincronización: $e',
        causa: e,
      );
    }
  }

  Future<void> _simularPeticionRed({
    required TipoFalloRedSimulado falloSimulado,
    required Duration latenciaNormal,
  }) async {
    switch (falloSimulado) {
      case TipoFalloRedSimulado.ninguno:
        if (latenciaNormal > Duration.zero) {
          await Future<void>.delayed(latenciaNormal);
        }
      case TipoFalloRedSimulado.timeout:
        // Supera deliberadamente el .timeout() configurado para demostrar recuperación segura
        await Future<void>.delayed(const Duration(seconds: 10));
      case TipoFalloRedSimulado.sinSenal:
        await Future<void>.delayed(const Duration(milliseconds: 200));
        lanzarErrorRedSinSenal(
          'Sin cobertura móvil en potrero (Chaco Tarijeño)',
        );
    }
  }
}
