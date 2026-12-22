import 'dart:async';

import 'package:agrosync_ganadero_tarija/core/di/injection_container.dart';
import 'package:agrosync_ganadero_tarija/core/errors/agro_failure.dart';
import 'package:agrosync_ganadero_tarija/domain/entities/animal.dart';
import 'package:agrosync_ganadero_tarija/domain/entities/hato.dart';
import 'package:agrosync_ganadero_tarija/domain/entities/predio.dart';
import 'package:agrosync_ganadero_tarija/domain/entities/protocolo_recall.dart';
import 'package:agrosync_ganadero_tarija/domain/entities/registro_peso.dart';
import 'package:agrosync_ganadero_tarija/domain/repositories/agro_repository.dart';
import 'package:agrosync_ganadero_tarija/domain/usecases/crear_animal_usecase.dart';
import 'package:agrosync_ganadero_tarija/presentation/bloc/agro_event.dart';
import 'package:agrosync_ganadero_tarija/presentation/bloc/agro_state.dart';
import 'package:flutter_test/flutter_test.dart';

/// Doble de prueba en memoria para el contrato de dominio [AgroRepository].
/// Verifica Inyección de Dependencias, Casos de Uso y control de errores UDF.
class _FakeAgroRepository implements AgroRepository {
  _FakeAgroRepository({this.fallarEn = const {}});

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

  final _streamController = StreamController<List<Animal>>.broadcast();

  @override
  Stream<List<Animal>> observarAnimales() => _streamController.stream;

  @override
  Future<int> crearAnimalesEnLote(List<Animal> animales) async {
    _lanzarSiCorresponde('crearAnimalesEnLote');
    for (final a in animales) {
      _animales.insert(0, a.copyWith(estadoSync: 'PENDIENTE'));
    }
    _streamController.add(List<Animal>.unmodifiable(_animales));
    return animales.length;
  }

  @override
  Future<List<Animal>> obtenerPendientesSync() async =>
      _animales.where((a) => !a.estaSincronizado).toList();

  @override
  Future<void> confirmarPushExitoso(List<Animal> confirmados) async {}

  @override
  Future<int> aplicarCambiosPull(List<Animal> remotos) async => 0;

  @override
  Future<int> obtenerLastSyncMs() async => 0;

  @override
  Future<void> guardarLastSyncMs(int epochMs) async {}

  @override
  Future<void> cerrar() async {
    await _streamController.close();
  }

  @override
  Future<List<RegistroPeso>> obtenerHistorialPeso(String idAnimalFK) async =>
      [];

  @override
  Future<RegistroPeso> agregarRegistroPeso(RegistroPeso registro) async =>
      registro;

  @override
  Future<void> eliminarRegistroPeso(String idRegistro) async {}
}

void main() {
  group('Clean Architecture - UseCases de Dominio', () {
    test(
      'CrearAnimalUseCase rechaza peso <= 0 con AgroFailure antes de tocar el repositorio',
      () {
        final useCase = CrearAnimalUseCase(_FakeAgroRepository());
        final invalido = Animal(
          idAnimal: 'ani-bad',
          idHatoFK: 'hato-norte-01',
          numeroCaravana: 'tj-777',
          raza: 'Nelore',
          sexo: 'Macho',
          fechaNacimiento: DateTime(2025, 1, 1),
          pesoActualKg: 0,
          fechaActualizacion: DateTime(2026, 12, 1),
        );

        expect(() => useCase(invalido), throwsA(isA<AgroFailure>()));
      },
    );
  });

  group('AgroBloc - ciclo UDF, inyección de dependencias y control de errores', () {
    test(
      'el estado inicial es inmutable y comienza en modo cargando',
      () {
        final bloc = InjectionContainer.crearAgroBloc(
          repository: _FakeAgroRepository(),
        );
        addTearDown(bloc.close);

        expect(bloc.state.cargando, isTrue);
        expect(bloc.state.animales, isEmpty);
        expect(bloc.state.mensajeError, isNull);
      },
    );

    test(
      'CargarDatosInicialesEvent transiciona a un nuevo AgroState inmutable con los datos del repositorio inyectado',
      () async {
        final bloc = InjectionContainer.crearAgroBloc(
          repository: _FakeAgroRepository(),
        );
        addTearDown(bloc.close);

        final estados = <AgroState>[];
        final suscripcion = bloc.stream.listen(estados.add);

        bloc.add(const CargarDatosInicialesEvent());
        await Future<void>.delayed(Duration.zero);
        await suscripcion.cancel();

        expect(estados.last.cargando, isFalse);
        expect(estados.last.animales, hasLength(1));
        expect(estados.last.animales.first.numeroCaravana, 'TJ-001');
        expect(identical(bloc.state, AgroState.inicial()), isFalse);
      },
    );

    test(
      'un repositorio inyectado que falla en obtenerAnimales se traduce en errorCarga, sin romper el BLoC',
      () async {
        final bloc = InjectionContainer.crearAgroBloc(
          repository: _FakeAgroRepository(fallarEn: {'obtenerAnimales'}),
        );
        addTearDown(bloc.close);

        final estados = <AgroState>[];
        final suscripcion = bloc.stream.listen(estados.add);

        bloc.add(const CargarDatosInicialesEvent());
        await Future<void>.delayed(Duration.zero);
        await suscripcion.cancel();

        expect(estados.last.cargando, isFalse);
        expect(estados.last.errorCarga, contains('No se pudo cargar'));
      },
    );

    test(
      'AgregarAnimalEvent agrega al repositorio inyectado y emite mensajeExito',
      () async {
        final bloc = InjectionContainer.crearAgroBloc(
          repository: _FakeAgroRepository(),
        );
        addTearDown(bloc.close);

        bloc.add(const CargarDatosInicialesEvent());
        await Future<void>.delayed(Duration.zero);

        final estados = <AgroState>[];
        final suscripcion = bloc.stream.listen(estados.add);

        final nuevo = Animal(
          idAnimal: 'ani-010',
          idHatoFK: 'hato-norte-01',
          numeroCaravana: 'tj-010',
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
      'un repositorio inyectado que falla en crearAnimal emite mensajeError y conserva el estado previo',
      () async {
        final bloc = InjectionContainer.crearAgroBloc(
          repository: _FakeAgroRepository(fallarEn: {'crearAnimal'}),
        );
        addTearDown(bloc.close);

        bloc.add(const CargarDatosInicialesEvent());
        await Future<void>.delayed(Duration.zero);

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
        final bloc = InjectionContainer.crearAgroBloc(
          repository: _FakeAgroRepository(),
        );
        addTearDown(bloc.close);

        bloc.add(const LimpiarMensajeEvent());

        expect(bloc.state.mensajeError, isNull);
        expect(bloc.state.mensajeExito, isNull);
      },
    );

    test(
      'el subestado ActiveRecall evoluciona de forma inmutable ante EvaluarProtocoloRecallEvent',
      () async {
        final bloc = InjectionContainer.crearAgroBloc(
          repository: _FakeAgroRepository(),
        );
        addTearDown(bloc.close);

        final estadoInicialRecall = bloc.state.activeRecall;

        bloc.add(const ActualizarRespuestaRecallEvent('mi respuesta'));
        bloc.add(const RevelarProtocoloRecallEvent());
        bloc.add(const EvaluarProtocoloRecallEvent(CalificacionRecall.facil));
        await Future<void>.delayed(Duration.zero);

        expect(bloc.state.activeRecall.idsDominadas, hasLength(1));
        expect(estadoInicialRecall.idsDominadas, isEmpty);
      },
    );
  });
}
