import 'package:equatable/equatable.dart';

import 'animal.dart';

/// Tipo de fallo de red configurable para pruebas controladas (Actividad 6 - Paso 4.1).
enum TipoFalloRedSimulado {
  ninguno('Sin fallo simulado'),
  timeout('Timeout de red (> 3 s)'),
  sinSenal('Sin señal en campo (SocketException)');

  const TipoFalloRedSimulado(this.etiqueta);

  final String etiqueta;
}

/// Registro inválido aislado durante la validación en el Isolate sin detener el lote.
class RegistroCorrupto extends Equatable {
  const RegistroCorrupto({
    required this.indice,
    required this.codigoOriginal,
    required this.motivo,
  });

  final int indice;
  final String codigoOriginal;
  final String motivo;

  @override
  List<Object?> get props => [indice, codigoOriginal, motivo];
}

/// Resultado inmutable devuelto desde el Isolate tras generar y validar miles de registros.
class ResultadoAnalisisIsolate extends Equatable {
  const ResultadoAnalisisIsolate({
    required this.totalGenerados,
    required this.registrosValidos,
    required this.registrosCorruptos,
    required this.pesoPromedioKg,
    required this.tiempoCpuMs,
  });

  final int totalGenerados;
  final List<Animal> registrosValidos;
  final List<RegistroCorrupto> registrosCorruptos;
  final double pesoPromedioKg;
  final int tiempoCpuMs;

  @override
  List<Object?> get props => [
        totalGenerados,
        registrosValidos,
        registrosCorruptos,
        pesoPromedioKg,
        tiempoCpuMs,
      ];
}

enum FaseLoteMasivo {
  inactivo,
  procesandoIsolate,
  insertandoProgresivo,
  completado,
  error,
}

/// Evento emitido continuamente por el Stream de procesamiento masivo en segundo plano.
class ProgresoLoteMasivo extends Equatable {
  const ProgresoLoteMasivo({
    required this.fase,
    required this.progreso,
    required this.mensajeEstado,
    required this.totalAnalizados,
    required this.validosEnIsolate,
    required this.corruptosDescartados,
    required this.insertadosEnBd,
    required this.objetivoInsercionBd,
    required this.pesoPromedioKg,
    required this.tiempoCpuMs,
    required this.muestraCorruptos,
    this.errorDetalle,
  });

  const ProgresoLoteMasivo.inactivo()
      : fase = FaseLoteMasivo.inactivo,
        progreso = 0.0,
        mensajeEstado = 'Listo para simular carga masiva en segundo plano.',
        totalAnalizados = 0,
        validosEnIsolate = 0,
        corruptosDescartados = 0,
        insertadosEnBd = 0,
        objetivoInsercionBd = 0,
        pesoPromedioKg = 0.0,
        tiempoCpuMs = 0,
        muestraCorruptos = const [],
        errorDetalle = null;

  final FaseLoteMasivo fase;
  final double progreso;
  final String mensajeEstado;
  final int totalAnalizados;
  final int validosEnIsolate;
  final int corruptosDescartados;
  final int insertadosEnBd;
  final int objetivoInsercionBd;
  final double pesoPromedioKg;
  final int tiempoCpuMs;
  final List<RegistroCorrupto> muestraCorruptos;
  final String? errorDetalle;

  bool get enEjecucion =>
      fase == FaseLoteMasivo.procesandoIsolate ||
      fase == FaseLoteMasivo.insertandoProgresivo;

  @override
  List<Object?> get props => [
        fase,
        progreso,
        mensajeEstado,
        totalAnalizados,
        validosEnIsolate,
        corruptosDescartados,
        insertadosEnBd,
        objetivoInsercionBd,
        pesoPromedioKg,
        tiempoCpuMs,
        muestraCorruptos,
        errorDetalle,
      ];
}
