import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/lote_procesamiento.dart';
import '../bloc/agro_bloc.dart';
import '../bloc/agro_event.dart';
import '../bloc/agro_state.dart';

/// Pantalla de Concurrencia, Isolates, Streams Reactivos y 3 Controles de Errores (Actividad 6).
class ConcurrenciaErroresScreen extends StatefulWidget {
  const ConcurrenciaErroresScreen({super.key});

  @override
  State<ConcurrenciaErroresScreen> createState() =>
      _ConcurrenciaErroresScreenState();
}

class _ConcurrenciaErroresScreenState extends State<ConcurrenciaErroresScreen> {
  int _toquesFluidez = 0;
  late final TextEditingController _urlApiCtrl = TextEditingController(
    text: context.read<AgroBloc>().state.urlApiSync,
  );

  @override
  void dispose() {
    _urlApiCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final esquema = tema.colorScheme;

    return BlocBuilder<AgroBloc, AgroState>(
      builder: (context, state) {
        final bloc = context.read<AgroBloc>();
        final progreso = state.progresoLote;
        final falloActivo =
            state.falloRedSimulado != TipoFalloRedSimulado.ninguno;

        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 960),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // =============================================================
                // BLOQUE 0 (Actividad 7): Ecosistema Híbrido Real (PUSH / PULL)
                // =============================================================
                Card.outlined(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.sync_alt_rounded, color: esquema.primary),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Ecosistema Híbrido (Web API .NET + SQL Server)',
                                style: tema.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Sincronización bidireccional PUSH/PULL con UUID global, Last-Write-Wins (Epoch UTC ms), Idempotencia y propagación de Soft Delete.',
                          style: tema.textTheme.bodySmall?.copyWith(
                            color: esquema.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          key: const Key('campo_url_api_sync'),
                          controller: _urlApiCtrl,
                          decoration: const InputDecoration(
                            labelText: 'URL Base Web API (ASP.NET Core)',
                            hintText: 'http://localhost:5050/api/sync',
                            prefixIcon: Icon(Icons.link_rounded),
                            isDense: true,
                          ),
                          onChanged: (valor) =>
                              bloc.add(CambiarUrlApiSyncEvent(valor)),
                        ),
                        const SizedBox(height: 10),
                        FilledButton.icon(
                          key: const Key('btn_sync_web_api'),
                          onPressed: state.operacionEnCurso
                              ? null
                              : () => bloc.add(
                                  const SincronizarConServidorEvent(),
                                ),
                          icon: const Icon(Icons.cloud_sync_rounded),
                          label: const Text(
                            'Sincronizar ahora con Web API (PUSH + PULL)',
                          ),
                        ),
                        if (state.ultimoResultadoSync != null) ...[
                          const SizedBox(height: 10),
                          Container(
                            key: const Key('panel_resultado_sync_hibrida'),
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF0FDF4),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: const Color(0xFF22C55E),
                              ),
                            ),
                            child: Text(
                              'Última convergencia: ${state.ultimoResultadoSync!.resumenTexto}',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF166534),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 14),

                // =============================================================
                // BLOQUE 1: Procesamiento Masivo en Isolate + Stream Reactivo
                // =============================================================
                Card.outlined(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.bolt_rounded, color: esquema.primary),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Procesamiento Masivo en Isolate + Stream',
                                style: tema.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Genera y valida 4.000 registros en un Isolate paralelo (Isolate.run / compute), aísla los datos corruptos e inserta bloques en SQLite actualizando el inventario por Stream en tiempo real.',
                          style: tema.textTheme.bodySmall?.copyWith(
                            color: esquema.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: esquema.primaryContainer.withValues(
                              alpha: 0.45,
                            ),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Wrap(
                            alignment: WrapAlignment.spaceBetween,
                            spacing: 12,
                            runSpacing: 6,
                            children: [
                              Text(
                                'Inventario reactivo (Stream): ${state.animales.length} bovinos',
                                key: const Key('texto_stream_vivo'),
                                style: tema.textTheme.labelLarge?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              Text(
                                'Pendientes: ${state.totalPendientes}',
                                style: tema.textTheme.labelMedium,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: [
                            FilledButton.icon(
                              key: const Key('btn_simular_lote_masivo'),
                              onPressed: progreso.enEjecucion
                                  ? null
                                  : () => bloc.add(
                                      const IniciarProcesamientoMasivoEvent(),
                                    ),
                              icon: const Icon(Icons.memory_rounded),
                              label: const Text(
                                'Simular Procesamiento Masivo de Lotes',
                              ),
                            ),
                            OutlinedButton.icon(
                              key: const Key('btn_probar_fluidez'),
                              onPressed: () =>
                                  setState(() => _toquesFluidez++),
                              icon: const Icon(Icons.touch_app_outlined),
                              label: Text(
                                'Probar fluidez UI (toques: $_toquesFluidez)',
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        // StreamBuilder directo conectado al broadcast Stream del servicio
                        StreamBuilder<ProgresoLoteMasivo>(
                          stream: bloc.loteMasivoService.progresoStream,
                          initialData: progreso,
                          builder: (context, snapshot) {
                            final actual = snapshot.data ?? progreso;
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                if (actual.enEjecucion) ...[
                                  Row(
                                    children: [
                                      const SizedBox(
                                        width: 22,
                                        height: 22,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2.8,
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Text(
                                          actual.mensajeEstado,
                                          style: tema.textTheme.bodyMedium
                                              ?.copyWith(
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: LinearProgressIndicator(
                                      value: actual.progreso,
                                      minHeight: 8,
                                    ),
                                  ),
                                ] else
                                  Text(
                                    actual.mensajeEstado,
                                    key: const Key('texto_estado_lote'),
                                    style: tema.textTheme.bodyMedium,
                                  ),
                                if (actual.totalAnalizados > 0) ...[
                                  const SizedBox(height: 12),
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 8,
                                    children: [
                                      _ChipMetrica(
                                        etiqueta:
                                            'Analizados: ${actual.totalAnalizados}',
                                        color: esquema.primary,
                                      ),
                                      _ChipMetrica(
                                        etiqueta:
                                            'Válidos: ${actual.validosEnIsolate}',
                                        color: const Color(0xFF15803D),
                                      ),
                                      _ChipMetrica(
                                        key: const Key('chip_corruptos'),
                                        etiqueta:
                                            'Corruptos aislados: ${actual.corruptosDescartados}',
                                        color: const Color(0xFFB45309),
                                      ),
                                      _ChipMetrica(
                                        etiqueta:
                                            'BD: ${actual.insertadosEnBd}/${actual.objetivoInsercionBd}',
                                        color: const Color(0xFF1D4ED8),
                                      ),
                                      if (actual.tiempoCpuMs > 0)
                                        _ChipMetrica(
                                          etiqueta:
                                              'CPU Isolate: ${actual.tiempoCpuMs} ms',
                                          color: esquema.secondary,
                                        ),
                                    ],
                                  ),
                                ],
                                if (actual.muestraCorruptos.isNotEmpty) ...[
                                  const SizedBox(height: 12),
                                  Container(
                                    key: const Key('panel_corruptos_aislados'),
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFFFFBEB),
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                        color: const Color(0xFFF59E0B),
                                      ),
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        const Text(
                                          'Control #2 – Registros corruptos descartados sin detener el lote:',
                                          style: TextStyle(
                                            fontWeight: FontWeight.w800,
                                            color: Color(0xFF92400E),
                                          ),
                                        ),
                                        const SizedBox(height: 6),
                                        for (final item
                                            in actual.muestraCorruptos.take(4))
                                          Text(
                                            '• Fila #${item.indice} (${item.codigoOriginal}): ${item.motivo}',
                                            style: const TextStyle(
                                              fontSize: 12,
                                              color: Color(0xFF78350F),
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                ],
                              ],
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 14),

                // =============================================================
                // BLOQUE 2: Control #1 – Fallo de Red / TimeoutException + Reintento
                // =============================================================
                Card.outlined(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.wifi_off_rounded,
                              color: esquema.error,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Control #1: Fallo de Red y TimeoutException',
                                style: tema.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        SwitchListTile(
                          key: const Key('switch_fallo_red'),
                          contentPadding: EdgeInsets.zero,
                          title: const Text('Simular fallo / timeout de red'),
                          subtitle: Text(state.falloRedSimulado.etiqueta),
                          value: falloActivo,
                          onChanged: (activo) {
                            bloc.add(
                              CambiarFalloRedSimuladoEvent(
                                activo
                                    ? TipoFalloRedSimulado.timeout
                                    : TipoFalloRedSimulado.ninguno,
                              ),
                            );
                          },
                        ),
                        if (falloActivo) ...[
                          Wrap(
                            spacing: 8,
                            children: [
                              ChoiceChip(
                                key: const Key('chip_fallo_timeout'),
                                label: const Text('TimeoutException (3s)'),
                                selected: state.falloRedSimulado ==
                                    TipoFalloRedSimulado.timeout,
                                onSelected: (_) => bloc.add(
                                  const CambiarFalloRedSimuladoEvent(
                                    TipoFalloRedSimulado.timeout,
                                  ),
                                ),
                              ),
                              ChoiceChip(
                                key: const Key('chip_fallo_sin_senal'),
                                label: const Text('Sin señal (SocketException)'),
                                selected: state.falloRedSimulado ==
                                    TipoFalloRedSimulado.sinSenal,
                                onSelected: (_) => bloc.add(
                                  const CambiarFalloRedSimuladoEvent(
                                    TipoFalloRedSimulado.sinSenal,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                        ],
                        FilledButton.tonalIcon(
                          key: const Key('btn_sincronizar_controlado'),
                          onPressed: state.operacionEnCurso
                              ? null
                              : () => bloc.add(
                                  const SimularSincronizacionEvent(),
                                ),
                          icon: state.operacionEnCurso
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(Icons.cloud_sync_outlined),
                          label: Text(
                            state.operacionEnCurso
                                ? 'Esperando respuesta de red (timeout 3s)...'
                                : 'Sincronizar con control de red',
                          ),
                        ),
                        if (state.errorSincronizacion != null) ...[
                          const SizedBox(height: 12),
                          Container(
                            key: const Key('banner_error_red'),
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: esquema.errorContainer,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: esquema.error),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Icon(
                                      Icons.error_outline,
                                      color: esquema.onErrorContainer,
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        state.errorSincronizacion!,
                                        style: TextStyle(
                                          color: esquema.onErrorContainer,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                FilledButton.icon(
                                  key: const Key('btn_reintentar_sync'),
                                  onPressed: state.operacionEnCurso
                                      ? null
                                      : () => bloc.add(
                                          const SimularSincronizacionEvent(
                                            forzarRecuperacion: true,
                                          ),
                                        ),
                                  icon: const Icon(Icons.refresh_rounded),
                                  label: const Text('Reintentar'),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 14),

                // =============================================================
                // BLOQUE 3: Control #3 – Ciclo de Vida (mounted y dispose)
                // =============================================================
                Card.outlined(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.shield_outlined,
                              color: esquema.primary,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Control #3: Ciclo de Vida (mounted y dispose)',
                                style: tema.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Abre una pantalla independiente con un proceso asíncrono y suscripción Stream activos, y pulsa Atrás a mitad de la carga para comprobar cero errores de setState() after dispose() ni fugas de memoria.',
                          style: tema.textTheme.bodySmall?.copyWith(
                            color: esquema.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 12),
                        OutlinedButton.icon(
                          key: const Key('btn_abrir_vista_ciclo_vida'),
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => const PruebaCicloVidaScreen(),
                              ),
                            );
                          },
                          icon: const Icon(Icons.open_in_new_rounded),
                          label: const Text(
                            'Abrir prueba de salida a mitad de carga',
                          ),
                        ),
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

/// Pantalla temporal navegable que demuestra explícitamente:
/// 1) Verificación `if (!mounted) return;` después de cada `await`.
/// 2) Cancelación de `StreamSubscription` en `dispose()` sin memory leaks.
class PruebaCicloVidaScreen extends StatefulWidget {
  const PruebaCicloVidaScreen({super.key});

  @override
  State<PruebaCicloVidaScreen> createState() => _PruebaCicloVidaScreenState();
}

class _PruebaCicloVidaScreenState extends State<PruebaCicloVidaScreen> {
  StreamSubscription<ProgresoLoteMasivo>? _subscripcion;
  ProgresoLoteMasivo _progresoLocal = const ProgresoLoteMasivo.inactivo();
  String _estadoTareaLocal =
      'Inicia la carga y presiona el botón Atrás mientras sigue corriendo.';
  bool _cargandoLocal = false;

  @override
  void initState() {
    super.initState();
    final service = context.read<AgroBloc>().loteMasivoService;
    _progresoLocal = service.estadoActual;
    _subscripcion = service.progresoStream.listen((evento) {
      if (!mounted) return;
      setState(() => _progresoLocal = evento);
    });
  }

  Future<void> _iniciarConControlMounted() async {
    context.read<AgroBloc>().add(const IniciarProcesamientoMasivoEvent());
    setState(() {
      _cargandoLocal = true;
      _estadoTareaLocal =
          'Procesando en segundo plano... ¡Sal de esta pantalla ahora con Atrás!';
    });

    await Future<void>.delayed(const Duration(seconds: 3));
    if (!mounted) return; // Control obligatorio de ciclo de vida tras await

    setState(() {
      _cargandoLocal = false;
      _estadoTareaLocal =
          'Tarea finalizada con la pantalla aún montada (mounted == true).';
    });
  }

  @override
  void dispose() {
    _subscripcion?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Prueba Ciclo de Vida (mounted/dispose)')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              _estadoTareaLocal,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 16),
            if (_cargandoLocal || _progresoLocal.enEjecucion) ...[
              const LinearProgressIndicator(),
              const SizedBox(height: 12),
            ],
            Text(
              'Stream recibido en vista: ${_progresoLocal.mensajeEstado}',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              key: const Key('btn_iniciar_prueba_mounted'),
              onPressed: _iniciarConControlMounted,
              icon: const Icon(Icons.play_arrow_rounded),
              label: const Text('Iniciar carga (3–5 s) y probar salir'),
            ),
          ],
        ),
      ),
    );
  }
}

class _ChipMetrica extends StatelessWidget {
  const _ChipMetrica({
    super.key,
    required this.etiqueta,
    required this.color,
  });

  final String etiqueta;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Text(
        etiqueta,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }
}
