import 'package:equatable/equatable.dart';

import '../../domain/entities/animal.dart';
import '../../domain/entities/lote_procesamiento.dart';
import '../../domain/entities/protocolo_recall.dart';

/// Eventos / Intents del flujo unidireccional UDF (Vista -> Evento -> BLoC).
sealed class AgroEvent extends Equatable {
  const AgroEvent();

  @override
  List<Object?> get props => [];
}

final class CargarDatosInicialesEvent extends AgroEvent {
  const CargarDatosInicialesEvent();
}

final class AnimalesActualizadosStreamEvent extends AgroEvent {
  const AnimalesActualizadosStreamEvent(this.animales);

  final List<Animal> animales;

  @override
  List<Object?> get props => [animales];
}

final class BuscarAnimalesEvent extends AgroEvent {
  const BuscarAnimalesEvent(this.consulta);

  final String consulta;

  @override
  List<Object?> get props => [consulta];
}

final class FiltrarEstadoSyncEvent extends AgroEvent {
  const FiltrarEstadoSyncEvent(this.estadoSync);

  final String? estadoSync;

  @override
  List<Object?> get props => [estadoSync];
}

final class AgregarAnimalEvent extends AgroEvent {
  const AgregarAnimalEvent(this.animal);

  final Animal animal;

  @override
  List<Object?> get props => [animal];
}

final class EditarAnimalEvent extends AgroEvent {
  const EditarAnimalEvent(this.animal);

  final Animal animal;

  @override
  List<Object?> get props => [animal];
}

final class EliminarAnimalEvent extends AgroEvent {
  const EliminarAnimalEvent(this.idAnimal);

  final String idAnimal;

  @override
  List<Object?> get props => [idAnimal];
}

final class CambiarFalloRedSimuladoEvent extends AgroEvent {
  const CambiarFalloRedSimuladoEvent(this.fallo);

  final TipoFalloRedSimulado fallo;

  @override
  List<Object?> get props => [fallo];
}

final class SimularSincronizacionEvent extends AgroEvent {
  const SimularSincronizacionEvent({this.forzarRecuperacion = false});

  final bool forzarRecuperacion;

  @override
  List<Object?> get props => [forzarRecuperacion];
}

final class CambiarUrlApiSyncEvent extends AgroEvent {
  const CambiarUrlApiSyncEvent(this.url);

  final String url;

  @override
  List<Object?> get props => [url];
}

final class SincronizarConServidorEvent extends AgroEvent {
  const SincronizarConServidorEvent();
}

final class IniciarProcesamientoMasivoEvent extends AgroEvent {
  const IniciarProcesamientoMasivoEvent({
    this.cantidadTotal = 4000,
    this.registrosAInsertarEnBd = 50,
  });

  final int cantidadTotal;
  final int registrosAInsertarEnBd;

  @override
  List<Object?> get props => [cantidadTotal, registrosAInsertarEnBd];
}

final class ProgresoLoteActualizadoEvent extends AgroEvent {
  const ProgresoLoteActualizadoEvent(this.progreso);

  final ProgresoLoteMasivo progreso;

  @override
  List<Object?> get props => [progreso];
}

final class ActualizarRespuestaRecallEvent extends AgroEvent {
  const ActualizarRespuestaRecallEvent(this.texto);

  final String texto;

  @override
  List<Object?> get props => [texto];
}

final class RevelarProtocoloRecallEvent extends AgroEvent {
  const RevelarProtocoloRecallEvent();
}

final class EvaluarProtocoloRecallEvent extends AgroEvent {
  const EvaluarProtocoloRecallEvent(this.calificacion);

  final CalificacionRecall calificacion;

  @override
  List<Object?> get props => [calificacion];
}

final class ReiniciarActiveRecallEvent extends AgroEvent {
  const ReiniciarActiveRecallEvent();
}

final class LimpiarMensajeEvent extends AgroEvent {
  const LimpiarMensajeEvent();
}
