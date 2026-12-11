import '../../data/datasources/banco_protocolos_ganaderos.dart';
import '../../data/datasources/datasource_factory.dart';
import '../../data/repositories/agro_repository_impl.dart';
import '../../domain/entities/protocolo_recall.dart';
import '../../domain/repositories/agro_repository.dart';
import '../../domain/usecases/actualizar_animal_usecase.dart';
import '../../domain/usecases/cargar_inventario_usecase.dart';
import '../../domain/usecases/crear_animal_usecase.dart';
import '../../domain/usecases/eliminar_animal_usecase.dart';
import '../../domain/usecases/obtener_animales_usecase.dart';
import '../../domain/usecases/sincronizar_pendientes_usecase.dart';
import '../../presentation/bloc/agro_bloc.dart';

/// Contenedor de Inyección de Dependencias (Composition Root de Clean Architecture).
/// Ensambla DataSource -> RepositoryImpl -> UseCases -> AgroBloc.
class InjectionContainer {
  static AgroRepository crearRepositoryPorDefecto() {
    final dataSource = crearLocalDataSourcePorDefecto();
    return AgroRepositoryImpl(localDataSource: dataSource);
  }

  static AgroBloc crearAgroBloc({
    required AgroRepository repository,
    List<ProtocoloRecall> protocolos = bancoProtocolosGanaderos,
  }) {
    return AgroBloc(
      cargarInventario: CargarInventarioUseCase(repository),
      obtenerAnimales: ObtenerAnimalesUseCase(repository),
      crearAnimal: CrearAnimalUseCase(repository),
      actualizarAnimal: ActualizarAnimalUseCase(repository),
      eliminarAnimal: EliminarAnimalUseCase(repository),
      sincronizarPendientes: SincronizarPendientesUseCase(repository),
      protocolos: protocolos,
    );
  }
}
