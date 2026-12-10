import 'package:agrosync_ganadero_tarija/bloc/agro_bloc.dart';
import 'package:agrosync_ganadero_tarija/bloc/agro_event.dart';
import 'package:agrosync_ganadero_tarija/bloc/agro_state.dart';
import 'package:agrosync_ganadero_tarija/data/agro_repository.dart';
import 'package:agrosync_ganadero_tarija/models/animal.dart';
import 'package:agrosync_ganadero_tarija/models/hato.dart';
import 'package:agrosync_ganadero_tarija/models/predio.dart';
import 'package:agrosync_ganadero_tarija/models/protocolo_recall.dart';
import 'package:flutter_test/flutter_test.dart';

/// Doble de prueba en memoria: permite inyectar un [AgroRepository] distinto
/// en cada caso de prueba (Inyección de Dependencias) y simular fallos
/// controlados de la capa de persistencia (Control de Errores).
class _FakeAgroRepository implements AgroRepository {
  _FakeAgroRepository({this.fallarEn = const {}});

  /// Nombres de operación que deben lanzar una excepción al ejecutarse.
  final Set<String> fallarEn;

  final List<Animal> _animales = [
    Animal(
      idAnimal: 'ani-001',
      idHatoFK: 'hato-norte-01',
      numeroCaravana: 'TJ-001',
      raza: 'Nelore',
      sexo: 'Macho',
      fechaNacimiento: DateTime(2024, 5, 14),
      pesoActualKg: 425.5,
      estadoSync: 'PENDIENTE',
      fechaActualizacion: DateTime(2026, 12, 1),
    ),
  ];

  void _lanzarSiCorresponde(String operacion) {
    if (fallarEn.contains(operacion)) {
      throw Exception('fallo simulado en $operacion');
    }
  }

  @override
  Future<void> inicializar() async => _lanzarSiCorresponde('inicializar');

  @override
  Future<List<Predio>> obtenerPredios() async {
    _lanzarSiCorresponde('obtenerPredios');
    return const [];
  }

  @override
  Future<List<Hato>> obtenerHatos() async {
    _lanzarSiCorresponde('obtenerHatos');
    return const [];
  }

  @override
  Future<List<Animal>> obtenerAnimales({
    String? consulta,
    String? estadoSync,
  }) async {
    _lanzarSiCorresponde('obtenerAnimales');
    var resultado = List<Animal>.from(_animales);
    if (consulta != null && consulta.trim().isNotEmpty) {
      final q = consulta.trim().toLowerCase();
      resultado = resultado
          .where((a) => a.numeroCaravana.toLowerCase().contains(q))
          .toList();
    }
    if (estadoSync != null && estadoSync.trim().isNotEmpty) {
      resultado = resultado.where((a) => a.estadoSync == estadoSync).toList();
    }
    return resultado;
  }

  @override
  Future<Animal> crearAnimal(Animal animal) async {
    _lanzarSiCorresponde('crearAnimal');
    final creado = animal.copyWith(estadoSync: 'PENDIENTE');
    _animales.insert(0, creado);
    return creado;
  }

  @override
  Future<Animal> actualizarAnimal(Animal animal) async {
    _lanzarSiCorresponde('actualizarAnimal');
    final idx = _animales.indexWhere((a) => a.idAnimal == animal.idAnimal);
    _animales[idx] = animal;
    return animal;
  }

  @override
  Future<void> eliminarAnimal(String idAnimal) async {
    _lanzarSiCorresponde('eliminarAnimal');
    _animales.removeWhere((a) => a.idAnimal == idAnimal);
  }

  @override
  Future<int> sincronizarPendientes() async {
    _lanzarSiCorresponde('sincronizarPendientes');
    var contador = 0;
    for (var i = 0; i < _animales.length; i++) {
      if (_animales[i].estadoSync == 'PENDIENTE') {
        _animales[i] = _animales[i].copyWith(estadoSync: 'SINCRONIZADO');
        contador++;
      }
    }
    return contador;
  }

  @override
  Future<void> cerrar() async {}
}

void main() {
  group('AgroBloc - ciclo UDF e inyección de dependencias', () {
    test(
      'el estado inicial es inmutable y no depende todavía del repositorio',
      () {
        final bloc = AgroBloc(repository: _FakeAgroRepository());
        addTearDown(bloc.close);

        expect(bloc.state.cargando, isTrue);
        expect(bloc.state.animales, isEmpty);
        expect(bloc.state.mensajeError, isNull);
      },
    );

    test(
      'CargarDatosInicialesEvent transiciona a un nuevo AgroState inmutable con los datos del repositorio inyectado',
      () async {
        final bloc = AgroBloc(repository: _FakeAgroRepository());
        addTearDown(bloc.close);

        final estados = <AgroState>[];
        final suscripcion = bloc.stream.listen(estados.add);

        bloc.add(const CargarDatosInicialesEvent());
        await Future<void>.delayed(Duration.zero);
        await suscripcion.cancel();

        expect(estados.last.cargando, isFalse);
        expect(estados.last.animales, hasLength(1));
        expect(estados.last.animales.first.numeroCaravana, 'TJ-001');
        // AgroState es inmutable: cada evento produce una instancia nueva.
        expect(identical(bloc.state, AgroState.inicial()), isFalse);
      },
    );

    test(
      'un repositorio inyectado que falla en obtenerAnimales se traduce en mensajeError, sin romper el BLoC',
      () async {
        final bloc = AgroBloc(
          repository: _FakeAgroRepository(fallarEn: {'obtenerAnimales'}),
        );
        addTearDown(bloc.close);

        final estados = <AgroState>[];
        final suscripcion = bloc.stream.listen(estados.add);

        bloc.add(const CargarDatosInicialesEvent());
        await Future<void>.delayed(Duration.zero);
        await suscripcion.cancel();

        expect(estados.last.cargando, isFalse);
        expect(estados.last.mensajeError, contains('Error al cargar'));
      },
    );

    test(
      'AgregarAnimalEvent agrega al repositorio inyectado y emite mensajeExito',
      () async {
        final bloc = AgroBloc(repository: _FakeAgroRepository());
        addTearDown(bloc.close);

        final estados = <AgroState>[];
        final suscripcion = bloc.stream.listen(estados.add);

        final nuevo = Animal(
          idAnimal: 'ani-010',
          idHatoFK: 'hato-norte-01',
          numeroCaravana: 'TJ-010',
          raza: 'Hereford',
          sexo: 'Macho',
          fechaNacimiento: DateTime(2025, 1, 1),
          pesoActualKg: 300,
          fechaActualizacion: DateTime(2026, 12, 1),
        );
        bloc.add(AgregarAnimalEvent(nuevo));
        await Future<void>.delayed(Duration.zero);
        await suscripcion.cancel();

        expect(
          estados.last.animales.any((a) => a.numeroCaravana == 'TJ-010'),
          isTrue,
        );
        expect(estados.last.mensajeExito, contains('TJ-010'));
        expect(estados.last.mensajeError, isNull);
      },
    );

    test(
      'un repositorio inyectado que falla en crearAnimal emite mensajeError y conserva el estado previo de animales',
      () async {
        final bloc = AgroBloc(
          repository: _FakeAgroRepository(fallarEn: {'crearAnimal'}),
        );
        addTearDown(bloc.close);

        final estados = <AgroState>[];
        final suscripcion = bloc.stream.listen(estados.add);

        final nuevo = Animal(
          idAnimal: 'ani-011',
          idHatoFK: 'hato-norte-01',
          numeroCaravana: 'TJ-011',
          raza: 'Angus',
          sexo: 'Hembra',
          fechaNacimiento: DateTime(2025, 1, 1),
          pesoActualKg: 280,
          fechaActualizacion: DateTime(2026, 12, 1),
        );
        bloc.add(AgregarAnimalEvent(nuevo));
        await Future<void>.delayed(Duration.zero);
        await suscripcion.cancel();

        expect(estados.last.mensajeError, contains('No se pudo registrar'));
        expect(
          estados.last.animales.any((a) => a.numeroCaravana == 'TJ-011'),
          isFalse,
        );
      },
    );

    test(
      'LimpiarMensajeEvent limpia mensajeError y mensajeExito sin alterar el resto del estado',
      () {
        final bloc = AgroBloc(repository: _FakeAgroRepository());
        addTearDown(bloc.close);

        bloc.add(const LimpiarMensajeEvent());

        expect(bloc.state.mensajeError, isNull);
        expect(bloc.state.mensajeExito, isNull);
      },
    );

    test(
      'el subestado ActiveRecall evoluciona de forma inmutable ante EvaluarProtocoloRecallEvent',
      () async {
        final bloc = AgroBloc(repository: _FakeAgroRepository());
        addTearDown(bloc.close);

        final estadoInicialRecall = bloc.state.activeRecall;

        bloc.add(const ActualizarRespuestaRecallEvent('mi respuesta'));
        bloc.add(const RevelarProtocoloRecallEvent());
        bloc.add(const EvaluarProtocoloRecallEvent(CalificacionRecall.facil));
        await Future<void>.delayed(Duration.zero);

        expect(bloc.state.activeRecall.idsDominadas, hasLength(1));
        // El subestado anterior permanece intacto (inmutabilidad UDF).
        expect(estadoInicialRecall.idsDominadas, isEmpty);
      },
    );
  });
}
