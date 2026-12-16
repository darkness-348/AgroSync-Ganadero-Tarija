import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../bloc/agro_bloc.dart';
import '../bloc/agro_event.dart';
import '../bloc/agro_state.dart';
import 'active_recall_screen.dart';
import 'animales_screen.dart';
import 'concurrencia_errores_screen.dart';

/// Contenedor principal con navegación adaptativa entre Hato (BD Local CRUD) y Protocolos (Active Recall).
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _indiceTab = 0;

  @override
  Widget build(BuildContext context) {
    final escritorio = MediaQuery.sizeOf(context).width >= 1000;
    final esquema = Theme.of(context).colorScheme;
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
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
          ),
          actions: [
            if (_indiceTab == 0)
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
          ],
        ),
        body: SafeArea(
          child: Row(
            children: [
              if (escritorio) ...[
                NavigationRail(
                  selectedIndex: _indiceTab,
                  labelType: NavigationRailLabelType.all,
                  onDestinationSelected: (indice) =>
                      setState(() => _indiceTab = indice),
                  destinations: const [
                    NavigationRailDestination(
                      icon: Icon(Icons.agriculture_outlined),
                      selectedIcon: Icon(Icons.agriculture_rounded),
                      label: Text('Hato'),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.psychology_alt_outlined),
                      selectedIcon: Icon(Icons.psychology_alt_rounded),
                      label: Text('Active Recall'),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.speed_outlined),
                      selectedIcon: Icon(Icons.speed_rounded),
                      label: Text('Concurrencia'),
                    ),
                  ],
                ),
                const VerticalDivider(width: 1),
              ],
              Expanded(
                child: IndexedStack(
                  index: _indiceTab,
                  children: const [
                    AnimalesScreen(),
                    ActiveRecallScreen(),
                    ConcurrenciaErroresScreen(),
                  ],
                ),
              ),
            ],
          ),
        ),
        bottomNavigationBar: escritorio
            ? null
            : NavigationBar(
                selectedIndex: _indiceTab,
                onDestinationSelected: (indice) =>
                    setState(() => _indiceTab = indice),
                destinations: const [
                  NavigationDestination(
                    key: Key('tab_hato_crud'),
                    icon: Icon(Icons.agriculture_outlined),
                    selectedIcon: Icon(Icons.agriculture_rounded),
                    label: 'Hato',
                  ),
                  NavigationDestination(
                    key: Key('tab_active_recall'),
                    icon: Icon(Icons.psychology_alt_outlined),
                    selectedIcon: Icon(Icons.psychology_alt_rounded),
                    label: 'Active Recall',
                  ),
                  NavigationDestination(
                    key: Key('tab_concurrencia'),
                    icon: Icon(Icons.speed_outlined),
                    selectedIcon: Icon(Icons.speed_rounded),
                    label: 'Concurrencia',
                  ),
                ],
              ),
      ),
    );
  }
}
