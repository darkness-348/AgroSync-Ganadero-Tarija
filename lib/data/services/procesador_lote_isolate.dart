import '../../core/concurrency/isolate_runner.dart';
import '../../domain/entities/animal.dart';
import '../../domain/entities/lote_procesamiento.dart';

/// Parámetros inmutables enviados al Isolate (sin referencias a UI ni memoria compartida).
class SolicitudLoteMasivo {
  const SolicitudLoteMasivo({
    required this.cantidadTotal,
    required this.prefijoLote,
    required this.hatosDisponibles,
    this.inyectarCorruptos = true,
  });

  final int cantidadTotal;
  final String prefijoLote;
  final List<String> hatosDisponibles;
  final bool inyectarCorruptos;
}

/// Función pura de nivel superior ejecutada en un Isolate separado de CPU (Isolate.run / compute).
/// Genera, valida y calcula estadísticas sobre 3.000–5.000 registros agroindustriales,
/// aislando registros corruptos sin detener el procesamiento del lote completo.
ResultadoAnalisisIsolate procesarYValidarLoteEnIsolate(
  SolicitudLoteMasivo solicitud,
) {
  final cronometro = Stopwatch()..start();
  final razas = const [
    'Nelore',
    'Brahman',
    'Criollo Chaqueño',
    'Brangus',
    'Hereford',
    'Braford',
  ];
  final hatos = solicitud.hatosDisponibles.isEmpty
      ? const ['hato-norte-01']
      : solicitud.hatosDisponibles;

  final validos = <Animal>[];
  final corruptos = <RegistroCorrupto>[];
  var sumaPesos = 0.0;
  final ahora = DateTime.now();

  for (var i = 1; i <= solicitud.cantidadTotal; i++) {
    // Cálculo intensivo sintético para evidenciar que no bloquea el Main Isolate
    var checksum = 0.0;
    for (var k = 0; k < 45; k++) {
      checksum += ((i * 19 + k * 7) % 97) / 13.0;
    }

    var caravana = '${solicitud.prefijoLote}-${i.toString().padLeft(4, '0')}';
    var raza = razas[i % razas.length];
    var pesoKg = 260.0 + ((i * 23 + checksum.round()) % 290) + 0.5;

    // Inyección deliberada de datos corruptos (Control de Errores #2 - Paso 4.2)
    if (solicitud.inyectarCorruptos) {
      if (i % 97 == 0) {
        pesoKg = -((i % 40) + 5.0);
      } else if (i % 131 == 0) {
        caravana = '   ';
      } else if (i % 157 == 0) {
        raza = '';
      } else if (i % 199 == 0) {
        pesoKg = 0.0;
      }
    }

    // Validación y aislamiento de registros corruptos sin abortar el lote
    if (caravana.trim().isEmpty) {
      corruptos.add(
        RegistroCorrupto(
          indice: i,
          codigoOriginal: '(vacío)',
          motivo: 'Caravana vacía o inválida',
        ),
      );
      continue;
    }
    if (raza.trim().isEmpty) {
      corruptos.add(
        RegistroCorrupto(
          indice: i,
          codigoOriginal: caravana,
          motivo: 'Raza vacía en registro del lote',
        ),
      );
      continue;
    }
    if (!pesoKg.isFinite || pesoKg <= 0) {
      corruptos.add(
        RegistroCorrupto(
          indice: i,
          codigoOriginal: caravana,
          motivo: 'Peso inválido (${pesoKg.toStringAsFixed(1)} kg <= 0)',
        ),
      );
      continue;
    }

    sumaPesos += pesoKg;
    final hexIndex = i.toRadixString(16).padLeft(12, '0');
    final loteHex = (solicitud.prefijoLote.hashCode.abs() & 0xFFFF)
        .toRadixString(16)
        .padLeft(4, '0');
    validos.add(
      Animal(
        idAnimal: '22222222-$loteHex-4222-8222-$hexIndex',
        idHatoFK: hatos[i % hatos.length],
        numeroCaravana: caravana,
        raza: raza,
        sexo: i.isEven ? 'Hembra' : 'Macho',
        fechaNacimiento: DateTime(2023 + (i % 3), (i % 12) + 1, (i % 27) + 1),
        pesoActualKg: double.parse(pesoKg.toStringAsFixed(1)),
        estado: 'Activo',
        estadoSync: 'PENDIENTE',
        syncStatus: SyncStatus.pendingInsert,
        fechaActualizacion: ahora,
        updatedAtMs: ahora.toUtc().millisecondsSinceEpoch,
        isDeleted: false,
      ),
    );
  }

  cronometro.stop();

  return ResultadoAnalisisIsolate(
    totalGenerados: solicitud.cantidadTotal,
    registrosValidos: List<Animal>.unmodifiable(validos),
    registrosCorruptos: List<RegistroCorrupto>.unmodifiable(corruptos),
    pesoPromedioKg: validos.isEmpty ? 0.0 : sumaPesos / validos.length,
    tiempoCpuMs: cronometro.elapsedMilliseconds,
  );
}

/// Servicio fachada que despacha el cálculo pesado hacia [ejecutarEnIsolate].
class ProcesadorLoteIsolateService {
  const ProcesadorLoteIsolateService();

  Future<ResultadoAnalisisIsolate> procesar(SolicitudLoteMasivo solicitud) {
    return ejecutarEnIsolate(procesarYValidarLoteEnIsolate, solicitud);
  }
}
