import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../bloc/agro_bloc.dart';
import '../bloc/agro_event.dart';
import '../bloc/agro_state.dart';
import 'active_recall_screen.dart';
import 'animales_screen.dart';

/// Contenedor principal con navegación entre Hato (BD Local CRUD) y Protocolos (Active Recall).
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _indiceTab = 0;

  @override
  Widget build(BuildContext context) {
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
              content: Text(mensaje),
              backgroundColor: esError ? const Color(0xFFB91C1C) : null,
              behavior: SnackBarBehavior.floating,
            ),
          );
        context.read<AgroBloc>().add(const LimpiarMensajeEvent());
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'AgroSync Ganadero Tarija',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
              ),
              Text(
                'Offline-First • SQLite + UDF + Active Recall',
                style: TextStyle(fontSize: 12),
              ),
            ],
          ),
          actions: [
            if (_indiceTab == 0)
              IconButton(
                key: const Key('btn_simular_sync'),
                tooltip: 'Sincronizar registros PENDIENTE',
                onPressed: () => context
                    .read<AgroBloc>()
                    .add(const SimularSincronizacionEvent()),
                icon: const Icon(Icons.cloud_sync_outlined),
              ),
          ],
        ),
        body: SafeArea(
          child: IndexedStack(
            index: _indiceTab,
            children: const [
              AnimalesScreen(),
              ActiveRecallScreen(),
            ],
          ),
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _indiceTab,
          onDestinationSelected: (indice) => setState(() => _indiceTab = indice),
          destinations: const [
            NavigationDestination(
              key: Key('tab_hato_crud'),
              icon: Icon(Icons.agriculture_outlined),
              selectedIcon: Icon(Icons.agriculture_rounded),
              label: 'Hato (CRUD)',
            ),
            NavigationDestination(
              key: Key('tab_active_recall'),
              icon: Icon(Icons.psychology_alt_outlined),
              selectedIcon: Icon(Icons.psychology_alt_rounded),
              label: 'Active Recall',
            ),
          ],
        ),
      ),
    );
  }
}
