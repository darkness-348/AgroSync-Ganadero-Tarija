import '../entities/animal.dart';
import '../entities/hato.dart';
import '../entities/predio.dart';

/// Contrato de repositorio en la capa de Dominio (Principio de Inversión de Dependencias).
/// La capa de Dominio define qué necesita; la capa de Datos decide cómo persistirlo (SQLite / Web).
abstract class AgroRepository {
  Future<void> inicializar();

  Future<List<Predio>> obtenerPredios();

  Future<List<Hato>> obtenerHatos();

  Future<List<Animal>> obtenerAnimales({
    String? consulta,
    String? estadoSync,
  });

  Future<Animal> crearAnimal(Animal animal);

  Future<Animal> actualizarAnimal(Animal animal);

  Future<void> eliminarAnimal(String idAnimal);

  Future<int> sincronizarPendientes();

  Future<void> cerrar();
}
