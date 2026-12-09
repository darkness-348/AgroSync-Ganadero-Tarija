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
  })  : _protocolos = protocolos,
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
    emit(state.copyWith(cargando: true, mensajeError: null));
    try {
      await repository.inicializar();
      final predios = await repository.obtenerPredios();
      final hatos = await repository.obtenerHatos();
      final animales = await repository.obtenerAnimales(
        consulta: state.consultaBusqueda,
        estadoSync: state.filtroEstadoSync,
      );

      emit(
        state.copyWith(
          cargando: false,
          predios: List.unmodifiable(predios),
          hatos: List.unmodifiable(hatos),
          animales: List.unmodifiable(animales),
          mensajeError: null,
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          cargando: false,
          mensajeError: 'Error al cargar la base de datos local: $error',
        ),
      );
    }
  }

  Future<void> _onBuscarAnimales(
    BuscarAnimalesEvent event,
    Emitter<AgroState> emit,
  ) async {
    try {
      final animales = await repository.obtenerAnimales(
        consulta: event.consulta,
        estadoSync: state.filtroEstadoSync,
      );
      emit(
        state.copyWith(
          consultaBusqueda: event.consulta,
          animales: List.unmodifiable(animales),
          mensajeError: null,
        ),
      );
    } catch (error) {
      emit(state.copyWith(mensajeError: 'Error al buscar animales: $error'));
    }
  }

  Future<void> _onFiltrarEstadoSync(
    FiltrarEstadoSyncEvent event,
    Emitter<AgroState> emit,
  ) async {
    try {
      final animales = await repository.obtenerAnimales(
        consulta: state.consultaBusqueda,
        estadoSync: event.estadoSync,
      );
      emit(
        state.copyWith(
          filtroEstadoSync: event.estadoSync,
          animales: List.unmodifiable(animales),
          mensajeError: null,
        ),
      );
    } catch (error) {
      emit(state.copyWith(mensajeError: 'Error al filtrar registros: $error'));
    }
  }

  Future<void> _onAgregarAnimal(
    AgregarAnimalEvent event,
    Emitter<AgroState> emit,
  ) async {
    try {
      await repository.crearAnimal(event.animal);
      final animales = await repository.obtenerAnimales(
        consulta: state.consultaBusqueda,
        estadoSync: state.filtroEstadoSync,
      );
      emit(
        state.copyWith(
          animales: List.unmodifiable(animales),
          mensajeError: null,
          mensajeExito:
              'Caravana "${event.animal.numeroCaravana}" registrada en BD local (PENDIENTE).',
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          mensajeError:
              'No se pudo registrar el animal (verifica que la caravana no esté repetida): $error',
          mensajeExito: null,
        ),
      );
    }
  }

  Future<void> _onEditarAnimal(
    EditarAnimalEvent event,
    Emitter<AgroState> emit,
  ) async {
    try {
      await repository.actualizarAnimal(event.animal);
      final animales = await repository.obtenerAnimales(
        consulta: state.consultaBusqueda,
        estadoSync: state.filtroEstadoSync,
      );
      emit(
        state.copyWith(
          animales: List.unmodifiable(animales),
          mensajeError: null,
          mensajeExito:
              'Ficha "${event.animal.numeroCaravana}" actualizada en BD local.',
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          mensajeError: 'No se pudo actualizar el registro: $error',
          mensajeExito: null,
        ),
      );
    }
  }

  Future<void> _onEliminarAnimal(
    EliminarAnimalEvent event,
    Emitter<AgroState> emit,
  ) async {
    try {
      await repository.eliminarAnimal(event.idAnimal);
      final animales = await repository.obtenerAnimales(
        consulta: state.consultaBusqueda,
        estadoSync: state.filtroEstadoSync,
      );
      emit(
        state.copyWith(
          animales: List.unmodifiable(animales),
          mensajeError: null,
          mensajeExito: 'Registro eliminado correctamente de la BD local.',
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          mensajeError: 'No se pudo eliminar el registro: $error',
          mensajeExito: null,
        ),
      );
    }
  }

  Future<void> _onSimularSincronizacion(
    SimularSincronizacionEvent event,
    Emitter<AgroState> emit,
  ) async {
    try {
      final actualizados = await repository.sincronizarPendientes();
      final animales = await repository.obtenerAnimales(
        consulta: state.consultaBusqueda,
        estadoSync: state.filtroEstadoSync,
      );
      emit(
        state.copyWith(
          animales: List.unmodifiable(animales),
          mensajeError: null,
          mensajeExito: actualizados > 0
              ? '$actualizados registro(s) sincronizado(s) correctamente.'
              : 'No hay registros pendientes por sincronizar.',
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          mensajeError: 'Error durante la sincronización: $error',
          mensajeExito: null,
        ),
      );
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
    emit(
      state.copyWith(
        activeRecall: state.activeRecall.revelar(),
      ),
    );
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
    emit(
      state.copyWith(
        activeRecall: ActiveRecallState.inicial(_protocolos),
      ),
    );
  }

  void _onLimpiarMensaje(
    LimpiarMensajeEvent event,
    Emitter<AgroState> emit,
  ) {
    emit(
      state.copyWith(
        mensajeError: null,
        mensajeExito: null,
      ),
    );
  }
}
