import 'dart:convert';

import 'package:web/web.dart' as web;

import '../models/animal_model.dart';
import '../models/hato_model.dart';
import '../models/predio_model.dart';
import 'agro_local_datasource.dart';
import 'datos_semilla_agrosync.dart';

/// Fuente de datos local persistente para navegador Web mediante localStorage.
class WebLocalDataSource implements AgroLocalDataSource {
  static const String _clavePredios = 'agrosync_tarija_predios_v1';
  static const String _claveHatos = 'agrosync_tarija_hatos_v1';
  static const String _claveAnimales = 'agrosync_tarija_animales_v1';

  @override
  Future<void> inicializar() async {
    final storage = web.window.localStorage;
    if (storage.getItem(_clavePredios) == null) {
      _guardarLista(
        _clavePredios,
        DatosSemillaAgroSync.prediosIniciales().map((p) => p.toMap()).toList(),
      );
    }
    if (storage.getItem(_claveHatos) == null) {
      _guardarLista(
        _claveHatos,
        DatosSemillaAgroSync.hatosIniciales().map((h) => h.toMap()).toList(),
      );
    }
    if (storage.getItem(_claveAnimales) == null) {
      _guardarLista(
        _claveAnimales,
        DatosSemillaAgroSync.animalesIniciales().map((a) => a.toMap()).toList(),
      );
    }
  }

  List<Map<String, Object?>> _leerLista(String clave) {
    final crudo = web.window.localStorage.getItem(clave);
    if (crudo == null || crudo.trim().isEmpty) return [];
    final decodificado = jsonDecode(crudo) as List<dynamic>;
    return decodificado
        .map((item) => Map<String, Object?>.from(item as Map))
        .toList();
  }

  void _guardarLista(String clave, List<Map<String, Object?>> datos) {
    web.window.localStorage.setItem(clave, jsonEncode(datos));
  }

  @override
  Future<List<PredioModel>> obtenerPredios() async {
    await inicializar();
    final predios = _leerLista(_clavePredios).map(PredioModel.fromMap).toList()
      ..sort((a, b) => a.nombre.compareTo(b.nombre));
    return predios;
  }

  @override
  Future<List<HatoModel>> obtenerHatos() async {
    await inicializar();
    final hatos = _leerLista(_claveHatos).map(HatoModel.fromMap).toList()
      ..sort((a, b) => a.nombre.compareTo(b.nombre));
    return hatos;
  }

  @override
  Future<List<AnimalModel>> obtenerAnimales({
    String? consulta,
    String? estadoSync,
  }) async {
    await inicializar();
    var animales = _leerLista(_claveAnimales).map(AnimalModel.fromMap).toList();

    if (consulta != null && consulta.trim().isNotEmpty) {
      final texto = consulta.trim().toLowerCase();
      animales = animales
          .where(
            (a) =>
                a.numeroCaravana.toLowerCase().contains(texto) ||
                a.raza.toLowerCase().contains(texto),
          )
          .toList();
    }

    if (estadoSync != null && estadoSync.trim().isNotEmpty) {
      animales = animales.where((a) => a.estadoSync == estadoSync).toList();
    }

    animales.sort(
      (a, b) => b.fechaActualizacion.compareTo(a.fechaActualizacion),
    );
    return animales;
  }

  @override
  Future<AnimalModel> crearAnimal(AnimalModel animal) async {
    await inicializar();
    final actuales = _leerLista(_claveAnimales)
        .map(AnimalModel.fromMap)
        .toList();
    final existeCaravana = actuales.any(
      (a) =>
          a.numeroCaravana.toLowerCase() == animal.numeroCaravana.toLowerCase(),
    );
    if (existeCaravana) {
      throw StateError(
        'Ya existe un bovino registrado con la caravana "${animal.numeroCaravana}".',
      );
    }

    final registro = AnimalModel.fromEntity(
      animal.copyWith(
        estadoSync: 'PENDIENTE',
        fechaActualizacion: DateTime.now(),
      ),
    );
    actuales.add(registro);
    _guardarLista(_claveAnimales, actuales.map((a) => a.toMap()).toList());
    return registro;
  }

  @override
  Future<AnimalModel> actualizarAnimal(AnimalModel animal) async {
    await inicializar();
    final actuales = _leerLista(_claveAnimales)
        .map(AnimalModel.fromMap)
        .toList();
    final indice = actuales.indexWhere((a) => a.idAnimal == animal.idAnimal);
    if (indice == -1) {
      throw StateError('No se encontró el animal con ID ${animal.idAnimal}.');
    }

    final caravanaDuplicada = actuales.any(
      (a) =>
          a.idAnimal != animal.idAnimal &&
          a.numeroCaravana.toLowerCase() == animal.numeroCaravana.toLowerCase(),
    );
    if (caravanaDuplicada) {
      throw StateError(
        'Ya existe otro bovino con la caravana "${animal.numeroCaravana}".',
      );
    }

    final actualizado = AnimalModel.fromEntity(
      animal.copyWith(fechaActualizacion: DateTime.now()),
    );
    actuales[indice] = actualizado;
    _guardarLista(_claveAnimales, actuales.map((a) => a.toMap()).toList());
    return actualizado;
  }

  @override
  Future<void> eliminarAnimal(String idAnimal) async {
    await inicializar();
    final actuales = _leerLista(_claveAnimales)
        .map(AnimalModel.fromMap)
        .toList()
      ..removeWhere((a) => a.idAnimal == idAnimal);
    _guardarLista(_claveAnimales, actuales.map((a) => a.toMap()).toList());
  }

  @override
  Future<int> sincronizarPendientes() async {
    await inicializar();
    final actuales = _leerLista(_claveAnimales)
        .map(AnimalModel.fromMap)
        .toList();
    var contador = 0;
    final actualizados = actuales.map((a) {
      if (a.estadoSync == 'PENDIENTE') {
        contador++;
        return AnimalModel.fromEntity(
          a.copyWith(
            estadoSync: 'SINCRONIZADO',
            fechaActualizacion: DateTime.now(),
          ),
        );
      }
      return a;
    }).toList();

    _guardarLista(_claveAnimales, actualizados.map((a) => a.toMap()).toList());
    return contador;
  }

  @override
  Future<void> cerrar() async {}
}
