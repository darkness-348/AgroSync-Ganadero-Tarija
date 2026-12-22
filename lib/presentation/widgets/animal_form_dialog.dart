import 'dart:convert';

import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kIsWeb;
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';

import '../../core/media/foto_animal_provider.dart';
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
  late final TextEditingController _notasCtrl;

  String? _idHatoSeleccionado;
  late String _sexoSeleccionado;
  late String _estadoSeleccionado;
  DateTime? _fechaNacimiento;
  String? _fotoPath;
  bool _cargandoFoto = false;

  bool get _esEdicion => widget.animalExistente != null;

  /// La cámara solo se ofrece en Android/iOS: en Web y Desktop image_picker no la soporta.
  bool get _camaraDisponible =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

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
    _notasCtrl = TextEditingController(text: existente?.notas ?? '');
    final idHato = existente?.idHatoFK;
    _idHatoSeleccionado = widget.hatos.any((hato) => hato.idHato == idHato)
        ? idHato
        : existente == null && widget.hatos.length == 1
        ? widget.hatos.single.idHato
        : null;
    _sexoSeleccionado = existente?.sexo ?? 'Macho';
    _estadoSeleccionado = existente?.estado ?? 'Activo';
    _fechaNacimiento = existente?.fechaNacimiento;
    _fotoPath = existente?.fotoPath;
  }

  Future<void> _elegirFoto(ImageSource origen) async {
    setState(() => _cargandoFoto = true);
    try {
      final archivo = await ImagePicker().pickImage(
        source: origen,
        maxWidth: 1280,
        imageQuality: 85,
      );
      if (archivo == null) return;

      final String nuevaFoto;
      if (kIsWeb) {
        final bytes = await archivo.readAsBytes();
        final mime = archivo.mimeType ?? 'image/jpeg';
        nuevaFoto = 'data:$mime;base64,${base64Encode(bytes)}';
      } else {
        nuevaFoto = archivo.path;
      }
      if (mounted) setState(() => _fotoPath = nuevaFoto);
    } finally {
      if (mounted) setState(() => _cargandoFoto = false);
    }
  }

  @override
  void dispose() {
    _caravanaCtrl.dispose();
    _razaCtrl.dispose();
    _pesoCtrl.dispose();
    _notasCtrl.dispose();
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
      fotoPath: _fotoPath,
      notas: _notasCtrl.text.trim().isEmpty ? null : _notasCtrl.text.trim(),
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
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  InkWell(
                    key: const Key('avatar_foto_animal'),
                    customBorder: const CircleBorder(),
                    onTap: _cargandoFoto
                        ? null
                        : () => _elegirFoto(ImageSource.gallery),
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        CircleAvatar(
                          radius: 32,
                          backgroundColor: Theme.of(
                            context,
                          ).colorScheme.primaryContainer,
                          backgroundImage: fotoAnimalProvider(_fotoPath),
                          child: _cargandoFoto
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : fotoAnimalProvider(_fotoPath) == null
                              ? const Icon(Icons.pets, size: 28)
                              : null,
                        ),
                        if (!_cargandoFoto)
                          Positioned(
                            bottom: -2,
                            right: -2,
                            child: Container(
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: Theme.of(context).colorScheme.primary,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Theme.of(context).colorScheme.surface,
                                  width: 2,
                                ),
                              ),
                              child: Icon(
                                Icons.add_a_photo_outlined,
                                size: 13,
                                color: Theme.of(context).colorScheme.onPrimary,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Foto del bovino (opcional)',
                          style: Theme.of(context).textTheme.labelLarge,
                        ),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 8,
                          runSpacing: 4,
                          children: [
                            OutlinedButton.icon(
                              key: const Key('btn_agregar_foto'),
                              onPressed: _cargandoFoto
                                  ? null
                                  : () => _elegirFoto(ImageSource.gallery),
                              icon: const Icon(Icons.photo_library_outlined),
                              label: Text(
                                _fotoPath == null
                                    ? 'Elegir de galería'
                                    : 'Cambiar foto',
                              ),
                            ),
                            if (_camaraDisponible)
                              OutlinedButton.icon(
                                key: const Key('btn_tomar_foto'),
                                onPressed: _cargandoFoto
                                    ? null
                                    : () => _elegirFoto(ImageSource.camera),
                                icon: const Icon(Icons.photo_camera_outlined),
                                label: const Text('Tomar foto'),
                              ),
                            if (_fotoPath != null)
                              TextButton.icon(
                                key: const Key('btn_quitar_foto'),
                                onPressed: _cargandoFoto
                                    ? null
                                    : () => setState(() => _fotoPath = null),
                                icon: const Icon(Icons.delete_outline),
                                label: const Text('Quitar'),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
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
              const SizedBox(height: 12),
              TextFormField(
                key: const Key('campo_notas'),
                controller: _notasCtrl,
                minLines: 2,
                maxLines: 4,
                maxLength: 500,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Notas / observaciones (opcional)',
                  hintText: 'Ej. Vacuna aftosa aplicada 10/12/2026, cojera leve pata trasera izquierda',
                  border: OutlineInputBorder(),
                  alignLabelWithHint: true,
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
