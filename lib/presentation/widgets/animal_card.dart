import 'package:material_ui/material_ui.dart';

import '../../core/media/foto_animal_provider.dart';
import '../../domain/entities/animal.dart';
import '../../domain/entities/hato.dart';
import '../../domain/entities/predio.dart';

/// Tarjeta declarativa de ficha individual bovina (diseño de alto contraste para campo - RNF-01).
class AnimalCard extends StatelessWidget {
  const AnimalCard({
    super.key,
    required this.animal,
    required this.hato,
    required this.predio,
    required this.onEditar,
    required this.onEliminar,
    this.onVerHistorialPeso,
  });

  final Animal animal;
  final Hato? hato;
  final Predio? predio;
  final VoidCallback? onEditar;
  final VoidCallback? onEliminar;
  final VoidCallback? onVerHistorialPeso;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final esquema = tema.colorScheme;
    final esPendiente = animal.estadoSync == 'PENDIENTE';

    return Card.outlined(
      key: Key('animal_card_${animal.numeroCaravana}'),
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: esquema.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: esquema.primaryContainer,
                  foregroundColor: esquema.onPrimaryContainer,
                  backgroundImage: fotoAnimalProvider(animal.fotoPath),
                  child: fotoAnimalProvider(animal.fotoPath) == null
                      ? const Icon(Icons.sell_outlined, size: 20)
                      : null,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Caravana ${animal.numeroCaravana}',
                        style: tema.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        '${animal.raza} · ${animal.sexo}',
                        style: tema.textTheme.bodyMedium?.copyWith(
                          color: esquema.onSurfaceVariant,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                _EtiquetaDato(
                  icono: Icons.scale_outlined,
                  texto: '${animal.pesoActualKg.toStringAsFixed(1)} kg',
                ),
                Chip(
                  avatar: Icon(
                    esPendiente ? Icons.schedule : Icons.cloud_done_outlined,
                    size: 16,
                    color: esPendiente
                        ? const Color(0xFF713F12)
                        : esquema.onPrimaryContainer,
                  ),
                  label: Text(
                    animal.estadoSync == 'SINCRONIZADO'
                        ? 'Sincronizado'
                        : esPendiente
                        ? 'Pendiente'
                        : animal.estadoSync,
                  ),
                  labelStyle: TextStyle(
                    color: esPendiente
                        ? const Color(0xFF713F12)
                        : esquema.onPrimaryContainer,
                    fontWeight: FontWeight.w700,
                  ),
                  backgroundColor: esPendiente
                      ? const Color(0xFFFFE7A3)
                      : esquema.primaryContainer,
                ),
              ],
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                _EtiquetaDato(
                  icono: Icons.fence_rounded,
                  texto: hato?.nombre ?? 'Hato sin asignar',
                ),
                if (predio != null)
                  _EtiquetaDato(
                    icono: Icons.location_on_outlined,
                    texto: predio!.nombre,
                  ),
                _EtiquetaDato(
                  icono: Icons.verified_outlined,
                  texto: 'Estado: ${animal.estado}',
                ),
                if (animal.notas != null && animal.notas!.trim().isNotEmpty)
                  _EtiquetaDato(
                    icono: Icons.sticky_note_2_outlined,
                    texto: 'Con notas',
                  ),
              ],
            ),
            const Divider(height: 20),
            Wrap(
              alignment: WrapAlignment.end,
              spacing: 4,
              children: [
                if (onVerHistorialPeso != null)
                  TextButton.icon(
                    key: Key('btn_historial_peso_${animal.numeroCaravana}'),
                    onPressed: onVerHistorialPeso,
                    icon: const Icon(Icons.monitor_weight_outlined, size: 18),
                    label: const Text('Peso'),
                  ),
                TextButton.icon(
                  key: Key('btn_editar_${animal.numeroCaravana}'),
                  onPressed: onEditar,
                  icon: const Icon(Icons.edit_outlined, size: 18),
                  label: const Text('Editar'),
                ),
                TextButton.icon(
                  key: Key('btn_eliminar_${animal.numeroCaravana}'),
                  onPressed: onEliminar,
                  style: TextButton.styleFrom(
                    foregroundColor: const Color(0xFFB91C1C),
                  ),
                  icon: const Icon(Icons.delete_outline_rounded, size: 18),
                  label: const Text('Eliminar'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _EtiquetaDato extends StatelessWidget {
  const _EtiquetaDato({required this.icono, required this.texto});

  final IconData icono;
  final String texto;

  @override
  Widget build(BuildContext context) {
    final esquema = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: esquema.surfaceContainerHighest.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icono, size: 14, color: esquema.onSurfaceVariant),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              texto,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelMedium,
            ),
          ),
        ],
      ),
    );
  }
}
