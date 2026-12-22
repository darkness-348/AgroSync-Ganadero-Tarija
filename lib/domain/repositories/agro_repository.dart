import '../entities/animal.dart';
import '../entities/hato.dart';
import '../entities/predio.dart';
import '../entities/registro_peso.dart';

/// Contrato de repositorio en la capa de Dominio (Principio de Inversión de Dependencias).
abstract class AgroRepository {
  Future<void> inicializar();

  Future<List<Predio>> obtenerPredios();

  Future<List<Hato>> obtenerHatos();

  Future<List<Animal>> obtenerAnimales({
    String? consulta,
    String? estadoSync,
  });

  /// Flujo reactivo continuo filtrando siempre isDeleted == false.
  Stream<List<Animal>> observarAnimales();

  Future<Animal> crearAnimal(Animal animal);

  Future<int> crearAnimalesEnLote(List<Animal> animales);

  Future<Animal> actualizarAnimal(Animal animal);

  Future<void> eliminarAnimal(String idAnimal);

  Future<int> sincronizarPendientes();

  Future<List<Animal>> obtenerPendientesSync();

  Future<void> confirmarPushExitoso(List<Animal> confirmados);

  Future<int> aplicarCambiosPull(List<Animal> remotos);

  Future<int> obtenerLastSyncMs();

  Future<void> guardarLastSyncMs(int epochMs);

  Future<void> cerrar();

  /// Historial de pesajes de un animal, ordenado por fecha ascendente (RF-09).
  Future<List<RegistroPeso>> obtenerHistorialPeso(String idAnimalFK);

  Future<RegistroPeso> agregarRegistroPeso(RegistroPeso registro);

  Future<void> eliminarRegistroPeso(String idRegistro);
}
