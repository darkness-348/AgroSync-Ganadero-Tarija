import '../../core/errors/agro_failure.dart';
import '../entities/animal.dart';
import '../repositories/agro_repository.dart';

/// Caso de Uso: Valida reglas de negocio y actualiza una ficha bovina existente.
class ActualizarAnimalUseCase {
  const ActualizarAnimalUseCase(this._repository);

  final AgroRepository _repository;

  Future<Animal> call(Animal animal) {
    final caravana = animal.numeroCaravana.trim().toUpperCase();
    final raza = animal.raza.trim();
    if (caravana.isEmpty) {
      throw const AgroFailure('La caravana es obligatoria.');
    }
    if (raza.isEmpty) {
      throw const AgroFailure('La raza es obligatoria.');
    }
    if (!animal.pesoActualKg.isFinite || animal.pesoActualKg <= 0) {
      throw const AgroFailure('El peso debe ser mayor a 0.');
    }

    final normalizado = animal.copyWith(
      numeroCaravana: caravana,
      raza: raza,
      fechaActualizacion: DateTime.now(),
    );
    return _repository.actualizarAnimal(normalizado);
  }
}
