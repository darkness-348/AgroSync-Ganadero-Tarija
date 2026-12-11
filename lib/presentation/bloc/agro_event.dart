import 'package:equatable/equatable.dart';

import '../../domain/entities/animal.dart';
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

final class SimularSincronizacionEvent extends AgroEvent {
  const SimularSincronizacionEvent();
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
