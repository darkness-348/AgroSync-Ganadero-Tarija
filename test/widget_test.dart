import 'package:agrosync_ganadero_tarija/data/agro_repository.dart';
import 'package:agrosync_ganadero_tarija/main.dart';
import 'package:agrosync_ganadero_tarija/models/animal.dart';
import 'package:agrosync_ganadero_tarija/models/hato.dart';
import 'package:agrosync_ganadero_tarija/models/predio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Doble de prueba en memoria que implementa AgroRepository para pruebas de UI/UDF
/// deterministas dentro de FakeAsync (la persistencia real en SQLite se valida en sqlite_crud_test.dart).
class _FakeAgroRepository implements AgroRepository {
  final List<Predio> _predios = DatosSemillaAgroSync.prediosIniciales();
  final List<Hato> _hatos = DatosSemillaAgroSync.hatosIniciales();
  final List<Animal> _animales = DatosSemillaAgroSync.animalesIniciales();

  @override
  Future<void> inicializar() async {}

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

  @override
  Future<void> cerrar() async {}
}

void main() {
  testWidgets(
    'UDF + CRUD completo (Create con validación, Read/Search, Update y Delete confirmado)',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(430, 932);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final repository = _FakeAgroRepository();
      await tester.pumpWidget(AgroSyncApp(repository: repository));
      await tester.pumpAndSettle();

      // READ inicial
      expect(find.text('Caravana TJ-001'), findsOneWidget);
      expect(find.text('Caravana TJ-002'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Caravana TJ-003'),
        200,
        scrollable: find.descendant(
          of: find.byType(ListView),
          matching: find.byType(Scrollable),
        ),
      );
      expect(find.text('Caravana TJ-003'), findsOneWidget);

      // CREATE con validación de campos vacíos
      await tester.tap(find.byKey(const Key('fab_nuevo_animal')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('btn_guardar_animal')));
      await tester.pumpAndSettle();
      expect(find.text('La caravana es obligatoria.'), findsOneWidget);
      expect(find.text('La raza es obligatoria.'), findsOneWidget);

      await tester.enterText(find.byKey(const Key('campo_caravana')), 'TJ-010');
      await tester.enterText(find.byKey(const Key('campo_raza')), 'Hereford');
      await tester.enterText(find.byKey(const Key('campo_peso')), '395.0');
      await tester.tap(find.byKey(const Key('btn_guardar_animal')));
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.text('Caravana TJ-010'),
        -200,
        scrollable: find.descendant(
          of: find.byType(ListView),
          matching: find.byType(Scrollable),
        ),
      );
      expect(find.text('Caravana TJ-010'), findsOneWidget);

      // UPDATE sobre TJ-010
      await tester.tap(find.byKey(const Key('btn_editar_TJ-010')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('campo_peso')), '420.5');
      await tester.tap(find.byKey(const Key('btn_guardar_animal')));
      await tester.pumpAndSettle();

      expect(find.textContaining('420.5 kg'), findsOneWidget);

      // Búsqueda + filtro
      await tester.enterText(
        find.byKey(const Key('campo_busqueda_animales')),
        'Hereford',
      );
      await tester.pumpAndSettle();
      expect(find.text('Caravana TJ-010'), findsOneWidget);
      expect(find.text('Caravana TJ-001'), findsNothing);

      // DELETE con confirmación
      await tester.tap(find.byKey(const Key('btn_eliminar_TJ-010')));
      await tester.pumpAndSettle();
      expect(find.text('Confirmar eliminación'), findsOneWidget);
      await tester.tap(find.byKey(const Key('btn_confirmar_eliminar')));
      await tester.pumpAndSettle();

      expect(find.text('Caravana TJ-010'), findsNothing);
    },
  );

  testWidgets(
    'Módulo Active Recall: exige recuerdo del usuario, compara y autoevalúa (Olvidado / Fácil)',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(430, 932);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final repository = _FakeAgroRepository();
      await tester.pumpWidget(AgroSyncApp(repository: repository));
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
