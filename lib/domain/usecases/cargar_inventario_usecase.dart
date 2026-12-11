import '../entities/animal.dart';
import '../entities/hato.dart';
import '../entities/predio.dart';
import '../repositories/agro_repository.dart';

class InventarioInicial {
  const InventarioInicial({
    required this.predios,
    required this.hatos,
    required this.animales,
  });

  final List<Predio> predios;
  final List<Hato> hatos;
  final List<Animal> animales;
}

/// Caso de Uso: Inicializa el almacenamiento local y carga el inventario completo.
class CargarInventarioUseCase {
  const CargarInventarioUseCase(this._repository);

  final AgroRepository _repository;

  Future<InventarioInicial> call() async {
    await _repository.inicializar();
    final predios = await _repository.obtenerPredios();
    final hatos = await _repository.obtenerHatos();
    final animales = await _repository.obtenerAnimales();
    return InventarioInicial(
      predios: List.unmodifiable(predios),
      hatos: List.unmodifiable(hatos),
      animales: List.unmodifiable(animales),
    );
  }
}
