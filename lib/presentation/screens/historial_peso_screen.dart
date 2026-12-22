import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';

import '../../domain/entities/animal.dart';
import '../../domain/entities/registro_peso.dart';
import '../../domain/repositories/agro_repository.dart';

String _fechaCorta(DateTime fecha) =>
    '${fecha.day.toString().padLeft(2, '0')}/${fecha.month.toString().padLeft(2, '0')}/${fecha.year}';

/// Historial de pesajes de un bovino con gráfico de evolución (RF-09).
/// No pasa por AgroBloc: es un sub-registro ligero, autocontenido, consultado
/// directamente contra el AgroRepository expuesto vía RepositoryProvider.
class HistorialPesoScreen extends StatefulWidget {
  const HistorialPesoScreen({super.key, required this.animal});

  final Animal animal;

  @override
  State<HistorialPesoScreen> createState() => _HistorialPesoScreenState();
}

class _HistorialPesoScreenState extends State<HistorialPesoScreen> {
  static const _uuid = Uuid();

  late Future<List<RegistroPeso>> _futuroHistorial;

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  void _cargar() {
    _futuroHistorial = context.read<AgroRepository>().obtenerHistorialPeso(
      widget.animal.idAnimal,
    );
  }

  Future<void> _agregarRegistro() async {
    final controladorPeso = TextEditingController();
    DateTime fecha = DateTime.now();
    final formKey = GlobalKey<FormState>();

    final confirmado = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setStateDialog) => AlertDialog(
          title: const Text('Nuevo pesaje'),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                OutlinedButton.icon(
                  icon: const Icon(Icons.calendar_today_outlined),
                  label: Text('Fecha · ${_fechaCorta(fecha)}'),
                  onPressed: () async {
                    final hoy = DateUtils.dateOnly(DateTime.now());
                    final seleccionada = await showDatePicker(
                      context: dialogContext,
                      initialDate: fecha,
                      firstDate: DateTime(2000),
                      lastDate: hoy,
                      helpText: 'Fecha del pesaje',
                      cancelText: 'Cancelar',
                      confirmText: 'Seleccionar',
                    );
                    if (seleccionada != null) {
                      setStateDialog(() => fecha = seleccionada);
                    }
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  key: const Key('campo_peso_registro'),
                  controller: controladorPeso,
                  autofocus: true,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: const InputDecoration(
                    labelText: 'Peso (kg) *',
                    hintText: 'Ej. 415.0',
                    border: OutlineInputBorder(),
                  ),
                  validator: (valor) {
                    final num = double.tryParse(
                      (valor ?? '').trim().replaceAll(',', '.'),
                    );
                    if (num == null || !num.isFinite || num <= 0) {
                      return 'Ingresa un peso válido mayor a 0.';
                    }
                    return null;
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              key: const Key('btn_guardar_registro_peso'),
              onPressed: () {
                if (formKey.currentState!.validate()) {
                  Navigator.of(dialogContext).pop(true);
                }
              },
              child: const Text('Guardar'),
            ),
          ],
        ),
      ),
    );

    if (confirmado != true || !mounted) return;

    final peso = double.parse(
      controladorPeso.text.trim().replaceAll(',', '.'),
    );
    await context.read<AgroRepository>().agregarRegistroPeso(
      RegistroPeso(
        idRegistro: _uuid.v4(),
        idAnimalFK: widget.animal.idAnimal,
        fecha: fecha,
        pesoKg: peso,
      ),
    );
    if (mounted) setState(_cargar);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Historial de peso · ${widget.animal.numeroCaravana}'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('btn_agregar_peso'),
        onPressed: _agregarRegistro,
        icon: const Icon(Icons.add),
        label: const Text('Nuevo pesaje'),
      ),
      body: FutureBuilder<List<RegistroPeso>>(
        future: _futuroHistorial,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          final registros = snapshot.data ?? [];
          if (registros.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.monitor_weight_outlined,
                      size: 48,
                      color: Theme.of(context).colorScheme.outline,
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Todavía no hay pesajes registrados para este animal.',
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            );
          }

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (registros.length >= 2)
                SizedBox(
                  height: 220,
                  child: Padding(
                    padding: const EdgeInsets.only(right: 16, bottom: 12),
                    child: LineChart(_construirGrafico(registros, context)),
                  ),
                ),
              const SizedBox(height: 8),
              Text(
                'Registros (${registros.length})',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              for (final registro in registros.reversed)
                Card.outlined(
                  key: Key('registro_peso_${registro.idRegistro}'),
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: const Icon(Icons.scale_outlined),
                    title: Text('${registro.pesoKg.toStringAsFixed(1)} kg'),
                    subtitle: Text(_fechaCorta(registro.fecha)),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline),
                      tooltip: 'Eliminar registro',
                      onPressed: () async {
                        await context.read<AgroRepository>().eliminarRegistroPeso(
                          registro.idRegistro,
                        );
                        if (mounted) setState(_cargar);
                      },
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  LineChartData _construirGrafico(
    List<RegistroPeso> registros,
    BuildContext context,
  ) {
    final esquema = Theme.of(context).colorScheme;
    final puntos = [
      for (var i = 0; i < registros.length; i++)
        FlSpot(i.toDouble(), registros[i].pesoKg),
    ];
    final pesos = registros.map((r) => r.pesoKg);
    final minY = ((pesos.reduce((a, b) => a < b ? a : b) - 10) / 10).floor() *
        10;
    final maxY = ((pesos.reduce((a, b) => a > b ? a : b) + 10) / 10).ceil() *
        10;

    return LineChartData(
      minY: minY < 0 ? 0 : minY.toDouble(),
      maxY: maxY.toDouble(),
      gridData: const FlGridData(show: true, drawVerticalLine: false),
      titlesData: FlTitlesData(
        topTitles: const AxisTitles(
          sideTitles: SideTitles(showTitles: false),
        ),
        rightTitles: const AxisTitles(
          sideTitles: SideTitles(showTitles: false),
        ),
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 28,
            interval: (registros.length / 4).clamp(1, double.infinity),
            getTitlesWidget: (valor, meta) {
              final idx = valor.round();
              if (idx < 0 || idx >= registros.length) {
                return const SizedBox.shrink();
              }
              return Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  _fechaCorta(registros[idx].fecha),
                  style: const TextStyle(fontSize: 10),
                ),
              );
            },
          ),
        ),
        leftTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 42,
            getTitlesWidget: (valor, meta) =>
                Text('${valor.toInt()}', style: const TextStyle(fontSize: 10)),
          ),
        ),
      ),
      borderData: FlBorderData(show: false),
      lineBarsData: [
        LineChartBarData(
          spots: puntos,
          isCurved: true,
          color: esquema.primary,
          barWidth: 3,
          dotData: const FlDotData(show: true),
          belowBarData: BarAreaData(
            show: true,
            color: esquema.primary.withValues(alpha: 0.12),
          ),
        ),
      ],
    );
  }
}
