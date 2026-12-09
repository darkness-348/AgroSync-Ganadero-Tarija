import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';

import '../models/animal.dart';
import '../models/hato.dart';

/// Formulario modal reutilizable para Create y Update de la entidad Animal.
/// No accede a la BD: devuelve un objeto Animal validado para despachar un AgroEvent.
class AnimalFormDialog extends StatefulWidget {
  const AnimalFormDialog({
    super.key,
    required this.hatos,
    this.animalExistente,
  });

  final List<Hato> hatos;
  final Animal? animalExistente;

  @override
  State<AnimalFormDialog> createState() => _AnimalFormDialogState();
}

class _AnimalFormDialogState extends State<AnimalFormDialog> {
  static const _uuid = Uuid();

  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _caravanaCtrl;
  late final TextEditingController _razaCtrl;
  late final TextEditingController _pesoCtrl;

  late String _idHatoSeleccionado;
  late String _sexoSeleccionado;
  late String _estadoSeleccionado;
  late DateTime _fechaNacimiento;

  bool get _esEdicion => widget.animalExistente != null;

  @override
  void initState() {
    super.initState();
    final existente = widget.animalExistente;
    _caravanaCtrl = TextEditingController(text: existente?.numeroCaravana ?? '');
    _razaCtrl = TextEditingController(text: existente?.raza ?? '');
    _pesoCtrl = TextEditingController(
      text: existente != null ? existente.pesoActualKg.toStringAsFixed(1) : '',
    );
    _idHatoSeleccionado = existente?.idHatoFK ?? widget.hatos.first.idHato;
    _sexoSeleccionado = existente?.sexo ?? 'Macho';
    _estadoSeleccionado = existente?.estado ?? 'Activo';
    _fechaNacimiento = existente?.fechaNacimiento ?? DateTime(2024, 6, 1);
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
      idHatoFK: _idHatoSeleccionado,
      numeroCaravana: _caravanaCtrl.text.trim().toUpperCase(),
      raza: _razaCtrl.text.trim(),
      sexo: _sexoSeleccionado,
      fechaNacimiento: _fechaNacimiento,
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
      title: Text(
        _esEdicion ? 'Editar ficha de bovino' : 'Registrar nuevo bovino',
      ),
      content: SizedBox(
        width: 420,
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  key: const Key('campo_caravana'),
                  controller: _caravanaCtrl,
                  textCapitalization: TextCapitalization.characters,
                  decoration: const InputDecoration(
                    labelText: 'Número de Caravana *',
                    hintText: 'Ej. TJ-004',
                    border: OutlineInputBorder(),
                  ),
                  validator: (valor) {
                    if (valor == null || valor.trim().isEmpty) {
                      return 'La caravana es obligatoria.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  key: const Key('campo_raza'),
                  controller: _razaCtrl,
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
                    if (numVal == null || numVal <= 0) {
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
                    labelText: 'Hato / Potrero',
                    border: OutlineInputBorder(),
                  ),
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
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        key: const Key('campo_sexo'),
                        initialValue: _sexoSeleccionado,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: 'Sexo',
                          border: OutlineInputBorder(),
                        ),
                        items: const [
                          DropdownMenuItem(value: 'Macho', child: Text('Macho')),
                          DropdownMenuItem(
                            value: 'Hembra',
                            child: Text('Hembra'),
                          ),
                        ],
                        onChanged: (valor) {
                          if (valor != null) {
                            setState(() => _sexoSeleccionado = valor);
                          }
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        key: const Key('campo_estado_animal'),
                        initialValue: _estadoSeleccionado,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: 'Estado',
                          border: OutlineInputBorder(),
                        ),
                        items: const [
                          DropdownMenuItem(
                            value: 'Activo',
                            child: Text('Activo'),
                          ),
                          DropdownMenuItem(
                            value: 'Vendido',
                            child: Text('Vendido'),
                          ),
                          DropdownMenuItem(
                            value: 'Fallecido',
                            child: Text('Fallecido'),
                          ),
                        ],
                        onChanged: (valor) {
                          if (valor != null) {
                            setState(() => _estadoSeleccionado = valor);
                          }
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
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
