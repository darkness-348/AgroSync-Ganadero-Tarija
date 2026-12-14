import 'dart:async';

import '../../domain/entities/lote_procesamiento.dart';
import '../../domain/repositories/agro_repository.dart';
import 'procesador_lote_isolate.dart';

/// Servicio reactivo basado en StreamController.broadcast() (Actividad 6 - Pasos 2 y 3).
/// Orquesta Fase 1 (CPU en Isolate) + Fase 2 (inserción E/S progresiva por bloques)
/// emitiendo copias inmutables de [ProgresoLoteMasivo] en tiempo real.
class LoteMasivoStreamService {
  LoteMasivoStreamService({
    required this.repository,
    this.procesadorIsolate = const ProcesadorLoteIsolateService(),
  });

  final AgroRepository repository;
  final ProcesadorLoteIsolateService procesadorIsolate;

  final _controller = StreamController<ProgresoLoteMasivo>.broadcast();
  ProgresoLoteMasivo _ultimoEstado = const ProgresoLoteMasivo.inactivo();
  int _secuenciaLote = 0;

  Stream<ProgresoLoteMasivo> get progresoStream => _controller.stream;
  ProgresoLoteMasivo get estadoActual => _ultimoEstado;

  void _emitir(ProgresoLoteMasivo nuevo) {
    _ultimoEstado = nuevo;
    if (!_controller.isClosed) {
      _controller.add(nuevo);
    }
  }

  /// Ejecuta el procesamiento masivo (por defecto 4.000 registros validados en Isolate
  /// + inserción progresiva en bloques en BD local durante ~4 s sin congelar el Main Isolate).
  Future<ProgresoLoteMasivo> ejecutarSimulacionMasiva({
    int cantidadTotal = 4000,
    int registrosAInsertarEnBd = 50,
    int tamanoBloque = 5,
    Duration pausaEntreBloques = const Duration(milliseconds: 350),
  }) async {
    if (_ultimoEstado.enEjecucion) return _ultimoEstado;

    _secuenciaLote++;
    final prefijo = 'L$_secuenciaLote';

    _emitir(
      ProgresoLoteMasivo(
        fase: FaseLoteMasivo.procesandoIsolate,
        progreso: 0.08,
        mensajeEstado:
            'Fase 1 (Isolate): generando y validando $cantidadTotal registros fuera del Main Isolate...',
        totalAnalizados: cantidadTotal,
        validosEnIsolate: 0,
        corruptosDescartados: 0,
        insertadosEnBd: 0,
        objetivoInsercionBd: registrosAInsertarEnBd,
        pesoPromedioKg: 0,
        tiempoCpuMs: 0,
        muestraCorruptos: const [],
      ),
    );

    try {
      final hatos = await repository.obtenerHatos();
      final idsHatos = hatos.map((h) => h.idHato).toList();

      // Fase 1: CPU intensiva en Isolate paralelo real (Isolate.run / compute)
      final resultado = await procesadorIsolate.procesar(
        SolicitudLoteMasivo(
          cantidadTotal: cantidadTotal,
          prefijoLote: prefijo,
          hatosDisponibles: idsHatos,
          inyectarCorruptos: true,
        ),
      );

      if (_controller.isClosed) return _ultimoEstado;

      final muestraCorruptos = resultado.registrosCorruptos
          .take(8)
          .toList(growable: false);
      final objetivo = resultado.registrosValidos.length < registrosAInsertarEnBd
          ? resultado.registrosValidos.length
          : registrosAInsertarEnBd;
      final aInsertar = resultado.registrosValidos.take(objetivo).toList();

      _emitir(
        ProgresoLoteMasivo(
          fase: FaseLoteMasivo.insertandoProgresivo,
          progreso: 0.25,
          mensajeEstado:
              'Isolate listo (${resultado.tiempoCpuMs} ms): ${resultado.registrosValidos.length} válidos y ${resultado.registrosCorruptos.length} corruptos aislados. Insertando bloques en BD...',
          totalAnalizados: resultado.totalGenerados,
          validosEnIsolate: resultado.registrosValidos.length,
          corruptosDescartados: resultado.registrosCorruptos.length,
          insertadosEnBd: 0,
          objetivoInsercionBd: objetivo,
          pesoPromedioKg: resultado.pesoPromedioKg,
          tiempoCpuMs: resultado.tiempoCpuMs,
          muestraCorruptos: muestraCorruptos,
        ),
      );

      // Fase 2: E/S progresiva por bloques (batch SQLite) con async/await
      var insertadosAcumulados = 0;
      for (var inicio = 0; inicio < aInsertar.length; inicio += tamanoBloque) {
        if (_controller.isClosed) return _ultimoEstado;

        final fin = (inicio + tamanoBloque > aInsertar.length)
            ? aInsertar.length
            : inicio + tamanoBloque;
        final bloque = aInsertar.sublist(inicio, fin);

        if (pausaEntreBloques > Duration.zero) {
          await Future<void>.delayed(pausaEntreBloques);
        }
        if (_controller.isClosed) return _ultimoEstado;

        final agregados = await repository.crearAnimalesEnLote(bloque);
        insertadosAcumulados += agregados;

        final avanceBloques = objetivo == 0 ? 1.0 : fin / objetivo;
        _emitir(
          ProgresoLoteMasivo(
            fase: FaseLoteMasivo.insertandoProgresivo,
            progreso: 0.25 + (avanceBloques * 0.72),
            mensajeEstado:
                'Fase 2 (E/S batch + Stream): guardados $insertadosAcumulados/$objetivo en BD local...',
            totalAnalizados: resultado.totalGenerados,
            validosEnIsolate: resultado.registrosValidos.length,
            corruptosDescartados: resultado.registrosCorruptos.length,
            insertadosEnBd: insertadosAcumulados,
            objetivoInsercionBd: objetivo,
            pesoPromedioKg: resultado.pesoPromedioKg,
            tiempoCpuMs: resultado.tiempoCpuMs,
            muestraCorruptos: muestraCorruptos,
          ),
        );
      }

      final finalEstado = ProgresoLoteMasivo(
        fase: FaseLoteMasivo.completado,
        progreso: 1.0,
        mensajeEstado:
            'Procesamiento completado: ${resultado.registrosValidos.length} válidos analizados en Isolate, ${resultado.registrosCorruptos.length} corruptos aislados y $insertadosAcumulados guardados por Stream en BD local.',
        totalAnalizados: resultado.totalGenerados,
        validosEnIsolate: resultado.registrosValidos.length,
        corruptosDescartados: resultado.registrosCorruptos.length,
        insertadosEnBd: insertadosAcumulados,
        objetivoInsercionBd: objetivo,
        pesoPromedioKg: resultado.pesoPromedioKg,
        tiempoCpuMs: resultado.tiempoCpuMs,
        muestraCorruptos: muestraCorruptos,
      );
      _emitir(finalEstado);
      return finalEstado;
    } catch (e) {
      final estadoError = ProgresoLoteMasivo(
        fase: FaseLoteMasivo.error,
        progreso: 0,
        mensajeEstado: 'Error controlado durante el procesamiento masivo.',
        totalAnalizados: cantidadTotal,
        validosEnIsolate: 0,
        corruptosDescartados: 0,
        insertadosEnBd: 0,
        objetivoInsercionBd: registrosAInsertarEnBd,
        pesoPromedioKg: 0,
        tiempoCpuMs: 0,
        muestraCorruptos: const [],
        errorDetalle: e.toString(),
      );
      _emitir(estadoError);
      return estadoError;
    }
  }

  Future<void> dispose() async {
    if (!_controller.isClosed) {
      await _controller.close();
    }
  }
}
