import 'dart:async';
import 'dart:io';

import 'package:agrosync_ganadero_tarija/core/di/injection_container.dart';
import 'package:agrosync_ganadero_tarija/data/datasources/datos_semilla_agrosync.dart';
import 'package:agrosync_ganadero_tarija/data/datasources/sqlite_local_datasource.dart';
import 'package:agrosync_ganadero_tarija/data/repositories/agro_repository_impl.dart';
import 'package:agrosync_ganadero_tarija/data/services/autenticacion_local_service.dart';
import 'package:agrosync_ganadero_tarija/data/services/lote_masivo_stream_service.dart';
import 'package:agrosync_ganadero_tarija/data/services/procesador_lote_isolate.dart';
import 'package:agrosync_ganadero_tarija/domain/entities/animal.dart';
import 'package:agrosync_ganadero_tarija/domain/entities/hato.dart';
import 'package:agrosync_ganadero_tarija/domain/entities/lote_procesamiento.dart';
import 'package:agrosync_ganadero_tarija/domain/entities/predio.dart';
import 'package:agrosync_ganadero_tarija/domain/entities/registro_peso.dart';
import 'package:agrosync_ganadero_tarija/domain/repositories/agro_repository.dart';
import 'package:agrosync_ganadero_tarija/main.dart';
import 'package:agrosync_ganadero_tarija/presentation/bloc/agro_event.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

class _FakeReactiveRepository implements AgroRepository {
  final _controller = StreamController<List<Animal>>.broadcast();
  final List<Predio> _predios = List<Predio>.from(
    DatosSemillaAgroSync.prediosIniciales(),
  );
  final List<Hato> _hatos = List<Hato>.from(
    DatosSemillaAgroSync.hatosIniciales(),
  );
  final List<Animal> _animales = List<Animal>.from(
    DatosSemillaAgroSync.animalesIniciales(),
  );

  void _emitir() {
    if (!_controller.isClosed) {
      _controller.add(List<Animal>.unmodifiable(_animales));
    }
  }

  @override
  Future<void> inicializar() async => _emitir();

  @override
  Future<List<Predio>> obtenerPredios() async => List.unmodifiable(_predios);

  @override
  Future<List<Hato>> obtenerHatos() async => List.unmodifiable(_hatos);

  @override
  Future<List<Animal>> obtenerAnimales({
    String? consulta,
    String? estadoSync,
  }) async => List.unmodifiable(_animales);

  @override
  Stream<List<Animal>> observarAnimales() => _controller.stream;

  @override
  Future<Animal> crearAnimal(Animal animal) async {
    _animales.insert(0, animal);
    _emitir();
    return animal;
  }

  @override
  Future<int> crearAnimalesEnLote(List<Animal> animales) async {
    _animales.insertAll(0, animales);
    _emitir();
    return animales.length;
  }

  @override
  Future<Animal> actualizarAnimal(Animal animal) async {
    final idx = _animales.indexWhere((a) => a.idAnimal == animal.idAnimal);
    _animales[idx] = animal;
    _emitir();
    return animal;
  }

  @override
  Future<void> eliminarAnimal(String idAnimal) async {
    _animales.removeWhere((a) => a.idAnimal == idAnimal);
    _emitir();
  }

  @override
  Future<int> sincronizarPendientes() async {
    var count = 0;
    for (var i = 0; i < _animales.length; i++) {
      if (_animales[i].estadoSync == 'PENDIENTE') {
        _animales[i] = _animales[i].copyWith(estadoSync: 'SINCRONIZADO');
        count++;
      }
    }
    _emitir();
    return count;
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
    if (!_controller.isClosed) {
      await _controller.close();
    }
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
  group('Actividad 6 – Isolates, Streams Reactivos y 3 Controles de Errores', () {
    test(
      'Isolate.run procesa 4.000 registros y aísla datos corruptos sin detener el lote (Control #2)',
      () async {
        const procesador = ProcesadorLoteIsolateService();
        final resultado = await procesador.procesar(
          const SolicitudLoteMasivo(
            cantidadTotal: 4000,
            prefijoLote: 'ISO',
            hatosDisponibles: ['hato-norte-01', 'hato-sur-02'],
            inyectarCorruptos: true,
          ),
        );

        expect(resultado.totalGenerados, 4000);
        expect(resultado.registrosCorruptos.length, greaterThan(50));
        expect(
          resultado.registrosValidos.length +
              resultado.registrosCorruptos.length,
          4000,
        );
        expect(
          resultado.registrosValidos.every(
            (a) =>
                a.numeroCaravana.isNotEmpty &&
                a.raza.isNotEmpty &&
                a.pesoActualKg > 0,
          ),
          isTrue,
        );
      },
    );

    test(
      'SQLite batch + Stream reactivo actualizan automáticamente los suscriptores en segundo plano',
      () async {
        final tempDir = Directory.systemTemp.createTempSync(
          'agrosync_stream_test_',
        );
        final repo = AgroRepositoryImpl(
          localDataSource: SqliteLocalDataSource(
            rutaPersonalizadaDb: p.join(tempDir.path, 'stream_test.db'),
          ),
        );
        addTearDown(() async {
          await repo.cerrar();
          if (tempDir.existsSync()) {
            tempDir.deleteSync(recursive: true);
          }
        });

        await repo.inicializar();
        final emisiones = <int>[];
        final sub = repo.observarAnimales().listen(
          (lista) => emisiones.add(lista.length),
        );

        final service = LoteMasivoStreamService(repository: repo);
        addTearDown(service.dispose);

        final resultado = await service.ejecutarSimulacionMasiva(
          cantidadTotal: 3000,
          registrosAInsertarEnBd: 12,
          tamanoBloque: 4,
          pausaEntreBloques: Duration.zero,
        );

        await Future<void>.delayed(const Duration(milliseconds: 50));
        await sub.cancel();

        expect(resultado.fase, FaseLoteMasivo.completado);
        expect(resultado.insertadosEnBd, 12);
        expect(resultado.corruptosDescartados, greaterThan(0));
        // Emisiones progresivas en el Stream (3 bloques: 3 -> 7 -> 11 -> 15)
        expect(emisiones, containsAllInOrder([7, 11, 15]));
      },
    );

    test(
      'Control #1: captura TimeoutException y SocketException y se recupera con Reintentar',
      () async {
        final repo = _FakeReactiveRepository();
        addTearDown(repo.cerrar);

        final bloc = InjectionContainer.crearAgroBloc(
          repository: repo,
          tiempoLimiteSync: const Duration(milliseconds: 350),
          latenciaSyncNormal: Duration.zero,
        );
        addTearDown(bloc.close);

        bloc.add(const CargarDatosInicialesEvent());
        await Future<void>.delayed(Duration.zero);

        // 1) Forzar TimeoutException
        bloc.add(
          const CambiarFalloRedSimuladoEvent(TipoFalloRedSimulado.timeout),
        );
        bloc.add(const SimularSincronizacionEvent());
        await Future<void>.delayed(const Duration(milliseconds: 500));
        expect(bloc.state.errorSincronizacion, contains('tiempo de espera'));
        expect(bloc.state.operacionEnCurso, isFalse);

        // 2) Forzar SocketException (Sin señal)
        bloc.add(
          const CambiarFalloRedSimuladoEvent(TipoFalloRedSimulado.sinSenal),
        );
        bloc.add(const SimularSincronizacionEvent());
        await Future<void>.delayed(const Duration(milliseconds: 320));
        expect(bloc.state.errorSincronizacion, contains('Sin señal'));

        // 3) Reintentar con recuperación
        bloc.add(const SimularSincronizacionEvent(forzarRecuperacion: true));
        await Future<void>.delayed(const Duration(milliseconds: 100));
        expect(bloc.state.errorSincronizacion, isNull);
        expect(bloc.state.totalPendientes, 0);
      },
    );

    testWidgets(
      'Control #3: salir de PruebaCicloVidaScreen a mitad de carga no lanza setState after dispose',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(430, 932);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final repo = _FakeReactiveRepository();
        addTearDown(repo.cerrar);

        await tester.pumpWidget(
          AgroSyncApp(
            repository: repo,
            usuarioInicial: AutenticacionLocalService.adminDemo,
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const Key('tab_concurrencia')));
        await tester.pumpAndSettle();

        final btnCicloVida = find.byKey(const Key('btn_abrir_vista_ciclo_vida'));
        await tester.scrollUntilVisible(
          btnCicloVida.hitTestable(),
          200,
          scrollable: find
              .descendant(
                of: find.byType(ListView),
                matching: find.byType(Scrollable),
              )
              .first,
        );
        await tester.pumpAndSettle();
        await tester.tap(btnCicloVida);
        await tester.pumpAndSettle();

        // Inicia carga asíncrona de 3 s y sale inmediatamente de la pantalla
        await tester.tap(find.byKey(const Key('btn_iniciar_prueba_mounted')));
        await tester.pump(const Duration(milliseconds: 200));

        // Regresa antes de que termine el Future.delayed(3s) -> dispara dispose()
        await tester.pageBack();
        await tester.pump(const Duration(milliseconds: 500));

        // Avanza el reloj más allá de los 3 s: si faltara `if (!mounted) return`, fallaría aquí
        await tester.pump(const Duration(seconds: 4));
        expect(tester.takeException(), isNull);
      },
    );
  });
}
