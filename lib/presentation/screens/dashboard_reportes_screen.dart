import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/export/exportador_animales.dart';
import '../../domain/entities/animal.dart';
import '../../domain/entities/usuario_sesion.dart';
import '../bloc/agro_bloc.dart';
import '../bloc/agro_state.dart';

/// Dashboard analítico reactivo conectado al exportador PDF/CSV oficial (RF-10) con control de roles.
class DashboardReportesScreen extends StatefulWidget {
  const DashboardReportesScreen({super.key, required this.usuario});

  final UsuarioSesion usuario;

  @override
  State<DashboardReportesScreen> createState() =>
      _DashboardReportesScreenState();
}

class _DashboardReportesScreenState extends State<DashboardReportesScreen> {
  bool _exportando = false;

  Future<void> _exportar(AgroState state, {required bool esPdf}) async {
    if (!widget.usuario.puedeExportarReportes || _exportando) return;
    if (state.animales.isEmpty) return;

    setState(() => _exportando = true);
    String nombreHato(Animal animal) =>
        state.hatoPorId(animal.idHatoFK)?.nombre ?? 'Sin asignar';

    try {
      if (esPdf) {
        await ExportadorAnimales.exportarPdf(state.animales, nombreHato);
      } else {
        await ExportadorAnimales.exportarCsv(state.animales, nombreHato);
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              esPdf
                  ? 'Vista previa / exportación PDF generada correctamente.'
                  : 'Archivo CSV (Excel) generado correctamente.',
            ),
            behavior: SnackBarBehavior.floating,
          ),
        );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text('No se pudo exportar: $e'),
            backgroundColor: Theme.of(context).colorScheme.error,
            behavior: SnackBarBehavior.floating,
          ),
        );
    } finally {
      if (mounted) setState(() => _exportando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final esquema = tema.colorScheme;

    return BlocBuilder<AgroBloc, AgroState>(
      builder: (context, state) {
        final animales = state.animales;
        final total = animales.length;
        final pesoTotal = animales.fold<double>(
          0,
          (sum, a) => sum + a.pesoActualKg,
        );
        final pesoPromedio = total == 0 ? 0.0 : pesoTotal / total;
        final tasaSync = total == 0
            ? 0
            : ((state.totalSincronizados / total) * 100).round();

        final conteoPorRaza = <String, int>{};
        for (final a in animales) {
          conteoPorRaza[a.raza] = (conteoPorRaza[a.raza] ?? 0) + 1;
        }
        final razasOrdenadas = conteoPorRaza.entries.toList()
          ..sort((a, b) => b.value.compareTo(a.value));

        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1120),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(
                  'Dashboard Ganadero y Reportes',
                  style: tema.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Métricas reactivas desde SQLite local · Sesión: ${widget.usuario.nombreCompleto} (${widget.usuario.etiquetaRol})',
                  style: tema.textTheme.bodySmall?.copyWith(
                    color: esquema.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 16),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final cols = constraints.maxWidth >= 760 ? 4 : 2;
                    final width =
                        (constraints.maxWidth - 12 * (cols - 1)) / cols;
                    final kpis = [
                      (
                        Icons.pets_outlined,
                        'Cabezas activas',
                        '$total',
                        'Registradas en SQLite',
                      ),
                      (
                        Icons.scale_outlined,
                        'Peso promedio',
                        '${pesoPromedio.toStringAsFixed(1)} kg',
                        'Por animal del hato',
                      ),
                      (
                        Icons.monitor_weight_outlined,
                        'Biomasa total',
                        '${pesoTotal.toStringAsFixed(0)} kg',
                        'Suma del inventario',
                      ),
                      (
                        Icons.cloud_done_outlined,
                        'Sincronización',
                        '$tasaSync%',
                        '${state.totalSincronizados} sync · ${state.totalPendientes} pend.',
                      ),
                    ];
                    return Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        for (final (icono, titulo, valor, sub) in kpis)
                          SizedBox(
                            width: width,
                            child: Card.outlined(
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(14),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Icon(icono, color: esquema.primary),
                                    const SizedBox(height: 8),
                                    Text(
                                      valor,
                                      style: tema.textTheme.headlineSmall
                                          ?.copyWith(
                                            fontWeight: FontWeight.w800,
                                          ),
                                    ),
                                    Text(
                                      titulo,
                                      style: tema.textTheme.labelLarge
                                          ?.copyWith(
                                            fontWeight: FontWeight.w700,
                                          ),
                                    ),
                                    Text(
                                      sub,
                                      style: tema.textTheme.bodySmall?.copyWith(
                                        color: esquema.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 16),
                Card.outlined(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          'Distribución del Hato por Raza',
                          style: tema.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 12),
                        if (razasOrdenadas.isEmpty)
                          const Text('No hay registros para graficar.')
                        else
                          for (final entry in razasOrdenadas) ...[
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  entry.key,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                Text(
                                  '${entry.value} (${((entry.value / total) * 100).round()}%)',
                                  style: tema.textTheme.bodySmall,
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: LinearProgressIndicator(
                                value: entry.value / total,
                                minHeight: 10,
                              ),
                            ),
                            const SizedBox(height: 10),
                          ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Card.outlined(
                  key: const Key('panel_exportacion_reportes'),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.file_download_outlined,
                              color: esquema.primary,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Exportación de Reportes Oficiales (PDF / CSV Excel)',
                                style: tema.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        if (!widget.usuario.puedeExportarReportes)
                          Container(
                            key: const Key('aviso_rol_restringido_reportes'),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFFBEB),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: const Color(0xFFD97706),
                              ),
                            ),
                            child: const Row(
                              children: [
                                Icon(
                                  Icons.lock_outline,
                                  color: Color(0xFF92400E),
                                ),
                                SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    'Acceso restringido por rol: solo el Administrador puede exportar reportes oficiales PDF y CSV (Excel).',
                                    style: TextStyle(
                                      color: Color(0xFF92400E),
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          )
                        else ...[
                          Text(
                            'Utiliza el exportador oficial del hato (pdf + printing + share_plus) directamente desde SQLite sin depender de internet.',
                            style: tema.textTheme.bodySmall?.copyWith(
                              color: esquema.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 10,
                            runSpacing: 10,
                            children: [
                              FilledButton.icon(
                                key: const Key('btn_exportar_pdf'),
                                onPressed: _exportando || total == 0
                                    ? null
                                    : () => _exportar(state, esPdf: true),
                                icon: const Icon(Icons.picture_as_pdf_outlined),
                                label: const Text('Exportar a PDF'),
                              ),
                              OutlinedButton.icon(
                                key: const Key('btn_exportar_excel'),
                                onPressed: _exportando || total == 0
                                    ? null
                                    : () => _exportar(state, esPdf: false),
                                icon: const Icon(Icons.table_chart_outlined),
                                label: const Text('Exportar a CSV (Excel)'),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
