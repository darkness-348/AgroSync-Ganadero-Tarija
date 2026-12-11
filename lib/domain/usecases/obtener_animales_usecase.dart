import '../entities/animal.dart';
import '../repositories/agro_repository.dart';

/// Caso de Uso: Obtiene la lista de bovinos del inventario local.
class ObtenerAnimalesUseCase {
  const ObtenerAnimalesUseCase(this._repository);

  final AgroRepository _repository;

  Future<List<Animal>> call({String? consulta, String? estadoSync}) {
    return _repository.obtenerAnimales(
      consulta: consulta,
      estadoSync: estadoSync,
    );
  }
}
