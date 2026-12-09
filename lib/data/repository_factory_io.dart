import 'agro_repository.dart';
import 'sqlite_agro_repository.dart';

AgroRepository crearAgroRepositoryPorDefecto() => SqliteAgroRepository();
