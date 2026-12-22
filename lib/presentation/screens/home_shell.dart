import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/services/autenticacion_local_service.dart';
import '../../domain/entities/usuario_sesion.dart';
import '../bloc/agro_bloc.dart';
import '../bloc/agro_event.dart';
import '../bloc/agro_state.dart';
import 'active_recall_screen.dart';
import 'animales_screen.dart';
import 'concurrencia_errores_screen.dart';
import 'dashboard_reportes_screen.dart';

/// Contenedor principal con navegación adaptativa (móvil/tablet/web) y control de roles.
class HomeShell extends StatefulWidget {
  const HomeShell({
    super.key,
    this.usuario = AutenticacionLocalService.adminDemo,
    this.onCerrarSesion,
  });

  final UsuarioSesion usuario;
  final VoidCallback? onCerrarSesion;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _indiceTab = 0;

  @override
  void didUpdateWidget(covariant HomeShell oldWidget) {
    super.didUpdateWidget(oldWidget);
    final maxTabs = widget.usuario.puedeAccederConcurrenciaAdmin ? 4 : 3;
    if (_indiceTab >= maxTabs) {
      _indiceTab = 0;
    }
  }

  @override
  Widget build(BuildContext context) {
    final escritorio = MediaQuery.sizeOf(context).width >= 1000;
    final esquema = Theme.of(context).colorScheme;
    final esAdmin = widget.usuario.esAdministrador;

    final pantallas = <Widget>[
      AnimalesScreen(
        puedeEliminar: widget.usuario.puedeEliminar,
        puedeExportar: widget.usuario.puedeExportarReportes,
      ),
      DashboardReportesScreen(usuario: widget.usuario),
      const ActiveRecallScreen(),
      if (esAdmin) const ConcurrenciaErroresScreen(),
    ];

    final indiceSeguro = _indiceTab.clamp(0, pantallas.length - 1);

    return BlocListener<AgroBloc, AgroState>(
      listenWhen: (anterior, actual) =>
          (actual.mensajeError != null &&
              actual.mensajeError != anterior.mensajeError) ||
          (actual.mensajeExito != null &&
              actual.mensajeExito != anterior.mensajeExito),
      listener: (context, state) {
        final mensaje = state.mensajeError ?? state.mensajeExito;
        if (mensaje == null) return;

        final esError = state.mensajeError != null;
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Row(
                children: [
                  Icon(
                    esError ? Icons.error_outline : Icons.check_circle_outline,
                    color: esError ? esquema.onError : esquema.onPrimary,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      mensaje,
                      style: TextStyle(
                        color: esError ? esquema.onError : esquema.onPrimary,
                      ),
                    ),
                  ),
                ],
              ),
              backgroundColor: esError ? esquema.error : esquema.primary,
              behavior: SnackBarBehavior.floating,
            ),
          );
        context.read<AgroBloc>().add(const LimpiarMensajeEvent());
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text(
            'AgroSync Ganadero Tarija',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
          ),
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 4),
              child: Chip(
                key: const Key('chip_rol_activo'),
                visualDensity: VisualDensity.compact,
                avatar: Icon(
                  esAdmin
                      ? Icons.admin_panel_settings_outlined
                      : Icons.badge_outlined,
                  size: 16,
                ),
                label: Text(
                  esAdmin ? 'Admin' : 'Operario',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            if (indiceSeguro == 0)
              BlocBuilder<AgroBloc, AgroState>(
                builder: (context, state) => IconButton(
                  key: const Key('btn_simular_sync'),
                  tooltip: 'Sincronizar PUSH/PULL con Web API (.NET)',
                  onPressed:
                      state.cargando ||
                          state.operacionEnCurso ||
                          state.errorCarga != null
                      ? null
                      : () => context.read<AgroBloc>().add(
                          const SincronizarConServidorEvent(),
                        ),
                  icon: const Icon(Icons.cloud_sync_outlined),
                ),
              ),
            if (widget.onCerrarSesion != null)
              IconButton(
                key: const Key('btn_cerrar_sesion'),
                tooltip: 'Cerrar sesión / Cambiar rol',
                onPressed: widget.onCerrarSesion,
                icon: const Icon(Icons.logout_rounded),
              ),
          ],
        ),
        body: SafeArea(
          child: Row(
            children: [
              if (escritorio) ...[
                NavigationRail(
                  selectedIndex: indiceSeguro,
                  labelType: NavigationRailLabelType.all,
                  onDestinationSelected: (indice) =>
                      setState(() => _indiceTab = indice),
                  destinations: [
                    const NavigationRailDestination(
                      icon: Icon(Icons.agriculture_outlined),
                      selectedIcon: Icon(Icons.agriculture_rounded),
                      label: Text('Hato'),
                    ),
                    const NavigationRailDestination(
                      icon: Icon(Icons.bar_chart_outlined),
                      selectedIcon: Icon(Icons.bar_chart_rounded),
                      label: Text('Dashboard'),
                    ),
                    const NavigationRailDestination(
                      icon: Icon(Icons.psychology_alt_outlined),
                      selectedIcon: Icon(Icons.psychology_alt_rounded),
                      label: Text('Active Recall'),
                    ),
                    if (esAdmin)
                      const NavigationRailDestination(
                        icon: Icon(Icons.speed_outlined),
                        selectedIcon: Icon(Icons.speed_rounded),
                        label: Text('Concurrencia'),
                      ),
                  ],
                ),
                const VerticalDivider(width: 1),
              ],
              Expanded(
                child: IndexedStack(index: indiceSeguro, children: pantallas),
              ),
            ],
          ),
        ),
        bottomNavigationBar: escritorio
            ? null
            : NavigationBar(
                selectedIndex: indiceSeguro,
                onDestinationSelected: (indice) =>
                    setState(() => _indiceTab = indice),
                destinations: [
                  const NavigationDestination(
                    key: Key('tab_hato_crud'),
                    icon: Icon(Icons.agriculture_outlined),
                    selectedIcon: Icon(Icons.agriculture_rounded),
                    label: 'Hato',
                  ),
                  const NavigationDestination(
                    key: Key('tab_dashboard'),
                    icon: Icon(Icons.bar_chart_outlined),
                    selectedIcon: Icon(Icons.bar_chart_rounded),
                    label: 'Dashboard',
                  ),
                  const NavigationDestination(
                    key: Key('tab_active_recall'),
                    icon: Icon(Icons.psychology_alt_outlined),
                    selectedIcon: Icon(Icons.psychology_alt_rounded),
                    label: 'Recall',
                  ),
                  if (esAdmin)
                    const NavigationDestination(
                      key: Key('tab_concurrencia'),
                      icon: Icon(Icons.speed_outlined),
                      selectedIcon: Icon(Icons.speed_rounded),
                      label: 'Sync/Lab',
                    ),
                ],
              ),
      ),
    );
  }
}
