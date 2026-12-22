import '../../domain/entities/animal.dart';
import '../../domain/entities/hato.dart';
import '../../domain/entities/predio.dart';
import '../../domain/entities/registro_peso.dart';
import '../../domain/repositories/agro_repository.dart';
import '../datasources/agro_local_datasource.dart';
import '../models/animal_model.dart';
import '../models/registro_peso_model.dart';

/// Implementación del contrato AgroRepository (capa de Datos -> implementa Dominio).
class AgroRepositoryImpl implements AgroRepository {
  const AgroRepositoryImpl({required this.localDataSource});

  final AgroLocalDataSource localDataSource;

  @override
  Future<void> inicializar() => localDataSource.inicializar();

  @override
  Future<List<Predio>> obtenerPredios() => localDataSource.obtenerPredios();

  @override
  Future<List<Hato>> obtenerHatos() => localDataSource.obtenerHatos();

  @override
  Future<List<Animal>> obtenerAnimales({
    String? consulta,
    String? estadoSync,
  }) => localDataSource.obtenerAnimales(
    consulta: consulta,
    estadoSync: estadoSync,
  );

  @override
  Stream<List<Animal>> observarAnimales() => localDataSource.observarAnimales();

  @override
  Future<Animal> crearAnimal(Animal animal) =>
      localDataSource.crearAnimal(AnimalModel.fromEntity(animal));

  @override
  Future<int> crearAnimalesEnLote(List<Animal> animales) => localDataSource
      .crearAnimalesEnLote(animales.map(AnimalModel.fromEntity).toList());

  @override
  Future<Animal> actualizarAnimal(Animal animal) =>
      localDataSource.actualizarAnimal(AnimalModel.fromEntity(animal));

  @override
  Future<void> eliminarAnimal(String idAnimal) =>
      localDataSource.eliminarAnimal(idAnimal);

  @override
  Future<int> sincronizarPendientes() =>
      localDataSource.sincronizarPendientes();

  @override
  Future<List<Animal>> obtenerPendientesSync() =>
      localDataSource.obtenerPendientesSync();

  @override
  Future<void> confirmarPushExitoso(List<Animal> confirmados) => localDataSource
      .confirmarPushExitoso(confirmados.map(AnimalModel.fromEntity).toList());

  @override
  Future<int> aplicarCambiosPull(List<Animal> remotos) => localDataSource
      .aplicarCambiosPull(remotos.map(AnimalModel.fromEntity).toList());

  @override
  Future<int> obtenerLastSyncMs() => localDataSource.obtenerLastSyncMs();

  @override
  Future<void> guardarLastSyncMs(int epochMs) =>
      localDataSource.guardarLastSyncMs(epochMs);

  @override
  Future<void> cerrar() => localDataSource.cerrar();

  @override
  Future<List<RegistroPeso>> obtenerHistorialPeso(String idAnimalFK) =>
      localDataSource.obtenerHistorialPeso(idAnimalFK);

  @override
  Future<RegistroPeso> agregarRegistroPeso(RegistroPeso registro) =>
      localDataSource.agregarRegistroPeso(
        RegistroPesoModel.fromEntity(registro),
      );

  @override
  Future<void> eliminarRegistroPeso(String idRegistro) =>
      localDataSource.eliminarRegistroPeso(idRegistro);
}
