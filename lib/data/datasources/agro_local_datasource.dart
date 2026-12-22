import '../models/animal_model.dart';
import '../models/hato_model.dart';
import '../models/predio_model.dart';
import '../models/registro_peso_model.dart';

/// Contrato de fuente de datos local (SQLite nativo o localStorage en Web)
/// con soporte Offline-First (Soft Delete, LWW Epoch UTC y transacciones de sincronización).
abstract class AgroLocalDataSource {
  Future<void> inicializar();

  Future<List<PredioModel>> obtenerPredios();

  Future<List<HatoModel>> obtenerHatos();

  Future<List<AnimalModel>> obtenerAnimales({
    String? consulta,
    String? estadoSync,
  });

  /// Flujo reactivo continuo filtrando siempre isDeleted == false.
  Stream<List<AnimalModel>> observarAnimales();

  Future<AnimalModel> crearAnimal(AnimalModel animal);

  Future<int> crearAnimalesEnLote(List<AnimalModel> animales);

  Future<AnimalModel> actualizarAnimal(AnimalModel animal);

  Future<void> eliminarAnimal(String idAnimal);

  Future<int> sincronizarPendientes();

  /// Operaciones de respaldo para SyncEngine (PUSH/PULL con HTTP fuera de transacciones SQLite).
  Future<List<AnimalModel>> obtenerPendientesSync();

  Future<void> confirmarPushExitoso(List<AnimalModel> confirmados);

  Future<int> aplicarCambiosPull(List<AnimalModel> remotos);

  Future<int> obtenerLastSyncMs();

  Future<void> guardarLastSyncMs(int epochMs);

  Future<void> cerrar();

  /// Historial de pesajes de un animal, ordenado por fecha ascendente (RF-09).
  Future<List<RegistroPesoModel>> obtenerHistorialPeso(String idAnimalFK);

  Future<RegistroPesoModel> agregarRegistroPeso(RegistroPesoModel registro);

  Future<void> eliminarRegistroPeso(String idRegistro);
}
