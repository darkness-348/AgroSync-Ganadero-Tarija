import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/agro_repository.dart';
import '../data/banco_protocolos_ganaderos.dart';
import '../models/protocolo_recall.dart';
import 'agro_event.dart';
import 'agro_state.dart';

/// BLoC central del patrón UDF:
/// Recibe AgroEvent desde la UI -> ejecuta CRUD en AgroRepository -> emite un nuevo AgroState inmutable.
class AgroBloc extends Bloc<AgroEvent, AgroState> {
  AgroBloc({
    required this.repository,
    List<ProtocoloRecall> protocolos = bancoProtocolosGanaderos,
  }) : _protocolos = protocolos,
       super(AgroState.inicial(protocolos)) {
    on<CargarDatosInicialesEvent>(_onCargarDatosIniciales);
    on<BuscarAnimalesEvent>(_onBuscarAnimales);
    on<FiltrarEstadoSyncEvent>(_onFiltrarEstadoSync);
    on<AgregarAnimalEvent>(_onAgregarAnimal);
    on<EditarAnimalEvent>(_onEditarAnimal);
    on<EliminarAnimalEvent>(_onEliminarAnimal);
    on<SimularSincronizacionEvent>(_onSimularSincronizacion);
    on<ActualizarRespuestaRecallEvent>(_onActualizarRespuestaRecall);
    on<RevelarProtocoloRecallEvent>(_onRevelarProtocoloRecall);
    on<EvaluarProtocoloRecallEvent>(_onEvaluarProtocoloRecall);
    on<ReiniciarActiveRecallEvent>(_onReiniciarActiveRecall);
    on<LimpiarMensajeEvent>(_onLimpiarMensaje);
  }

  final AgroRepository repository;
  final List<ProtocoloRecall> _protocolos;

  Future<void> _onCargarDatosIniciales(
    CargarDatosInicialesEvent event,
    Emitter<AgroState> emit,
  ) async {
    emit(state.copyWith(cargando: true, errorCarga: null));
    try {
      await repository.inicializar();
      final predios = await repository.obtenerPredios();
      final hatos = await repository.obtenerHatos();
      final animales = await repository.obtenerAnimales();

      emit(
        state.copyWith(
          cargando: false,
          predios: List.unmodifiable(predios),
          hatos: List.unmodifiable(hatos),
          animales: List.unmodifiable(animales),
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
  ) => _ejecutarOperacion(emit, () async {
    await repository.crearAnimal(event.animal);
    return 'Caravana "${event.animal.numeroCaravana}" registrada.';
  }, 'No se pudo registrar la ficha. Verifica que la caravana sea única.');

  Future<void> _onEditarAnimal(
    EditarAnimalEvent event,
    Emitter<AgroState> emit,
  ) => _ejecutarOperacion(emit, () async {
    await repository.actualizarAnimal(event.animal);
    return 'Ficha "${event.animal.numeroCaravana}" actualizada.';
  }, 'No se pudo actualizar la ficha. Verifica que la caravana sea única.');

  Future<void> _onEliminarAnimal(
    EliminarAnimalEvent event,
    Emitter<AgroState> emit,
  ) => _ejecutarOperacion(emit, () async {
    await repository.eliminarAnimal(event.idAnimal);
    return 'Ficha eliminada.';
  }, 'No se pudo eliminar la ficha. Intenta nuevamente.');

  Future<void> _onSimularSincronizacion(
    SimularSincronizacionEvent event,
    Emitter<AgroState> emit,
  ) => _ejecutarOperacion(emit, () async {
    final cantidad = await repository.sincronizarPendientes();
    return cantidad == 0
        ? 'No hay fichas pendientes.'
        : 'Simulación completada. Fichas actualizadas: $cantidad.';
  }, 'No se pudo completar la simulación de sincronización.');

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
        final animales = await repository.obtenerAnimales();
        emit(
          state.copyWith(
            animales: List.unmodifiable(animales),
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
}
