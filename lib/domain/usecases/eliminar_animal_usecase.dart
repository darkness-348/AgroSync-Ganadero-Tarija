import '../repositories/agro_repository.dart';

/// Caso de Uso: Elimina una ficha bovina del inventario local por su UUID.
class EliminarAnimalUseCase {
  const EliminarAnimalUseCase(this._repository);

  final AgroRepository _repository;

  Future<void> call(String idAnimal) {
    return _repository.eliminarAnimal(idAnimal);
  }
}
