import '../entities/animal.dart';
import '../entities/hato.dart';
import '../entities/predio.dart';

/// Contrato de repositorio en la capa de Dominio (Principio de Inversión de Dependencias).
/// Expone operaciones CRUD, inserción en lote y flujo reactivo continuo [observarAnimales].
abstract class AgroRepository {
  Future<void> inicializar();

  Future<List<Predio>> obtenerPredios();

  Future<List<Hato>> obtenerHatos();

  Future<List<Animal>> obtenerAnimales({
    String? consulta,
    String? estadoSync,
  });

  /// Flujo reactivo continuo que emite un snapshot inmutable ante cada cambio en BD local.
  Stream<List<Animal>> observarAnimales();

  Future<Animal> crearAnimal(Animal animal);

  /// Inserta múltiples registros válidos en una sola operación atómica (batch/transacción).
  Future<int> crearAnimalesEnLote(List<Animal> animales);

  Future<Animal> actualizarAnimal(Animal animal);

  Future<void> eliminarAnimal(String idAnimal);

  Future<int> sincronizarPendientes();

  Future<void> cerrar();
}
