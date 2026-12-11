import '../repositories/agro_repository.dart';

/// Caso de Uso: Marca las fichas en estado PENDIENTE como SINCRONIZADO.
class SincronizarPendientesUseCase {
  const SincronizarPendientesUseCase(this._repository);

  final AgroRepository _repository;

  Future<int> call() {
    return _repository.sincronizarPendientes();
  }
}
