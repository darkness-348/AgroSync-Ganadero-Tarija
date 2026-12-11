import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/protocolo_recall.dart';
import '../bloc/agro_bloc.dart';
import '../bloc/agro_event.dart';
import '../bloc/agro_state.dart';

/// Módulo Active Recall agroindustrial (Verificación de Protocolos de Campo / SENASAG).
/// Fuerza al operario a escribir su recuerdo antes de revelar y comparar con la norma oficial.
class ActiveRecallScreen extends StatefulWidget {
  const ActiveRecallScreen({super.key});

  @override
  State<ActiveRecallScreen> createState() => _ActiveRecallScreenState();
}

class _ActiveRecallScreenState extends State<ActiveRecallScreen> {
  final _respuestaCtrl = TextEditingController();

  @override
  void dispose() {
    _respuestaCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AgroBloc, AgroState>(
      listenWhen: (anterior, actual) =>
          anterior.activeRecall.respuestaUsuario !=
              actual.activeRecall.respuestaUsuario &&
          actual.activeRecall.respuestaUsuario.isEmpty,
      listener: (_, _) {
        _respuestaCtrl.clear();
      },
      builder: (context, state) {
        final recall = state.activeRecall;
        final tarjeta = recall.tarjetaActual;
        final tema = Theme.of(context);
        final esquema = tema.colorScheme;

        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    spacing: 8,
                    runSpacing: 4,
                    children: [
                      Text(
                        'Dominados: ${recall.idsDominadas.length}/${recall.totalInicial}',
                        key: const Key('recall_dominados'),
                        style: tema.textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        'En cola: ${recall.cola.length} • Refuerzos: ${recall.idsReforzadas.length}',
                        style: tema.textTheme.labelMedium?.copyWith(
                          color: esquema.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: recall.progreso,
                      minHeight: 8,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Expanded(
                    child: recall.completado || tarjeta == null
                        ? _ResumenActiveRecall(recall: recall)
                        : SingleChildScrollView(
                            child: Card(
                              elevation: 2,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(20),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Wrap(
                                      spacing: 8,
                                      runSpacing: 8,
                                      children: [
                                        Chip(
                                          avatar: Icon(
                                            Icons.health_and_safety_outlined,
                                            size: 16,
                                            color: esquema.onPrimaryContainer,
                                          ),
                                          label: Text(
                                            tarjeta.categoria,
                                            style: TextStyle(
                                              fontWeight: FontWeight.w600,
                                              color: esquema.onPrimaryContainer,
                                            ),
                                          ),
                                          backgroundColor:
                                              esquema.primaryContainer,
                                          side: BorderSide.none,
                                        ),
                                        if (recall.idsReforzadas.contains(
                                          tarjeta.id,
                                        ))
                                          const Chip(
                                            avatar: Icon(
                                              Icons.replay_rounded,
                                              size: 16,
                                              color: Color(0xFF9A3412),
                                            ),
                                            label: Text(
                                              'Refuerzo activo',
                                              style: TextStyle(
                                                fontWeight: FontWeight.w600,
                                                color: Color(0xFF9A3412),
                                              ),
                                            ),
                                            backgroundColor: Color(0xFFFFEDD5),
                                            side: BorderSide.none,
                                          ),
                                      ],
                                    ),
                                    const SizedBox(height: 14),
                                    Text(
                                      'VERIFICACIÓN ACTIVA DE PROTOCOLO DE CAMPO',
                                      style: tema.textTheme.labelSmall
                                          ?.copyWith(
                                            letterSpacing: 1.0,
                                            fontWeight: FontWeight.w700,
                                            color: esquema.primary,
                                          ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      tarjeta.pregunta,
                                      style: tema.textTheme.titleLarge
                                          ?.copyWith(
                                            fontWeight: FontWeight.w700,
                                            height: 1.35,
                                          ),
                                    ),
                                    const SizedBox(height: 18),
                                    if (!recall.respuestaRevelada) ...[
                                      TextField(
                                        key: const Key(
                                          'campo_recuerdo_usuario',
                                        ),
                                        controller: _respuestaCtrl,
                                        maxLines: 3,
                                        decoration: const InputDecoration(
                                          labelText:
                                              'Escribe lo que recuerdas del protocolo *',
                                          hintText:
                                              'Ej. 2 °C a 8 °C sin congelar...',
                                          border: OutlineInputBorder(),
                                          alignLabelWithHint: true,
                                        ),
                                        onChanged: (valor) {
                                          context.read<AgroBloc>().add(
                                            ActualizarRespuestaRecallEvent(
                                              valor,
                                            ),
                                          );
                                        },
                                      ),
                                    ] else ...[
                                      Container(
                                        key: const Key('caja_recuerdo_usuario'),
                                        width: double.infinity,
                                        padding: const EdgeInsets.all(14),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFEFF6FF),
                                          borderRadius: BorderRadius.circular(
                                            14,
                                          ),
                                          border: Border.all(
                                            color: const Color(0xFF93C5FD),
                                          ),
                                        ),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            const Text(
                                              'TU RECUERDO',
                                              style: TextStyle(
                                                fontSize: 11,
                                                fontWeight: FontWeight.w800,
                                                color: Color(0xFF1D4ED8),
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            Text(recall.respuestaUsuario),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(height: 12),
                                      Container(
                                        key: const Key(
                                          'caja_protocolo_oficial',
                                        ),
                                        width: double.infinity,
                                        padding: const EdgeInsets.all(14),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFF0FDF4),
                                          borderRadius: BorderRadius.circular(
                                            14,
                                          ),
                                          border: Border.all(
                                            color: const Color(0xFF86EFAC),
                                          ),
                                        ),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            const Text(
                                              'PROTOCOLO OFICIAL (REFERENCIA)',
                                              style: TextStyle(
                                                fontSize: 11,
                                                fontWeight: FontWeight.w800,
                                                color: Color(0xFF15803D),
                                              ),
                                            ),
                                            const SizedBox(height: 6),
                                            Text(
                                              tarjeta.parametroClave,
                                              style: const TextStyle(
                                                fontWeight: FontWeight.w800,
                                                color: Color(0xFF14532D),
                                              ),
                                            ),
                                            const SizedBox(height: 6),
                                            Text(
                                              tarjeta.respuestaOficial,
                                              style: const TextStyle(
                                                height: 1.4,
                                                color: Color(0xFF14532D),
                                              ),
                                            ),
                                            const SizedBox(height: 8),
                                            Text(
                                              'Fuente: ${tarjeta.fuenteNormativa}',
                                              style: tema.textTheme.labelSmall
                                                  ?.copyWith(
                                                    fontStyle: FontStyle.italic,
                                                  ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ),
                          ),
                  ),
                  if (!recall.completado && tarjeta != null) ...[
                    const SizedBox(height: 12),
                    if (!recall.respuestaRevelada)
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: FilledButton.icon(
                          key: const Key('btn_comparar_protocolo'),
                          onPressed: recall.puedeRevelar
                              ? () => context.read<AgroBloc>().add(
                                  const RevelarProtocoloRecallEvent(),
                                )
                              : null,
                          icon: const Icon(Icons.visibility_outlined),
                          label: const Text('Comparar con protocolo oficial'),
                        ),
                      )
                    else
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            'Autoevalúa tu recuerdo:',
                            textAlign: TextAlign.center,
                            style: tema.textTheme.labelLarge?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Expanded(
                                child: _BotonRecall(
                                  key: const Key('btn_recall_olvidado'),
                                  label: CalificacionRecall.olvidado.etiqueta,
                                  icono: Icons.close_rounded,
                                  fondo: const Color(0xFFFEE2E2),
                                  texto: const Color(0xFFB91C1C),
                                  onPressed: () => context.read<AgroBloc>().add(
                                    const EvaluarProtocoloRecallEvent(
                                      CalificacionRecall.olvidado,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: _BotonRecall(
                                  key: const Key('btn_recall_bien'),
                                  label: CalificacionRecall.bien.etiqueta,
                                  icono: Icons.thumbs_up_down_outlined,
                                  fondo: const Color(0xFFFEF3C7),
                                  texto: const Color(0xFFB45309),
                                  onPressed: () => context.read<AgroBloc>().add(
                                    const EvaluarProtocoloRecallEvent(
                                      CalificacionRecall.bien,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: _BotonRecall(
                                  key: const Key('btn_recall_facil'),
                                  label: CalificacionRecall.facil.etiqueta,
                                  icono: Icons.check_rounded,
                                  fondo: const Color(0xFFDCFCE7),
                                  texto: const Color(0xFF15803D),
                                  onPressed: () => context.read<AgroBloc>().add(
                                    const EvaluarProtocoloRecallEvent(
                                      CalificacionRecall.facil,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _BotonRecall extends StatelessWidget {
  const _BotonRecall({
    super.key,
    required this.label,
    required this.icono,
    required this.fondo,
    required this.texto,
    required this.onPressed,
  });

  final String label;
  final IconData icono;
  final Color fondo;
  final Color texto;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return FilledButton.tonal(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: fondo,
        foregroundColor: texto,
        padding: const EdgeInsets.symmetric(vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icono, size: 20),
          const SizedBox(height: 4),
          Text(label, style: const TextStyle(fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}

class _ResumenActiveRecall extends StatelessWidget {
  const _ResumenActiveRecall({required this.recall});

  final ActiveRecallState recall;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final precision = recall.precisionPorcentaje
        .clamp(0, 100)
        .toStringAsFixed(0);
    return Center(
      child: Card(
        key: const Key('resumen_active_recall'),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.verified_rounded,
                size: 56,
                color: tema.colorScheme.primary,
              ),
              const SizedBox(height: 12),
              Text(
                '¡Protocolos de campo dominados!',
                style: tema.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'Precisión: $precision%  •  Dominados: ${recall.idsDominadas.length}  •  Reforzados: ${recall.idsReforzadas.length}',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              FilledButton.icon(
                key: const Key('btn_reiniciar_recall'),
                onPressed: () => context.read<AgroBloc>().add(
                  const ReiniciarActiveRecallEvent(),
                ),
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Reiniciar entrenamiento'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
