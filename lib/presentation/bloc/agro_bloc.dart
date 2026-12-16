import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/errors/agro_failure.dart';
import '../../data/services/lote_masivo_stream_service.dart';
import '../../data/services/sync_engine.dart';
import '../../domain/entities/animal.dart';
import '../../domain/entities/lote_procesamiento.dart';
import '../../domain/entities/protocolo_recall.dart';
import '../../domain/usecases/actualizar_animal_usecase.dart';
import '../../domain/usecases/cargar_inventario_usecase.dart';
import '../../domain/usecases/crear_animal_usecase.dart';
import '../../domain/usecases/eliminar_animal_usecase.dart';
import '../../domain/usecases/observar_animales_usecase.dart';
import '../../domain/usecases/obtener_animales_usecase.dart';
import '../../domain/usecases/sincronizar_pendientes_usecase.dart';
import 'agro_event.dart';
import 'agro_state.dart';

/// BLoC central del patrón UDF dentro de Clean Architecture:
/// - Consume exclusivamente Casos de Uso del Dominio.
/// - Mantiene suscripción reactiva a [observarAnimales] y [loteMasivoService.progresoStream].
/// - Cierra todos los recursos en [close()] para evitar memory leaks (Actividad 6 - Paso 4.3).
class AgroBloc extends Bloc<AgroEvent, AgroState> {
  AgroBloc({
    required this.cargarInventario,
    required this.obtenerAnimales,
    required this.observarAnimales,
    required this.crearAnimal,
    required this.actualizarAnimal,
    required this.eliminarAnimal,
    required this.sincronizarPendientes,
    required this.loteMasivoService,
    required this.syncEngine,
    required List<ProtocoloRecall> protocolos,
    this.tiempoLimiteSync = const Duration(seconds: 3),
    this.latenciaSyncNormal = const Duration(milliseconds: 250),
  }) : _protocolos = protocolos,
       super(AgroState.inicial(protocolos)) {
    on<CargarDatosInicialesEvent>(_onCargarDatosIniciales);
    on<AnimalesActualizadosStreamEvent>(_onAnimalesActualizadosStream);
    on<BuscarAnimalesEvent>(_onBuscarAnimales);
    on<FiltrarEstadoSyncEvent>(_onFiltrarEstadoSync);
    on<AgregarAnimalEvent>(_onAgregarAnimal);
    on<EditarAnimalEvent>(_onEditarAnimal);
    on<EliminarAnimalEvent>(_onEliminarAnimal);
    on<CambiarFalloRedSimuladoEvent>(_onCambiarFalloRedSimulado);
    on<SimularSincronizacionEvent>(_onSimularSincronizacion);
    on<CambiarUrlApiSyncEvent>(_onCambiarUrlApiSync);
    on<SincronizarConServidorEvent>(_onSincronizarConServidor);
    on<IniciarProcesamientoMasivoEvent>(_onIniciarProcesamientoMasivo);
    on<ProgresoLoteActualizadoEvent>(_onProgresoLoteActualizado);
    on<ActualizarRespuestaRecallEvent>(_onActualizarRespuestaRecall);
    on<RevelarProtocoloRecallEvent>(_onRevelarProtocoloRecall);
    on<EvaluarProtocoloRecallEvent>(_onEvaluarProtocoloRecall);
    on<ReiniciarActiveRecallEvent>(_onReiniciarActiveRecall);
    on<LimpiarMensajeEvent>(_onLimpiarMensaje);

    _animalesSub = observarAnimales().listen((lista) {
      if (!isClosed) {
        add(AnimalesActualizadosStreamEvent(lista));
      }
    });

    _loteSub = loteMasivoService.progresoStream.listen((progreso) {
      if (!isClosed) {
        add(ProgresoLoteActualizadoEvent(progreso));
      }
    });
  }

  final CargarInventarioUseCase cargarInventario;
  final ObtenerAnimalesUseCase obtenerAnimales;
  final ObservarAnimalesUseCase observarAnimales;
  final CrearAnimalUseCase crearAnimal;
  final ActualizarAnimalUseCase actualizarAnimal;
  final EliminarAnimalUseCase eliminarAnimal;
  final SincronizarPendientesUseCase sincronizarPendientes;
  final LoteMasivoStreamService loteMasivoService;
  final SyncEngine syncEngine;
  final List<ProtocoloRecall> _protocolos;
  final Duration tiempoLimiteSync;
  final Duration latenciaSyncNormal;

  StreamSubscription<List<Animal>>? _animalesSub;
  StreamSubscription<ProgresoLoteMasivo>? _loteSub;

  Future<void> _onCargarDatosIniciales(
    CargarDatosInicialesEvent event,
    Emitter<AgroState> emit,
  ) async {
    emit(state.copyWith(cargando: true, errorCarga: null, mensajeError: null));
    try {
      final inventario = await cargarInventario();

      emit(
        state.copyWith(
          cargando: false,
          predios: inventario.predios,
          hatos: inventario.hatos,
          animales: inventario.animales,
          errorCarga: null,
          mensajeError: null,
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          cargando: false,
          errorCarga:
              'No se pudo cargar el inventario local. Intenta nuevamente.',
        ),
      );
    }
  }

  void _onAnimalesActualizadosStream(
    AnimalesActualizadosStreamEvent event,
    Emitter<AgroState> emit,
  ) {
    if (state.cargando) return;
    emit(state.copyWith(animales: List<Animal>.unmodifiable(event.animales)));
  }

  void _onBuscarAnimales(BuscarAnimalesEvent event, Emitter<AgroState> emit) {
    emit(state.copyWith(consultaBusqueda: event.consulta));
  }

  void _onFiltrarEstadoSync(
    FiltrarEstadoSyncEvent event,
    Emitter<AgroState> emit,
  ) {
    emit(state.copyWith(filtroEstadoSync: event.estadoSync));
  }

  Future<void> _onAgregarAnimal(
    AgregarAnimalEvent event,
    Emitter<AgroState> emit,
  ) => _ejecutarOperacion(
    emit,
    () async {
      final creado = await crearAnimal(event.animal);
      return 'Caravana "${creado.numeroCaravana}" registrada.';
    },
    'No se pudo registrar la ficha. Verifica que la caravana sea única.',
  );

  Future<void> _onEditarAnimal(
    EditarAnimalEvent event,
    Emitter<AgroState> emit,
  ) => _ejecutarOperacion(
    emit,
    () async {
      final actualizado = await actualizarAnimal(event.animal);
      return 'Ficha "${actualizado.numeroCaravana}" actualizada.';
    },
    'No se pudo actualizar la ficha. Verifica que la caravana sea única.',
  );

  Future<void> _onEliminarAnimal(
    EliminarAnimalEvent event,
    Emitter<AgroState> emit,
  ) => _ejecutarOperacion(
    emit,
    () async {
      await eliminarAnimal(event.idAnimal);
      return 'Ficha eliminada.';
    },
    'No se pudo eliminar la ficha. Intenta nuevamente.',
  );

  void _onCambiarFalloRedSimulado(
    CambiarFalloRedSimuladoEvent event,
    Emitter<AgroState> emit,
  ) {
    emit(
      state.copyWith(
        falloRedSimulado: event.fallo,
        errorSincronizacion: null,
      ),
    );
  }

  Future<void> _onSimularSincronizacion(
    SimularSincronizacionEvent event,
    Emitter<AgroState> emit,
  ) async {
    if (state.cargando || state.operacionEnCurso || state.errorCarga != null) {
      return;
    }

    final tipoFallo = event.forzarRecuperacion
        ? TipoFalloRedSimulado.ninguno
        : state.falloRedSimulado;

    emit(
      state.copyWith(
        operacionEnCurso: true,
        mensajeError: null,
        mensajeExito: null,
        errorSincronizacion: null,
        falloRedSimulado: event.forzarRecuperacion
            ? TipoFalloRedSimulado.ninguno
            : state.falloRedSimulado,
      ),
    );

    try {
      final cantidad = await sincronizarPendientes(
        falloSimulado: tipoFallo,
        tiempoLimite: tiempoLimiteSync,
        latenciaNormal: latenciaSyncNormal,
      );
      final animales = await obtenerAnimales();
      emit(
        state.copyWith(
          animales: List<Animal>.unmodifiable(animales),
          operacionEnCurso: false,
          errorSincronizacion: null,
          mensajeExito: cantidad == 0
              ? 'No hay fichas pendientes.'
              : 'Sincronización completada. Fichas actualizadas: $cantidad.',
        ),
      );
    } on AgroFailure catch (fallo) {
      emit(
        state.copyWith(
          operacionEnCurso: false,
          errorSincronizacion: fallo.mensaje,
          mensajeError: fallo.mensaje,
        ),
      );
    } catch (_) {
      const msg = 'No se pudo completar la sincronización de red.';
      emit(
        state.copyWith(
          operacionEnCurso: false,
          errorSincronizacion: msg,
          mensajeError: msg,
        ),
      );
    }
  }

  void _onCambiarUrlApiSync(
    CambiarUrlApiSyncEvent event,
    Emitter<AgroState> emit,
  ) {
    syncEngine.baseUrl = event.url.trim();
    emit(state.copyWith(urlApiSync: event.url.trim()));
  }

  Future<void> _onSincronizarConServidor(
    SincronizarConServidorEvent event,
    Emitter<AgroState> emit,
  ) async {
    if (state.cargando || state.operacionEnCurso || state.errorCarga != null) {
      return;
    }

    emit(
      state.copyWith(
        operacionEnCurso: true,
        mensajeError: null,
        mensajeExito: null,
        errorSincronizacion: null,
      ),
    );

    try {
      syncEngine.baseUrl = state.urlApiSync;
      final resultado = await syncEngine.synchronize();
      final animales = await obtenerAnimales();
      emit(
        state.copyWith(
          animales: List<Animal>.unmodifiable(animales),
          operacionEnCurso: false,
          errorSincronizacion: null,
          ultimoResultadoSync: resultado,
          mensajeExito: 'Sync Web API OK: ${resultado.resumenTexto}',
        ),
      );
    } on AgroFailure catch (fallo) {
      emit(
        state.copyWith(
          operacionEnCurso: false,
          errorSincronizacion: fallo.mensaje,
          mensajeError: fallo.mensaje,
        ),
      );
    } catch (e) {
      final msg = 'Error de sincronización con Web API: $e';
      emit(
        state.copyWith(
          operacionEnCurso: false,
          errorSincronizacion: msg,
          mensajeError: msg,
        ),
      );
    }
  }

  void _onIniciarProcesamientoMasivo(
    IniciarProcesamientoMasivoEvent event,
    Emitter<AgroState> emit,
  ) {
    if (state.progresoLote.enEjecucion) return;
    // Se lanza sin bloquear el Event Loop ni el handler del BLoC; el progreso fluye por Stream
    unawaited(
      loteMasivoService.ejecutarSimulacionMasiva(
        cantidadTotal: event.cantidadTotal,
        registrosAInsertarEnBd: event.registrosAInsertarEnBd,
      ),
    );
  }

  void _onProgresoLoteActualizado(
    ProgresoLoteActualizadoEvent event,
    Emitter<AgroState> emit,
  ) {
    emit(state.copyWith(progresoLote: event.progreso));
  }

  Future<void> _ejecutarOperacion(
    Emitter<AgroState> emit,
    Future<String> Function() operar,
    String mensajeError,
  ) async {
    if (state.cargando || state.operacionEnCurso || state.errorCarga != null) {
      return;
    }
    emit(
      state.copyWith(
        operacionEnCurso: true,
        mensajeError: null,
        mensajeExito: null,
      ),
    );
    try {
      final mensaje = await operar();
      try {
        final animales = await obtenerAnimales();
        emit(
          state.copyWith(
            animales: List<Animal>.unmodifiable(animales),
            operacionEnCurso: false,
            mensajeExito: mensaje,
          ),
        );
      } catch (_) {
        emit(
          state.copyWith(
            operacionEnCurso: false,
            errorCarga:
                '$mensaje Vuelve a cargar para ver el inventario actualizado.',
          ),
        );
      }
    } catch (_) {
      emit(state.copyWith(operacionEnCurso: false, mensajeError: mensajeError));
    }
  }

  void _onActualizarRespuestaRecall(
    ActualizarRespuestaRecallEvent event,
    Emitter<AgroState> emit,
  ) {
    emit(
      state.copyWith(
        activeRecall: state.activeRecall.conRespuestaUsuario(event.texto),
      ),
    );
  }

  void _onRevelarProtocoloRecall(
    RevelarProtocoloRecallEvent event,
    Emitter<AgroState> emit,
  ) {
    emit(state.copyWith(activeRecall: state.activeRecall.revelar()));
  }

  void _onEvaluarProtocoloRecall(
    EvaluarProtocoloRecallEvent event,
    Emitter<AgroState> emit,
  ) {
    emit(
      state.copyWith(
        activeRecall: state.activeRecall.evaluar(event.calificacion),
      ),
    );
  }

  void _onReiniciarActiveRecall(
    ReiniciarActiveRecallEvent event,
    Emitter<AgroState> emit,
  ) {
    emit(state.copyWith(activeRecall: ActiveRecallState.inicial(_protocolos)));
  }

  void _onLimpiarMensaje(LimpiarMensajeEvent event, Emitter<AgroState> emit) {
    emit(state.copyWith(mensajeError: null, mensajeExito: null));
  }

  @override
  Future<void> close() async {
    await _animalesSub?.cancel();
    await _loteSub?.cancel();
    await loteMasivoService.dispose();
    syncEngine.dispose();
    return super.close();
  }
}
