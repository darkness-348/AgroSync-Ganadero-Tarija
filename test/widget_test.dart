import 'dart:async';

import 'package:agrosync_ganadero_tarija/data/datasources/datos_semilla_agrosync.dart';
import 'package:agrosync_ganadero_tarija/data/services/autenticacion_local_service.dart';
import 'package:agrosync_ganadero_tarija/domain/entities/animal.dart';
import 'package:agrosync_ganadero_tarija/domain/entities/hato.dart';
import 'package:agrosync_ganadero_tarija/domain/entities/predio.dart';
import 'package:agrosync_ganadero_tarija/domain/entities/registro_peso.dart';
import 'package:agrosync_ganadero_tarija/domain/repositories/agro_repository.dart';
import 'package:agrosync_ganadero_tarija/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Doble de prueba en memoria que implementa el contrato de dominio [AgroRepository]
/// para pruebas de UI/UDF deterministas dentro de FakeAsync.
class _FakeAgroRepository implements AgroRepository {
  _FakeAgroRepository({this.fallosDeCarga = 0, bool vacio = false})
    : _animales = vacio
          ? []
          : List<Animal>.from(DatosSemillaAgroSync.animalesIniciales());

  int fallosDeCarga;
  final List<Predio> _predios = List<Predio>.from(
    DatosSemillaAgroSync.prediosIniciales(),
  );
  final List<Hato> _hatos = List<Hato>.from(
    DatosSemillaAgroSync.hatosIniciales(),
  );
  final List<Animal> _animales;

  @override
  Future<void> inicializar() async {
    if (fallosDeCarga > 0) {
      fallosDeCarga--;
      throw StateError('Fallo de carga');
    }
  }

  @override
  Future<List<Predio>> obtenerPredios() async => List.unmodifiable(_predios);

  @override
  Future<List<Hato>> obtenerHatos() async => List.unmodifiable(_hatos);

  @override
  Future<List<Animal>> obtenerAnimales({
    String? consulta,
    String? estadoSync,
  }) async {
    var resultado = List<Animal>.from(_animales);
    if (consulta != null && consulta.trim().isNotEmpty) {
      final q = consulta.trim().toLowerCase();
      resultado = resultado
          .where(
            (a) =>
                a.numeroCaravana.toLowerCase().contains(q) ||
                a.raza.toLowerCase().contains(q),
          )
          .toList();
    }
    if (estadoSync != null && estadoSync.trim().isNotEmpty) {
      resultado = resultado.where((a) => a.estadoSync == estadoSync).toList();
    }
    return resultado;
  }

  @override
  Future<Animal> crearAnimal(Animal animal) async {
    final creado = animal.copyWith(estadoSync: 'PENDIENTE');
    _animales.insert(0, creado);
    return creado;
  }

  @override
  Future<Animal> actualizarAnimal(Animal animal) async {
    final idx = _animales.indexWhere((a) => a.idAnimal == animal.idAnimal);
    _animales[idx] = animal;
    return animal;
  }

  @override
  Future<void> eliminarAnimal(String idAnimal) async {
    _animales.removeWhere((a) => a.idAnimal == idAnimal);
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
    return count;
  }

  final _streamController = StreamController<List<Animal>>.broadcast();

  @override
  Stream<List<Animal>> observarAnimales() => _streamController.stream;

  @override
  Future<int> crearAnimalesEnLote(List<Animal> animales) async {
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
  testWidgets('CRUD, validación y confirmación visual de las fichas', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(430, 932);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final repository = _FakeAgroRepository();
    await tester.pumpWidget(
      AgroSyncApp(
        repository: repository,
        usuarioInicial: AutenticacionLocalService.adminDemo,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Caravana TJ-001'), findsOneWidget);
    await tester.tap(find.byKey(const Key('fab_nuevo_animal')));
    await tester.pumpAndSettle();
    final guardar = find.byKey(const Key('btn_guardar_animal'));
    await tester.tap(guardar);
    await tester.pumpAndSettle();
    expect(find.text('La caravana es obligatoria.'), findsOneWidget);
    expect(find.text('La raza es obligatoria.'), findsOneWidget);
    expect(find.text('Selecciona la fecha de nacimiento.'), findsOneWidget);

    final caravana = find.byKey(const Key('campo_caravana'));
    final peso = find.byKey(const Key('campo_peso'));
    await tester.enterText(caravana, ' tj-001 ');
    await tester.enterText(peso, 'NaN');
    await tester.pumpAndSettle();
    expect(find.text('Esta caravana ya está registrada.'), findsOneWidget);
    expect(find.text('Ingresa un peso válido mayor a 0.'), findsOneWidget);

    await tester.enterText(caravana, 'TJ-010');
    await tester.enterText(find.byKey(const Key('campo_raza')), 'Hereford');
    await tester.enterText(peso, '395,25');
    final hato = find.byKey(const Key('campo_hato'));
    await tester.ensureVisible(hato);
    await tester.tap(hato);
    await tester.pumpAndSettle();
    await tester.tap(
      find.text(DatosSemillaAgroSync.hatosIniciales().first.nombre).last,
    );
    await tester.pumpAndSettle();
    final fecha = find.byKey(const Key('campo_fecha_nacimiento'));
    await tester.ensureVisible(fecha);
    await tester.tap(fecha);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Seleccionar'));
    await tester.pumpAndSettle();
    await tester.tap(guardar);
    await tester.pumpAndSettle();

    expect(find.text('Caravana "TJ-010" registrada.'), findsOneWidget);
    expect((await repository.obtenerAnimales()).first.pesoActualKg, 395.25);
    final editar = find.byKey(const Key('btn_editar_TJ-010'));
    final inventario = find
        .descendant(
          of: find.byType(CustomScrollView),
          matching: find.byType(Scrollable),
        )
        .first;
    await tester.scrollUntilVisible(
      editar.hitTestable(),
      160,
      scrollable: inventario,
    );
    await tester.pumpAndSettle();
    await tester.tap(editar);
    await tester.pumpAndSettle();
    await tester.enterText(peso, '420.5');
    await tester.tap(guardar);
    await tester.pumpAndSettle();
    expect(find.text('420.5 kg'), findsOneWidget);

    final eliminar = find.byKey(const Key('btn_eliminar_TJ-010'));
    await tester.scrollUntilVisible(
      eliminar.hitTestable(),
      120,
      scrollable: inventario,
    );
    await tester.pumpAndSettle();
    await tester.tap(eliminar);
    await tester.pumpAndSettle();
    expect(find.text('Confirmar eliminación'), findsOneWidget);
    await tester.tap(find.byKey(const Key('btn_confirmar_eliminar')));
    await tester.pumpAndSettle();
    expect(find.text('Caravana TJ-010'), findsNothing);
    expect(find.text('Ficha eliminada.'), findsOneWidget);
  });

  testWidgets(
    'El filtro conserva los totales y permite limpiar los criterios',
    (tester) async {
      tester.view.physicalSize = const Size(1280, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        AgroSyncApp(
          repository: _FakeAgroRepository(),
          usuarioInicial: AutenticacionLocalService.adminDemo,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(NavigationRail), findsOneWidget);
      expect(
        tester.getTopLeft(find.byKey(const Key('animal_card_TJ-001'))).dy,
        tester.getTopLeft(find.byKey(const Key('animal_card_TJ-002'))).dy,
      );
      final consulta = find.byKey(const Key('campo_busqueda_animales'));
      await tester.enterText(consulta, '  nelore ');
      await tester.pumpAndSettle();
      expect(find.text('1 de 3 fichas'), findsOneWidget);
      expect(find.text('1147.5 kg'), findsOneWidget);
      expect(find.text('Caravana TJ-001'), findsOneWidget);

      await tester.tap(find.byKey(const Key('chip_sync_sincronizado')));
      await tester.pumpAndSettle();
      expect(find.text('Sin coincidencias'), findsOneWidget);
      expect(find.text('1147.5 kg'), findsOneWidget);
      await tester.tap(find.text('Limpiar filtros'));
      await tester.pumpAndSettle();
      expect(tester.widget<TextField>(consulta).controller!.text, isEmpty);
      expect(find.text('3 de 3 fichas'), findsOneWidget);
    },
  );

  testWidgets('La carga fallida permite reintentar y ver el inventario vacío', (
    tester,
  ) async {
    await tester.pumpWidget(
      AgroSyncApp(
        repository: _FakeAgroRepository(fallosDeCarga: 1, vacio: true),
        usuarioInicial: AutenticacionLocalService.adminDemo,
      ),
    );
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.text('Inventario no disponible'), findsOneWidget);
    await tester.tap(find.text('Reintentar'));
    await tester.pumpAndSettle();
    expect(find.text('0 de 0 fichas'), findsOneWidget);
    expect(find.text('0.0 kg'), findsOneWidget);
    final inventario = find
        .descendant(
          of: find.byType(CustomScrollView),
          matching: find.byType(Scrollable),
        )
        .first;
    await tester.scrollUntilVisible(
      find.text('Todavía no hay bovinos').hitTestable(),
      160,
      scrollable: inventario,
    );
    expect(find.text('Todavía no hay bovinos'), findsOneWidget);
  });

  testWidgets(
    'Módulo Active Recall: exige recuerdo del usuario, compara y autoevalúa (Olvidado / Fácil)',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(430, 932);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final repository = _FakeAgroRepository();
      await tester.pumpWidget(
      AgroSyncApp(
        repository: repository,
        usuarioInicial: AutenticacionLocalService.adminDemo,
      ),
    );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('tab_active_recall')));
      await tester.pumpAndSettle();

      // Estado oculto: protocolo oficial no visible y botón deshabilitado sin texto
      expect(find.byKey(const Key('caja_protocolo_oficial')), findsNothing);
      final botonComparar = tester.widget<FilledButton>(
        find.byKey(const Key('btn_comparar_protocolo')),
      );
      expect(botonComparar.onPressed, isNull);

      // Operario escribe su recuerdo
      await tester.enterText(
        find.byKey(const Key('campo_recuerdo_usuario')),
        'Entre 2 y 8 grados sin congelar',
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('btn_comparar_protocolo')));
      await tester.pumpAndSettle();

      // Se muestran comparación y botones Olvidado / Bien / Fácil
      expect(find.byKey(const Key('caja_recuerdo_usuario')), findsOneWidget);
      expect(find.byKey(const Key('caja_protocolo_oficial')), findsOneWidget);
      expect(find.byKey(const Key('btn_recall_olvidado')), findsOneWidget);
      expect(find.byKey(const Key('btn_recall_bien')), findsOneWidget);
      expect(find.byKey(const Key('btn_recall_facil')), findsOneWidget);

      // Autoevaluación "Olvidado" -> no suma a dominados
      await tester.tap(find.byKey(const Key('btn_recall_olvidado')));
      await tester.pumpAndSettle();
      expect(find.text('Dominados: 0/6'), findsOneWidget);

      // Siguiente protocolo -> escribe recuerdo y marca "Fácil"
      await tester.enterText(
        find.byKey(const Key('campo_recuerdo_usuario')),
        'Aislar animal y avisar al SENASAG',
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('btn_comparar_protocolo')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('btn_recall_facil')));
      await tester.pumpAndSettle();

      expect(find.text('Dominados: 1/6'), findsOneWidget);
    },
  );
}
