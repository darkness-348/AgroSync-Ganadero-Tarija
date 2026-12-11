import '../models/animal_model.dart';
import '../models/hato_model.dart';
import '../models/predio_model.dart';

/// Contrato de fuente de datos local (SQLite nativo o localStorage en Web).
abstract class AgroLocalDataSource {
  Future<void> inicializar();

  Future<List<PredioModel>> obtenerPredios();

  Future<List<HatoModel>> obtenerHatos();

  Future<List<AnimalModel>> obtenerAnimales({
    String? consulta,
    String? estadoSync,
  });

  Future<AnimalModel> crearAnimal(AnimalModel animal);

  Future<AnimalModel> actualizarAnimal(AnimalModel animal);

  Future<void> eliminarAnimal(String idAnimal);

  Future<int> sincronizarPendientes();

  Future<void> cerrar();
}
