import 'dart:async';

import 'package:agrosync_ganadero_tarija/data/datasources/datos_semilla_agrosync.dart';
import 'package:agrosync_ganadero_tarija/domain/entities/animal.dart';
import 'package:agrosync_ganadero_tarija/domain/entities/hato.dart';
import 'package:agrosync_ganadero_tarija/domain/entities/predio.dart';
import 'package:agrosync_ganadero_tarija/domain/entities/registro_peso.dart';
import 'package:agrosync_ganadero_tarija/domain/repositories/agro_repository.dart';
import 'package:agrosync_ganadero_tarija/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

class _MemRepo implements AgroRepository {
  final _animales = List<Animal>.from(DatosSemillaAgroSync.animalesIniciales());
  final _hatos = List<Hato>.from(DatosSemillaAgroSync.hatosIniciales());
  final _predios = List<Predio>.from(DatosSemillaAgroSync.prediosIniciales());
  final _ctrl = StreamController<List<Animal>>.broadcast();

  @override
  Future<void> inicializar() async {}
  @override
  Future<List<Predio>> obtenerPredios() async => _predios;
  @override
  Future<List<Hato>> obtenerHatos() async => _hatos;
  @override
  Future<List<Animal>> obtenerAnimales({
    String? consulta,
    String? estadoSync,
  }) async => List.unmodifiable(_animales);
  @override
  Future<Animal> crearAnimal(Animal animal) async => animal;
  @override
  Future<Animal> actualizarAnimal(Animal animal) async => animal;
  @override
  Future<void> eliminarAnimal(String idAnimal) async {}
  @override
  Future<int> sincronizarPendientes() async => 0;
  @override
  Stream<List<Animal>> observarAnimales() => _ctrl.stream;
  @override
  Future<int> crearAnimalesEnLote(List<Animal> animales) async =>
      animales.length;
  @override
  Future<List<Animal>> obtenerPendientesSync() async => [];
  @override
  Future<void> confirmarPushExitoso(List<Animal> confirmados) async {}
  @override
  Future<int> aplicarCambiosPull(List<Animal> remotos) async => 0;
  @override
  Future<int> obtenerLastSyncMs() async => 0;
  @override
  Future<void> guardarLastSyncMs(int epochMs) async {}
  @override
  Future<List<RegistroPeso>> obtenerHistorialPeso(String idAnimalFK) async =>
      [];
  @override
  Future<RegistroPeso> agregarRegistroPeso(RegistroPeso registro) async =>
      registro;
  @override
  Future<void> eliminarRegistroPeso(String idRegistro) async {}
  @override
  Future<void> cerrar() async => _ctrl.close();
}

void main() {
  testWidgets(
    'Login valida credenciales, restringe rol Operario y habilita Dashboard/Exportador PDF-CSV en Admin',
    (tester) async {
      tester.view.physicalSize = const Size(430, 932);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(AgroSyncApp(repository: _MemRepo()));
      await tester.pumpAndSettle();

      // 1. Credenciales inválidas muestran alerta sin entrar
      await tester.enterText(
        find.byKey(const Key('campo_login_correo')),
        'intruso@correo.com',
      );
      await tester.enterText(
        find.byKey(const Key('campo_login_password')),
        'malpass',
      );
      await tester.tap(find.byKey(const Key('btn_iniciar_sesion')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('banner_error_login')), findsOneWidget);

      // 2. Ingreso como Operario -> Eliminar y Exportar bloqueados, sin Sync/Lab
      await tester.enterText(
        find.byKey(const Key('campo_login_correo')),
        'operario@agrosync.bo',
      );
      await tester.enterText(
        find.byKey(const Key('campo_login_password')),
        'campo123',
      );
      await tester.tap(find.byKey(const Key('btn_iniciar_sesion')));
      await tester.pumpAndSettle();

      expect(find.text('Operario'), findsOneWidget);
      expect(find.byKey(const Key('tab_concurrencia')), findsNothing);
      final btnEliminarOp = tester.widget<TextButton>(
        find.byKey(const Key('btn_eliminar_TJ-001')),
      );
      expect(btnEliminarOp.onPressed, isNull);
      final btnExportHatoOp = tester.widget<PopupMenuButton<String>>(
        find.byKey(const Key('btn_exportar')),
      );
      expect(btnExportHatoOp.enabled, isFalse);

      await tester.tap(find.byKey(const Key('tab_dashboard')));
      await tester.pumpAndSettle();
      await tester.drag(find.byType(ListView).first, const Offset(0, -500));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const Key('aviso_rol_restringido_reportes')),
        findsOneWidget,
      );

      // 3. Cerrar sesión e ingresar como Administrador -> acceso total + Exportador PDF/CSV
      await tester.tap(find.byKey(const Key('btn_cerrar_sesion')));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('campo_login_correo')),
        'admin@agrosync.bo',
      );
      await tester.enterText(
        find.byKey(const Key('campo_login_password')),
        'admin123',
      );
      await tester.tap(find.byKey(const Key('btn_iniciar_sesion')));
      await tester.pumpAndSettle();

      expect(find.text('Admin'), findsOneWidget);
      expect(find.byKey(const Key('tab_concurrencia')), findsOneWidget);
      final btnExportHatoAdmin = tester.widget<PopupMenuButton<String>>(
        find.byKey(const Key('btn_exportar')),
      );
      expect(btnExportHatoAdmin.enabled, isTrue);

      await tester.tap(find.byKey(const Key('tab_dashboard')));
      await tester.pumpAndSettle();
      await tester.drag(find.byType(ListView).first, const Offset(0, -500));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('btn_exportar_pdf')), findsOneWidget);
      expect(find.byKey(const Key('btn_exportar_excel')), findsOneWidget);
    },
  );
}
