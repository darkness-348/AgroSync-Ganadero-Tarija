import '../entities/animal.dart';
import '../repositories/agro_repository.dart';

/// Caso de Uso reactivo: expone el flujo continuo de animales para actualizar la UI en tiempo real.
class ObservarAnimalesUseCase {
  const ObservarAnimalesUseCase(this._repository);

  final AgroRepository _repository;

  Stream<List<Animal>> call() => _repository.observarAnimales();
}
