import 'dart:async';
import 'dart:convert';

import 'package:web/web.dart' as web;

import '../../domain/entities/animal.dart';
import '../models/animal_model.dart';
import '../models/hato_model.dart';
import '../models/predio_model.dart';
import '../models/registro_peso_model.dart';
import 'agro_local_datasource.dart';
import 'datos_semilla_agrosync.dart';

/// Fuente de datos local persistente para navegador Web mediante localStorage + Stream reactivo.
/// Soporta los 5 metadatos de resiliencia, Soft Delete, LWW Epoch UTC y lastSyncMs.
class WebLocalDataSource implements AgroLocalDataSource {
  static const String _clavePredios = 'agrosync_tarija_predios_v2';
  static const String _claveHatos = 'agrosync_tarija_hatos_v2';
  static const String _claveAnimales = 'agrosync_tarija_animales_v2';
  static const String _claveLastSync = 'agrosync_tarija_last_sync_ms_v2';
  static const String _claveRegistrosPeso = 'agrosync_tarija_registros_peso_v1';

  final _animalesController = StreamController<List<AnimalModel>>.broadcast();

  void _emitirSnapshot(List<AnimalModel> todos) {
    if (_animalesController.isClosed) return;
    final visibles = todos.where((a) => !a.isDeleted).toList()
      ..sort((a, b) => b.updatedAtMs.compareTo(a.updatedAtMs));
    _animalesController.add(List<AnimalModel>.unmodifiable(visibles));
  }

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
    _emitirSnapshot(_leerLista(_claveAnimales).map(AnimalModel.fromMap).toList());
  }

  @override
  Stream<List<AnimalModel>> observarAnimales() => _animalesController.stream;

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
    var animales = _leerLista(_claveAnimales)
        .map(AnimalModel.fromMap)
        .where((a) => !a.isDeleted)
        .toList();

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

    animales.sort((a, b) => b.updatedAtMs.compareTo(a.updatedAtMs));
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
          !a.isDeleted &&
          a.numeroCaravana.toLowerCase() == animal.numeroCaravana.toLowerCase(),
    );
    if (existeCaravana) {
      throw StateError(
        'Ya existe un bovino registrado con la caravana "${animal.numeroCaravana}".',
      );
    }

    final ahora = DateTime.now().toUtc();
    final registro = AnimalModel.fromEntity(
      animal.copyWith(
        estadoSync: 'PENDIENTE',
        syncStatus: SyncStatus.pendingInsert,
        fechaActualizacion: ahora.toLocal(),
        updatedAtMs: ahora.millisecondsSinceEpoch,
        isDeleted: false,
      ),
    );
    actuales.add(registro);
    _guardarLista(_claveAnimales, actuales.map((a) => a.toMap()).toList());
    _emitirSnapshot(actuales);
    return registro;
  }

  @override
  Future<int> crearAnimalesEnLote(List<AnimalModel> animales) async {
    if (animales.isEmpty) return 0;
    await inicializar();
    final actuales = _leerLista(_claveAnimales)
        .map(AnimalModel.fromMap)
        .toList();
    final caravanasExistentes = actuales
        .where((a) => !a.isDeleted)
        .map((a) => a.numeroCaravana.toLowerCase())
        .toSet();
    final ahora = DateTime.now().toUtc();

    var insertados = 0;
    for (final animal in animales) {
      final clave = animal.numeroCaravana.toLowerCase();
      if (caravanasExistentes.contains(clave)) continue;
      caravanasExistentes.add(clave);
      actuales.add(
        AnimalModel.fromEntity(
          animal.copyWith(
            estadoSync: 'PENDIENTE',
            syncStatus: SyncStatus.pendingInsert,
            fechaActualizacion: ahora.toLocal(),
            updatedAtMs: ahora.millisecondsSinceEpoch,
            isDeleted: false,
          ),
        ),
      );
      insertados++;
    }

    _guardarLista(_claveAnimales, actuales.map((a) => a.toMap()).toList());
    _emitirSnapshot(actuales);
    return insertados;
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
          !a.isDeleted &&
          a.idAnimal != animal.idAnimal &&
          a.numeroCaravana.toLowerCase() == animal.numeroCaravana.toLowerCase(),
    );
    if (caravanaDuplicada) {
      throw StateError(
        'Ya existe otro bovino con la caravana "${animal.numeroCaravana}".',
      );
    }

    final previo = actuales[indice];
    final nuevoSyncStatus = previo.syncStatus == SyncStatus.pendingInsert
        ? SyncStatus.pendingInsert
        : SyncStatus.pendingUpdate;
    final ahora = DateTime.now().toUtc();

    final actualizado = AnimalModel.fromEntity(
      animal.copyWith(
        estadoSync: 'PENDIENTE',
        syncStatus: nuevoSyncStatus,
        remoteId: previo.remoteId,
        fechaActualizacion: ahora.toLocal(),
        updatedAtMs: ahora.millisecondsSinceEpoch,
        isDeleted: false,
      ),
    );
    actuales[indice] = actualizado;
    _guardarLista(_claveAnimales, actuales.map((a) => a.toMap()).toList());
    _emitirSnapshot(actuales);
    return actualizado;
  }

  @override
  Future<void> eliminarAnimal(String idAnimal) async {
    await inicializar();
    final actuales = _leerLista(_claveAnimales)
        .map(AnimalModel.fromMap)
        .toList();
    final idx = actuales.indexWhere((a) => a.idAnimal == idAnimal);
    if (idx == -1) return;

    final previo = actuales[idx];
    if (previo.syncStatus == SyncStatus.pendingInsert &&
        previo.remoteId == null) {
      actuales.removeAt(idx);
    } else {
      final ahora = DateTime.now().toUtc();
      actuales[idx] = AnimalModel.fromEntity(
        previo.copyWith(
          isDeleted: true,
          syncStatus: SyncStatus.pendingDelete,
          estadoSync: 'PENDIENTE',
          fechaActualizacion: ahora.toLocal(),
          updatedAtMs: ahora.millisecondsSinceEpoch,
        ),
      );
    }
    _guardarLista(_claveAnimales, actuales.map((a) => a.toMap()).toList());
    _emitirSnapshot(actuales);
  }

  @override
  Future<int> sincronizarPendientes() async {
    await inicializar();
    final actuales = _leerLista(_claveAnimales)
        .map(AnimalModel.fromMap)
        .toList();
    var contador = 0;
    final actualizados = actuales.map((a) {
      if (a.estadoSync == 'PENDIENTE' && !a.isDeleted) {
        contador++;
        return AnimalModel.fromEntity(
          a.copyWith(
            remoteId: a.idAnimal,
            estadoSync: 'SINCRONIZADO',
            syncStatus: SyncStatus.synced,
          ),
        );
      }
      return a;
    }).toList();

    _guardarLista(_claveAnimales, actualizados.map((a) => a.toMap()).toList());
    _emitirSnapshot(actualizados);
    return contador;
  }

  @override
  Future<List<AnimalModel>> obtenerPendientesSync() async {
    await inicializar();
    return _leerLista(_claveAnimales)
        .map(AnimalModel.fromMap)
        .where((a) => a.syncStatus != SyncStatus.synced)
        .toList();
  }

  @override
  Future<void> confirmarPushExitoso(List<AnimalModel> confirmados) async {
    if (confirmados.isEmpty) return;
    await inicializar();
    final actuales = _leerLista(_claveAnimales)
        .map(AnimalModel.fromMap)
        .toList();
    final confirmadosPorId = {for (final c in confirmados) c.idAnimal: c};

    final resultado = <AnimalModel>[];
    for (final a in actuales) {
      final conf = confirmadosPorId[a.idAnimal];
      if (conf == null) {
        resultado.add(a);
      } else if (conf.isDeleted) {
        // Borrado físico definitivo tras confirmación de la Web API
        continue;
      } else {
        resultado.add(
          AnimalModel.fromEntity(
            a.copyWith(
              remoteId: a.idAnimal,
              syncStatus: SyncStatus.synced,
              estadoSync: 'SINCRONIZADO',
            ),
          ),
        );
      }
    }

    _guardarLista(_claveAnimales, resultado.map((a) => a.toMap()).toList());
    _emitirSnapshot(resultado);
  }

  @override
  Future<int> aplicarCambiosPull(List<AnimalModel> remotos) async {
    if (remotos.isEmpty) return 0;
    await inicializar();
    final actuales = _leerLista(_claveAnimales)
        .map(AnimalModel.fromMap)
        .toList();
    final porId = {for (final a in actuales) a.idAnimal: a};
    var aplicados = 0;

    for (final remoto in remotos) {
      final local = porId[remoto.idAnimal];
      if (remoto.isDeleted) {
        if (local != null) {
          porId.remove(remoto.idAnimal);
          aplicados++;
        }
      } else if (local == null ||
          local.syncStatus == SyncStatus.synced ||
          remoto.updatedAtMs > local.updatedAtMs) {
        porId[remoto.idAnimal] = AnimalModel.fromEntity(
          remoto.copyWith(
            remoteId: remoto.idAnimal,
            syncStatus: SyncStatus.synced,
            estadoSync: 'SINCRONIZADO',
            isDeleted: false,
          ),
        );
        aplicados++;
      }
    }

    final listaFinal = porId.values.toList();
    _guardarLista(_claveAnimales, listaFinal.map((a) => a.toMap()).toList());
    _emitirSnapshot(listaFinal);
    return aplicados;
  }

  @override
  Future<int> obtenerLastSyncMs() async {
    final val = web.window.localStorage.getItem(_claveLastSync);
    return int.tryParse(val ?? '0') ?? 0;
  }

  @override
  Future<void> guardarLastSyncMs(int epochMs) async {
    web.window.localStorage.setItem(_claveLastSync, epochMs.toString());
  }

  @override
  Future<void> cerrar() async {
    if (!_animalesController.isClosed) {
      await _animalesController.close();
    }
  }

  @override
  Future<List<RegistroPesoModel>> obtenerHistorialPeso(
    String idAnimalFK,
  ) async {
    final registros = _leerLista(_claveRegistrosPeso)
        .map(RegistroPesoModel.fromMap)
        .where((r) => r.idAnimalFK == idAnimalFK)
        .toList()
      ..sort((a, b) => a.fecha.compareTo(b.fecha));
    return registros;
  }

  @override
  Future<RegistroPesoModel> agregarRegistroPeso(
    RegistroPesoModel registro,
  ) async {
    final actuales = _leerLista(
      _claveRegistrosPeso,
    ).map(RegistroPesoModel.fromMap).toList();
    actuales.add(registro);
    _guardarLista(_claveRegistrosPeso, actuales.map((r) => r.toMap()).toList());
    return registro;
  }

  @override
  Future<void> eliminarRegistroPeso(String idRegistro) async {
    final actuales = _leerLista(_claveRegistrosPeso)
        .map(RegistroPesoModel.fromMap)
        .where((r) => r.idRegistro != idRegistro)
        .toList();
    _guardarLista(_claveRegistrosPeso, actuales.map((r) => r.toMap()).toList());
  }
}
