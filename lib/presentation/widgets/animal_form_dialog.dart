import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';

import '../../domain/entities/animal.dart';
import '../../domain/entities/hato.dart';

String _fechaCorta(DateTime fecha) =>
    '${fecha.day.toString().padLeft(2, '0')}/${fecha.month.toString().padLeft(2, '0')}/${fecha.year}';

/// Formulario modal reutilizable para Create y Update de la entidad Animal.
/// No accede a la BD: devuelve una entidad Animal validada para despachar un AgroEvent.
class AnimalFormDialog extends StatefulWidget {
  const AnimalFormDialog({
    super.key,
    required this.hatos,
    this.animalExistente,
    this.animales = const [],
  });

  final List<Hato> hatos;
  final Animal? animalExistente;
  final List<Animal> animales;

  @override
  State<AnimalFormDialog> createState() => _AnimalFormDialogState();
}

class _AnimalFormDialogState extends State<AnimalFormDialog> {
  static const _uuid = Uuid();

  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _caravanaCtrl;
  late final TextEditingController _razaCtrl;
  late final TextEditingController _pesoCtrl;

  String? _idHatoSeleccionado;
  late String _sexoSeleccionado;
  late String _estadoSeleccionado;
  DateTime? _fechaNacimiento;

  bool get _esEdicion => widget.animalExistente != null;

  @override
  void initState() {
    super.initState();
    final existente = widget.animalExistente;
    _caravanaCtrl = TextEditingController(
      text: existente?.numeroCaravana ?? '',
    );
    _razaCtrl = TextEditingController(text: existente?.raza ?? '');
    _pesoCtrl = TextEditingController(
      text: existente?.pesoActualKg.toString() ?? '',
    );
    final idHato = existente?.idHatoFK;
    _idHatoSeleccionado = widget.hatos.any((hato) => hato.idHato == idHato)
        ? idHato
        : existente == null && widget.hatos.length == 1
        ? widget.hatos.single.idHato
        : null;
    _sexoSeleccionado = existente?.sexo ?? 'Macho';
    _estadoSeleccionado = existente?.estado ?? 'Activo';
    _fechaNacimiento = existente?.fechaNacimiento;
  }

  @override
  void dispose() {
    _caravanaCtrl.dispose();
    _razaCtrl.dispose();
    _pesoCtrl.dispose();
    super.dispose();
  }

  void _guardar() {
    if (!_formKey.currentState!.validate()) return;

    final pesoNormalizado = _pesoCtrl.text.trim().replaceAll(',', '.');
    final peso = double.parse(pesoNormalizado);
    final existente = widget.animalExistente;

    final resultado = Animal(
      idAnimal: existente?.idAnimal ?? _uuid.v4(),
      idHatoFK: _idHatoSeleccionado!,
      numeroCaravana: _caravanaCtrl.text.trim().toUpperCase(),
      raza: _razaCtrl.text.trim(),
      sexo: _sexoSeleccionado,
      fechaNacimiento: _fechaNacimiento!,
      pesoActualKg: peso,
      estado: _estadoSeleccionado,
      estadoSync: 'PENDIENTE',
      fechaActualizacion: DateTime.now(),
    );

    Navigator.of(context).pop(resultado);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      scrollable: true,
      title: Text(
        _esEdicion ? 'Editar ficha de bovino' : 'Registrar nuevo bovino',
      ),
      content: SizedBox(
        width: 420,
        child: Form(
          autovalidateMode: AutovalidateMode.onUserInteraction,
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('Completa los campos marcados con *'),
              const SizedBox(height: 14),
              TextFormField(
                key: const Key('campo_caravana'),
                controller: _caravanaCtrl,
                textCapitalization: TextCapitalization.characters,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Número de Caravana *',
                  hintText: 'Ej. TJ-004',
                  border: OutlineInputBorder(),
                ),
                validator: (valor) {
                  if (valor == null || valor.trim().isEmpty) {
                    return 'La caravana es obligatoria.';
                  }
                  final caravana = valor.trim().toUpperCase();
                  if (widget.animales.any(
                    (animal) =>
                        animal.idAnimal != widget.animalExistente?.idAnimal &&
                        animal.numeroCaravana.trim().toUpperCase() == caravana,
                  )) {
                    return 'Esta caravana ya está registrada.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                key: const Key('campo_raza'),
                controller: _razaCtrl,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Raza *',
                  hintText: 'Ej. Nelore, Brahman, Criollo Chaqueño',
                  border: OutlineInputBorder(),
                ),
                validator: (valor) {
                  if (valor == null || valor.trim().isEmpty) {
                    return 'La raza es obligatoria.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                key: const Key('campo_peso'),
                controller: _pesoCtrl,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Peso actual (kg) *',
                  hintText: 'Ej. 410.5',
                  border: OutlineInputBorder(),
                ),
                validator: (valor) {
                  if (valor == null || valor.trim().isEmpty) {
                    return 'El peso es obligatorio.';
                  }
                  final numVal = double.tryParse(
                    valor.trim().replaceAll(',', '.'),
                  );
                  if (numVal == null || !numVal.isFinite || numVal <= 0) {
                    return 'Ingresa un peso válido mayor a 0.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                key: const Key('campo_hato'),
                initialValue: _idHatoSeleccionado,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Hato / potrero *',
                  border: OutlineInputBorder(),
                ),
                validator: (valor) =>
                    valor == null ? 'Selecciona un hato.' : null,
                items: widget.hatos
                    .map(
                      (h) => DropdownMenuItem(
                        value: h.idHato,
                        child: Text(h.nombre),
                      ),
                    )
                    .toList(),
                onChanged: (valor) {
                  if (valor != null) {
                    setState(() => _idHatoSeleccionado = valor);
                  }
                },
              ),
              const SizedBox(height: 12),
              _SelectorFicha(
                clave: const Key('campo_sexo'),
                etiqueta: 'Sexo',
                valor: _sexoSeleccionado,
                opciones: const ['Macho', 'Hembra'],
                alCambiar: (valor) => _sexoSeleccionado = valor,
              ),
              const SizedBox(height: 12),
              _SelectorFicha(
                clave: const Key('campo_estado_animal'),
                etiqueta: 'Estado',
                valor: _estadoSeleccionado,
                opciones: const ['Activo', 'Vendido', 'Fallecido'],
                alCambiar: (valor) => _estadoSeleccionado = valor,
              ),
              const SizedBox(height: 12),
              FormField<DateTime>(
                initialValue: _fechaNacimiento,
                validator: (fecha) {
                  if (fecha == null) {
                    return 'Selecciona la fecha de nacimiento.';
                  }
                  if (fecha.isAfter(DateTime.now())) {
                    return 'La fecha no puede ser futura.';
                  }
                  return null;
                },
                builder: (campo) => InputDecorator(
                  decoration: InputDecoration(
                    errorText: campo.errorText,
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.zero,
                  ),
                  child: OutlinedButton.icon(
                    key: const Key('campo_fecha_nacimiento'),
                    icon: const Icon(Icons.calendar_today_outlined),
                    label: Text(
                      campo.value == null
                          ? 'Fecha de nacimiento *'
                          : 'Nacimiento · ${_fechaCorta(campo.value!)}',
                    ),
                    onPressed: () async {
                      final hoy = DateUtils.dateOnly(DateTime.now());
                      final actual = campo.value;
                      final inicio = actual == null || actual.isAfter(hoy)
                          ? hoy
                          : actual;
                      final fecha = await showDatePicker(
                        context: context,
                        initialDate: inicio,
                        firstDate: DateTime(
                          inicio.year < 1900 ? inicio.year : 1900,
                        ),
                        lastDate: hoy,
                        helpText: 'Fecha de nacimiento',
                        cancelText: 'Cancelar',
                        confirmText: 'Seleccionar',
                      );
                      if (!mounted || !campo.mounted || fecha == null) return;
                      _fechaNacimiento = fecha;
                      campo.didChange(fecha);
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        FilledButton.icon(
          key: const Key('btn_guardar_animal'),
          onPressed: _guardar,
          icon: const Icon(Icons.save_outlined),
          label: Text(_esEdicion ? 'Actualizar' : 'Guardar'),
        ),
      ],
    );
  }
}

class _SelectorFicha extends StatelessWidget {
  const _SelectorFicha({
    required this.clave,
    required this.etiqueta,
    required this.valor,
    required this.opciones,
    required this.alCambiar,
  });

  final Key clave;
  final String etiqueta;
  final String valor;
  final List<String> opciones;
  final ValueChanged<String> alCambiar;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<String>(
      key: clave,
      initialValue: valor,
      isExpanded: true,
      decoration: InputDecoration(labelText: etiqueta),
      items: [
        for (final opcion in {...opciones, valor})
          DropdownMenuItem(value: opcion, child: Text(opcion)),
      ],
      onChanged: (seleccion) {
        if (seleccion != null) alCambiar(seleccion);
      },
    );
  }
}
