import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../bloc/agro_bloc.dart';
import '../bloc/agro_event.dart';
import '../bloc/agro_state.dart';
import '../models/animal.dart';
import '../widgets/animal_card.dart';
import '../widgets/animal_form_dialog.dart';

/// Pantalla CRUD del Hato construida con UI Declarativa (UI = f(AgroState)) y UDF estricto.
/// Nunca toca la BD directamente: solo despacha eventos hacia AgroBloc.
class AnimalesScreen extends StatelessWidget {
  const AnimalesScreen({super.key});

  Future<void> _abrirFormulario(
    BuildContext context,
    AgroState state, {
    Animal? existente,
  }) async {
    if (state.hatos.isEmpty) return;

    final resultado = await showDialog<Animal>(
      context: context,
      builder: (_) => AnimalFormDialog(
        hatos: state.hatos,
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
          '¿Seguro que deseas eliminar la ficha de la caravana "${animal.numeroCaravana}" (${animal.raza}) de la base de datos local?',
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

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AgroBloc, AgroState>(
      builder: (context, state) {
        return Stack(
          children: [
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 720),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 84),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _ResumenKpiHato(state: state),
                      const SizedBox(height: 12),
                      TextField(
                        key: const Key('campo_busqueda_animales'),
                        decoration: const InputDecoration(
                          hintText: 'Buscar por caravana o raza (ej. TJ-001, Nelore)',
                          prefixIcon: Icon(Icons.search_rounded),
                          border: OutlineInputBorder(),
                          isDense: true,
                        ),
                        onChanged: (valor) {
                          context
                              .read<AgroBloc>()
                              .add(BuscarAnimalesEvent(valor));
                        },
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        children: [
                          ChoiceChip(
                            key: const Key('chip_sync_todos'),
                            label: const Text('Todos'),
                            selected: state.filtroEstadoSync == null,
                            onSelected: (_) => context
                                .read<AgroBloc>()
                                .add(const FiltrarEstadoSyncEvent(null)),
                          ),
                          ChoiceChip(
                            key: const Key('chip_sync_pendiente'),
                            label: const Text('PENDIENTE'),
                            selected: state.filtroEstadoSync == 'PENDIENTE',
                            onSelected: (_) => context
                                .read<AgroBloc>()
                                .add(const FiltrarEstadoSyncEvent('PENDIENTE')),
                          ),
                          ChoiceChip(
                            key: const Key('chip_sync_sincronizado'),
                            label: const Text('SINCRONIZADO'),
                            selected: state.filtroEstadoSync == 'SINCRONIZADO',
                            onSelected: (_) => context.read<AgroBloc>().add(
                                  const FiltrarEstadoSyncEvent('SINCRONIZADO'),
                                ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Expanded(
                        child: state.cargando
                            ? const Center(child: CircularProgressIndicator())
                            : state.animales.isEmpty
                                ? Center(
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          Icons.inventory_2_outlined,
                                          size: 48,
                                          color: Theme.of(context)
                                              .colorScheme
                                              .onSurfaceVariant,
                                        ),
                                        const SizedBox(height: 8),
                                        const Text(
                                          'No se encontraron animales con los criterios actuales.',
                                          textAlign: TextAlign.center,
                                        ),
                                      ],
                                    ),
                                  )
                                : ListView.builder(
                                    itemCount: state.animales.length,
                                    itemBuilder: (context, index) {
                                      final animal = state.animales[index];
                                      final hato =
                                          state.hatoPorId(animal.idHatoFK);
                                      final predio = hato != null
                                          ? state.predioPorId(hato.idPredioFK)
                                          : null;

                                      return AnimalCard(
                                        animal: animal,
                                        hato: hato,
                                        predio: predio,
                                        onEditar: () => _abrirFormulario(
                                          context,
                                          state,
                                          existente: animal,
                                        ),
                                        onEliminar: () => _confirmarEliminacion(
                                          context,
                                          animal,
                                        ),
                                      );
                                    },
                                  ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              right: 16,
              bottom: 16,
              child: FloatingActionButton.extended(
                key: const Key('fab_nuevo_animal'),
                onPressed: () => _abrirFormulario(context, state),
                icon: const Icon(Icons.add_rounded),
                label: const Text('Nuevo animal'),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _ResumenKpiHato extends StatelessWidget {
  const _ResumenKpiHato({required this.state});

  final AgroState state;

  @override
  Widget build(BuildContext context) {
    final esquema = Theme.of(context).colorScheme;
    return Row(
      children: [
        Expanded(
          child: _KpiBox(
            etiqueta: 'Cabezas',
            valor: '${state.animales.length}',
            color: esquema.primary,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _KpiBox(
            etiqueta: 'Pendientes',
            valor: '${state.totalPendientes}',
            color: const Color(0xFFB45309),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _KpiBox(
            etiqueta: 'Peso total',
            valor: '${state.pesoTotalKg.toStringAsFixed(0)} kg',
            color: const Color(0xFF15803D),
          ),
        ),
      ],
    );
  }
}

class _KpiBox extends StatelessWidget {
  const _KpiBox({
    required this.etiqueta,
    required this.valor,
    required this.color,
  });

  final String etiqueta;
  final String valor;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.09),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Column(
        children: [
          Text(
            valor,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: color,
                ),
          ),
          Text(
            etiqueta,
            style: Theme.of(context).textTheme.labelSmall,
          ),
        ],
      ),
    );
  }
}
