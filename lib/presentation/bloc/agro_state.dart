import 'dart:math';

import 'package:equatable/equatable.dart';

import '../../data/services/sync_engine.dart';
import '../../domain/entities/animal.dart';
import '../../domain/entities/hato.dart';
import '../../domain/entities/lote_procesamiento.dart';
import '../../domain/entities/predio.dart';
import '../../domain/entities/protocolo_recall.dart';

/// Subestado inmutable del módulo Active Recall de protocolos agroindustriales.
class ActiveRecallState extends Equatable {
  const ActiveRecallState({
    required this.cola,
    required this.respuestaUsuario,
    required this.respuestaRevelada,
    required this.totalInicial,
    required this.idsDominadas,
    required this.idsReforzadas,
    required this.intentos,
  });

  factory ActiveRecallState.inicial([
    List<ProtocoloRecall> protocolos = const [],
  ]) {
    return ActiveRecallState(
      cola: List<ProtocoloRecall>.unmodifiable(protocolos),
      respuestaUsuario: '',
      respuestaRevelada: false,
      totalInicial: protocolos.length,
      idsDominadas: const <String>{},
      idsReforzadas: const <String>{},
      intentos: 0,
    );
  }

  final List<ProtocoloRecall> cola;
  final String respuestaUsuario;
  final bool respuestaRevelada;
  final int totalInicial;
  final Set<String> idsDominadas;
  final Set<String> idsReforzadas;
  final int intentos;

  bool get completado => cola.isEmpty;

  ProtocoloRecall? get tarjetaActual => cola.isEmpty ? null : cola.first;

  bool get puedeRevelar =>
      !completado && !respuestaRevelada && respuestaUsuario.trim().isNotEmpty;

  double get progreso =>
      totalInicial == 0 ? 0.0 : idsDominadas.length / totalInicial;

  double get precisionPorcentaje =>
      intentos == 0 ? 0.0 : (idsDominadas.length / intentos) * 100.0;

  ActiveRecallState conRespuestaUsuario(String texto) {
    return ActiveRecallState(
      cola: cola,
      respuestaUsuario: texto,
      respuestaRevelada: respuestaRevelada,
      totalInicial: totalInicial,
      idsDominadas: idsDominadas,
      idsReforzadas: idsReforzadas,
      intentos: intentos,
    );
  }

  ActiveRecallState revelar() {
    if (!puedeRevelar) return this;
    return ActiveRecallState(
      cola: cola,
      respuestaUsuario: respuestaUsuario,
      respuestaRevelada: true,
      totalInicial: totalInicial,
      idsDominadas: idsDominadas,
      idsReforzadas: idsReforzadas,
      intentos: intentos,
    );
  }

  ActiveRecallState evaluar(CalificacionRecall calificacion) {
    if (completado || !respuestaRevelada) return this;

    final actual = cola.first;
    final nuevaCola = List<ProtocoloRecall>.from(cola)..removeAt(0);
    final nuevasDominadas = Set<String>.from(idsDominadas);
    final nuevasReforzadas = Set<String>.from(idsReforzadas);

    switch (calificacion) {
      case CalificacionRecall.facil:
        nuevasDominadas.add(actual.id);
      case CalificacionRecall.olvidado:
        nuevasReforzadas.add(actual.id);
        nuevaCola.insert(min(2, nuevaCola.length), actual);
      case CalificacionRecall.bien:
        nuevasReforzadas.add(actual.id);
        nuevaCola.add(actual);
    }

    return ActiveRecallState(
      cola: List<ProtocoloRecall>.unmodifiable(nuevaCola),
      respuestaUsuario: '',
      respuestaRevelada: false,
      totalInicial: totalInicial,
      idsDominadas: Set<String>.unmodifiable(nuevasDominadas),
      idsReforzadas: Set<String>.unmodifiable(nuevasReforzadas),
      intentos: intentos + 1,
    );
  }

  @override
  List<Object?> get props => [
        cola,
        respuestaUsuario,
        respuestaRevelada,
        totalInicial,
        idsDominadas,
        idsReforzadas,
        intentos,
      ];
}

/// Única Fuente de Verdad (Single Source of Truth) inmutable del ciclo UDF.
class AgroState extends Equatable {
  const AgroState({
    required this.cargando,
    required this.predios,
    required this.hatos,
    required this.animales,
    this.errorCarga,
    this.operacionEnCurso = false,
    required this.consultaBusqueda,
    required this.filtroEstadoSync,
    required this.mensajeError,
    required this.mensajeExito,
    required this.activeRecall,
    this.falloRedSimulado = TipoFalloRedSimulado.ninguno,
    this.errorSincronizacion,
    this.progresoLote = const ProgresoLoteMasivo.inactivo(),
    this.urlApiSync = 'http://localhost:5050/api/sync',
    this.ultimoResultadoSync,
  });

  factory AgroState.inicial([
    List<ProtocoloRecall> protocolos = const [],
  ]) {
    return AgroState(
      cargando: true,
      predios: const [],
      hatos: const [],
      animales: const [],
      consultaBusqueda: '',
      filtroEstadoSync: null,
      mensajeError: null,
      mensajeExito: null,
      activeRecall: ActiveRecallState.inicial(protocolos),
    );
  }

  final bool cargando;
  final List<Predio> predios;
  final List<Hato> hatos;
  final List<Animal> animales;
  final String? errorCarga;
  final bool operacionEnCurso;
  final String consultaBusqueda;
  final String? filtroEstadoSync;
  final String? mensajeError;
  final String? mensajeExito;
  final ActiveRecallState activeRecall;
  final TipoFalloRedSimulado falloRedSimulado;
  final String? errorSincronizacion;
  final ProgresoLoteMasivo progresoLote;
  final String urlApiSync;
  final ResultadoSyncHibrida? ultimoResultadoSync;

  List<Animal> get animalesVisibles {
    final consulta = consultaBusqueda.trim().toLowerCase();
    if (consulta.isEmpty && filtroEstadoSync == null) return animales;
    return animales
        .where((animal) {
          return (filtroEstadoSync == null ||
                  animal.estadoSync == filtroEstadoSync) &&
              (animal.numeroCaravana.toLowerCase().contains(consulta) ||
                  animal.raza.toLowerCase().contains(consulta));
        })
        .toList(growable: false);
  }

  int get totalPendientes =>
      animales.where((a) => a.estadoSync == 'PENDIENTE').length;

  int get totalSincronizados =>
      animales.where((a) => a.estadoSync == 'SINCRONIZADO').length;

  double get pesoTotalKg =>
      animales.fold(0.0, (acumulado, a) => acumulado + a.pesoActualKg);

  Hato? hatoPorId(String idHato) {
    for (final hato in hatos) {
      if (hato.idHato == idHato) return hato;
    }
    return null;
  }

  Predio? predioPorId(String idPredio) {
    for (final predio in predios) {
      if (predio.idPredio == idPredio) return predio;
    }
    return null;
  }

  AgroState copyWith({
    bool? cargando,
    Object? errorCarga = _sinCambio,
    bool? operacionEnCurso,
    List<Predio>? predios,
    List<Hato>? hatos,
    List<Animal>? animales,
    String? consultaBusqueda,
    Object? filtroEstadoSync = _sinCambio,
    Object? mensajeError = _sinCambio,
    Object? mensajeExito = _sinCambio,
    ActiveRecallState? activeRecall,
    TipoFalloRedSimulado? falloRedSimulado,
    Object? errorSincronizacion = _sinCambio,
    ProgresoLoteMasivo? progresoLote,
    String? urlApiSync,
    Object? ultimoResultadoSync = _sinCambio,
  }) {
    return AgroState(
      cargando: cargando ?? this.cargando,
      errorCarga: identical(errorCarga, _sinCambio)
          ? this.errorCarga
          : errorCarga as String?,
      operacionEnCurso: operacionEnCurso ?? this.operacionEnCurso,
      predios: predios ?? this.predios,
      hatos: hatos ?? this.hatos,
      animales: animales ?? this.animales,
      consultaBusqueda: consultaBusqueda ?? this.consultaBusqueda,
      filtroEstadoSync: identical(filtroEstadoSync, _sinCambio)
          ? this.filtroEstadoSync
          : filtroEstadoSync as String?,
      mensajeError: identical(mensajeError, _sinCambio)
          ? this.mensajeError
          : mensajeError as String?,
      mensajeExito: identical(mensajeExito, _sinCambio)
          ? this.mensajeExito
          : mensajeExito as String?,
      activeRecall: activeRecall ?? this.activeRecall,
      falloRedSimulado: falloRedSimulado ?? this.falloRedSimulado,
      errorSincronizacion: identical(errorSincronizacion, _sinCambio)
          ? this.errorSincronizacion
          : errorSincronizacion as String?,
      progresoLote: progresoLote ?? this.progresoLote,
      urlApiSync: urlApiSync ?? this.urlApiSync,
      ultimoResultadoSync: identical(ultimoResultadoSync, _sinCambio)
          ? this.ultimoResultadoSync
          : ultimoResultadoSync as ResultadoSyncHibrida?,
    );
  }

  @override
  List<Object?> get props => [
        cargando,
        errorCarga,
        operacionEnCurso,
        predios,
        hatos,
        animales,
        consultaBusqueda,
        filtroEstadoSync,
        mensajeError,
        mensajeExito,
        activeRecall,
        falloRedSimulado,
        errorSincronizacion,
        progresoLote,
        urlApiSync,
        ultimoResultadoSync,
      ];
}

const Object _sinCambio = Object();
