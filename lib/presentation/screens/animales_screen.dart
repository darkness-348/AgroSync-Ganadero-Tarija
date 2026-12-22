import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/export/exportador_animales.dart';
import '../../domain/entities/animal.dart';
import '../bloc/agro_bloc.dart';
import '../bloc/agro_event.dart';
import '../bloc/agro_state.dart';
import '../widgets/animal_card.dart';
import '../widgets/animal_form_dialog.dart';
import 'historial_peso_screen.dart';

/// Pantalla CRUD del Hato construida con UI Declarativa (UI = f(AgroState)) y UDF estricto.
/// Nunca toca la BD directamente: solo despacha eventos hacia AgroBloc.
class AnimalesScreen extends StatefulWidget {
  const AnimalesScreen({
    super.key,
    this.puedeEliminar = true,
    this.puedeExportar = true,
  });

  final bool puedeEliminar;
  final bool puedeExportar;

  @override
  State<AnimalesScreen> createState() => _AnimalesScreenState();
}

class _AnimalesScreenState extends State<AnimalesScreen> {
  late final _busqueda = TextEditingController(
    text: context.read<AgroBloc>().state.consultaBusqueda,
  );

  @override
  void dispose() {
    _busqueda.dispose();
    super.dispose();
  }

  void _limpiarBusqueda() {
    _busqueda.clear();
    context.read<AgroBloc>().add(const BuscarAnimalesEvent(''));
  }

  Future<void> _abrirFormulario(
    BuildContext context,
    AgroState state, {
    Animal? existente,
  }) async {
    if (state.hatos.isEmpty || state.operacionEnCurso) return;

    final resultado = await showDialog<Animal>(
      context: context,
      builder: (_) => AnimalFormDialog(
        hatos: state.hatos,
        animales: state.animales,
        animalExistente: existente,
      ),
    );

    if (resultado == null || !context.mounted) return;

    if (existente == null) {
      context.read<AgroBloc>().add(AgregarAnimalEvent(resultado));
    } else {
      context.read<AgroBloc>().add(EditarAnimalEvent(resultado));
    }
  }

  Future<void> _confirmarEliminacion(
    BuildContext context,
    Animal animal,
  ) async {
    final confirmado = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Confirmar eliminación'),
        content: Text(
          '¿Seguro que deseas eliminar la ficha de la caravana "${animal.numeroCaravana}" (${animal.raza}) del inventario local?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            key: const Key('btn_confirmar_eliminar'),
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFB91C1C),
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    if (confirmado == true && context.mounted) {
      context.read<AgroBloc>().add(EliminarAnimalEvent(animal.idAnimal));
    }
  }

  Future<void> _exportar(
    BuildContext context,
    AgroState state,
    String formato,
  ) async {
    final mensajeria = ScaffoldMessenger.of(context);
    String nombreHato(Animal animal) =>
        state.hatoPorId(animal.idHatoFK)?.nombre ?? 'Sin asignar';

    try {
      if (formato == 'pdf') {
        await ExportadorAnimales.exportarPdf(
          state.animalesVisibles,
          nombreHato,
        );
      } else {
        await ExportadorAnimales.exportarCsv(
          state.animalesVisibles,
          nombreHato,
        );
      }
    } catch (error) {
      mensajeria.showSnackBar(
        SnackBar(content: Text('No se pudo exportar: $error')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AgroBloc, AgroState>(
      builder: (context, state) {
        final bloc = context.read<AgroBloc>();
        final esquema = Theme.of(context).colorScheme;
        final tema = Theme.of(context).textTheme;
        final visibles = state.animalesVisibles;
        final cargado = !state.cargando && state.errorCarga == null;
        final conFiltros =
            state.consultaBusqueda.trim().isNotEmpty ||
            state.filtroEstadoSync != null;

        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1240),
            child: LayoutBuilder(
              builder: (context, espacio) {
                final ancho = espacio.maxWidth >= 760;
                final margen = ancho ? 28.0 : 16.0;
                return CustomScrollView(
                  slivers: [
                    SliverPadding(
                      padding: EdgeInsets.fromLTRB(margen, margen, margen, 12),
                      sliver: SliverToBoxAdapter(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Container(
                              padding: EdgeInsets.all(ancho ? 26 : 18),
                              decoration: BoxDecoration(
                                color: esquema.primary,
                                borderRadius: BorderRadius.circular(22),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Icon(
                                    Icons.agriculture_rounded,
                                    color: esquema.onPrimary,
                                    size: 32,
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'Inventario bovino',
                                    style: tema.headlineMedium?.copyWith(
                                      fontWeight: FontWeight.w800,
                                      color: esquema.onPrimary,
                                    ),
                                  ),
                                  if (cargado) ...[
                                    const SizedBox(height: 16),
                                    _Indicadores(state: state),
                                  ],
                                ],
                              ),
                            ),
                            const SizedBox(height: 16),
                            if (cargado) ...[
                              Wrap(
                                alignment: WrapAlignment.spaceBetween,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                spacing: 12,
                                runSpacing: 8,
                                children: [
                                  Text(
                                    'Fichas del ganado',
                                    style: tema.titleLarge?.copyWith(
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 8,
                                    crossAxisAlignment:
                                        WrapCrossAlignment.center,
                                    children: [
                                      PopupMenuButton<String>(
                                        key: const Key('btn_exportar'),
                                        enabled:
                                            visibles.isNotEmpty &&
                                            widget.puedeExportar,
                                        tooltip: widget.puedeExportar
                                            ? 'Exportar inventario'
                                            : 'Solo Administrador puede exportar',
                                        onSelected: (formato) =>
                                            _exportar(context, state, formato),
                                        itemBuilder: (context) => [
                                          PopupMenuItem(
                                            value: 'pdf',
                                            child: Text('Exportar a PDF'),
                                          ),
                                          PopupMenuItem(
                                            value: 'csv',
                                            child: Text(
                                              'Exportar a CSV (Excel)',
                                            ),
                                          ),
                                        ],
                                        child: IgnorePointer(
                                          child: OutlinedButton.icon(
                                            onPressed: null,
                                            icon: const Icon(
                                              Icons.ios_share_outlined,
                                            ),
                                            label: const Text('Exportar'),
                                          ),
                                        ),
                                      ),
                                      FilledButton.icon(
                                        key: const Key('fab_nuevo_animal'),
                                        onPressed:
                                            state.hatos.isEmpty ||
                                                state.operacionEnCurso
                                            ? null
                                            : () => _abrirFormulario(
                                                context,
                                                state,
                                              ),
                                        icon: const Icon(Icons.add),
                                        label: const Text('Nuevo animal'),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              if (state.hatos.isEmpty)
                                const Padding(
                                  padding: EdgeInsets.symmetric(vertical: 8),
                                  child: Text(
                                    'Se requiere un hato para registrar bovinos.',
                                  ),
                                ),
                              const SizedBox(height: 10),
                              TextField(
                                key: const Key('campo_busqueda_animales'),
                                controller: _busqueda,
                                decoration: InputDecoration(
                                  labelText: 'Buscar por caravana o raza',
                                  prefixIcon: const Icon(Icons.search),
                                  suffixIcon: state.consultaBusqueda.isEmpty
                                      ? null
                                      : IconButton(
                                          tooltip: 'Borrar búsqueda',
                                          onPressed: _limpiarBusqueda,
                                          icon: const Icon(Icons.close),
                                        ),
                                ),
                                onChanged: (valor) =>
                                    bloc.add(BuscarAnimalesEvent(valor)),
                              ),
                              const SizedBox(height: 8),
                              Wrap(
                                spacing: 8,
                                runSpacing: 4,
                                children: [
                                  for (final (clave, etiqueta, filtro)
                                      in const [
                                        ('todos', 'Todos', null),
                                        (
                                          'pendiente',
                                          'Pendientes',
                                          'PENDIENTE',
                                        ),
                                        (
                                          'sincronizado',
                                          'Sincronizados',
                                          'SINCRONIZADO',
                                        ),
                                      ])
                                    ChoiceChip(
                                      key: Key('chip_sync_$clave'),
                                      label: Text(etiqueta),
                                      selected:
                                          state.filtroEstadoSync == filtro,
                                      onSelected: (_) => bloc.add(
                                        FiltrarEstadoSyncEvent(filtro),
                                      ),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(
                                '${visibles.length} de ${state.animales.length} fichas',
                              ),
                              if (state.operacionEnCurso) ...[
                                const SizedBox(height: 8),
                                const LinearProgressIndicator(
                                  semanticsLabel: 'Actualizando inventario',
                                ),
                              ],
                              if (state.errorSincronizacion != null) ...[
                                const SizedBox(height: 8),
                                Card(
                                  color: esquema.errorContainer,
                                  child: Padding(
                                    padding: const EdgeInsets.all(12),
                                    child: Row(
                                      children: [
                                        Icon(
                                          Icons.wifi_off_rounded,
                                          color: esquema.onErrorContainer,
                                        ),
                                        const SizedBox(width: 10),
                                        Expanded(
                                          child: Text(
                                            state.errorSincronizacion!,
                                            style: TextStyle(
                                              color: esquema.onErrorContainer,
                                            ),
                                          ),
                                        ),
                                        TextButton(
                                          onPressed: () => bloc.add(
                                            const SincronizarConServidorEvent(),
                                          ),
                                          child: const Text('Reintentar'),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ],
                        ),
                      ),
                    ),
                    if (!cargado || visibles.isEmpty)
                      SliverPadding(
                        padding: EdgeInsets.symmetric(horizontal: margen),
                        sliver: SliverToBoxAdapter(
                          child: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 180),
                            child: state.cargando
                                ? const _PanelEstado(
                                    key: ValueKey('carga'),
                                    titulo: 'Cargando inventario',
                                    simbolo: CircularProgressIndicator(
                                      semanticsLabel: 'Cargando inventario',
                                    ),
                                  )
                                : state.errorCarga != null
                                ? _PanelEstado(
                                    key: const ValueKey('error'),
                                    titulo: 'Inventario no disponible',
                                    mensaje: state.errorCarga,
                                    simbolo: Icon(
                                      Icons.error_outline,
                                      size: 32,
                                      color: esquema.error,
                                    ),
                                    accion: OutlinedButton.icon(
                                      onPressed: () => bloc.add(
                                        const CargarDatosInicialesEvent(),
                                      ),
                                      icon: const Icon(Icons.refresh),
                                      label: const Text('Reintentar'),
                                    ),
                                  )
                                : _PanelEstado(
                                    key: ValueKey(conFiltros),
                                    titulo: conFiltros
                                        ? 'Sin coincidencias'
                                        : 'Todavía no hay bovinos',
                                    mensaje: conFiltros
                                        ? 'Prueba otra caravana, raza o estado de sincronización.'
                                        : 'Registra una ficha para comenzar el inventario.',
                                    simbolo: const Icon(
                                      Icons.inventory_2_outlined,
                                      size: 32,
                                    ),
                                    accion: conFiltros
                                        ? OutlinedButton(
                                            onPressed: () {
                                              _limpiarBusqueda();
                                              bloc.add(
                                                const FiltrarEstadoSyncEvent(
                                                  null,
                                                ),
                                              );
                                            },
                                            child: const Text(
                                              'Limpiar filtros',
                                            ),
                                          )
                                        : null,
                                  ),
                          ),
                        ),
                      )
                    else
                      SliverPadding(
                        padding: EdgeInsets.fromLTRB(margen, 0, margen, margen),
                        sliver: SliverList.builder(
                          itemCount: ancho
                              ? (visibles.length + 1) ~/ 2
                              : visibles.length,
                          itemBuilder: (context, fila) {
                            final indice = ancho ? fila * 2 : fila;
                            Widget ficha(Animal animal) {
                              final hato = state.hatoPorId(animal.idHatoFK);
                              return AnimalCard(
                                key: ValueKey(animal.idAnimal),
                                animal: animal,
                                hato: hato,
                                predio: hato == null
                                    ? null
                                    : state.predioPorId(hato.idPredioFK),
                                onEditar:
                                    state.operacionEnCurso ||
                                        state.hatos.isEmpty
                                    ? null
                                    : () => _abrirFormulario(
                                        context,
                                        state,
                                        existente: animal,
                                      ),
                                onEliminar:
                                    state.operacionEnCurso ||
                                        !widget.puedeEliminar
                                    ? null
                                    : () => _confirmarEliminacion(
                                        context,
                                        animal,
                                      ),
                                onVerHistorialPeso: () => Navigator.of(
                                  context,
                                ).push(
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        HistorialPesoScreen(animal: animal),
                                  ),
                                ),
                              );
                            }

                            if (!ancho) return ficha(visibles[indice]);
                            return Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(child: ficha(visibles[indice])),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: indice + 1 < visibles.length
                                      ? ficha(visibles[indice + 1])
                                      : const SizedBox.shrink(),
                                ),
                              ],
                            );
                          },
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        );
      },
    );
  }
}

class _Indicadores extends StatelessWidget {
  const _Indicadores({required this.state});

  final AgroState state;

  @override
  Widget build(BuildContext context) {
    final tarjetas = [
      (Icons.tag, 'Bovinos registrados', '${state.animales.length}'),
      (
        Icons.scale_outlined,
        'Peso total registrado',
        '${state.pesoTotalKg.toStringAsFixed(1)} kg',
      ),
      (Icons.cloud_upload_outlined, 'Pendientes', '${state.totalPendientes}'),
      (
        Icons.cloud_done_outlined,
        'Sincronizados',
        '${state.totalSincronizados}',
      ),
    ];
    return LayoutBuilder(
      builder: (context, espacio) {
        final columnas = espacio.maxWidth >= 720
            ? 4
            : espacio.maxWidth >= 240
            ? 2
            : 1;
        final ancho = (espacio.maxWidth - 8 * (columnas - 1)) / columnas;
        return Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final (icono, etiqueta, valor) in tarjetas)
              SizedBox(
                width: ancho,
                child: _Indicador(
                  icono: icono,
                  etiqueta: etiqueta,
                  valor: valor,
                ),
              ),
          ],
        );
      },
    );
  }
}

class _Indicador extends StatelessWidget {
  const _Indicador({
    required this.icono,
    required this.etiqueta,
    required this.valor,
  });

  final IconData icono;
  final String etiqueta;
  final String valor;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: tema.colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icono, size: 18, color: tema.colorScheme.primary),
            Text(
              valor,
              style: tema.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(etiqueta, style: tema.textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}

class _PanelEstado extends StatelessWidget {
  const _PanelEstado({
    super.key,
    required this.titulo,
    required this.simbolo,
    this.mensaje,
    this.accion,
  });

  final String titulo;
  final Widget simbolo;
  final String? mensaje;
  final Widget? accion;

  @override
  Widget build(BuildContext context) {
    return Card.outlined(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            simbolo,
            const SizedBox(height: 12),
            Text(
              titulo,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            if (mensaje != null) ...[
              const SizedBox(height: 6),
              Text(mensaje!, textAlign: TextAlign.center),
            ],
            if (accion != null) ...[const SizedBox(height: 12), accion!],
          ],
        ),
      ),
    );
  }
}
