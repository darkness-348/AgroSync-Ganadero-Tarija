import '../models/animal.dart';
import '../models/hato.dart';
import '../models/predio.dart';

/// Contrato de repositorio local (Offline-First) consumido exclusivamente por el BLoC (UDF).
abstract class AgroRepository {
  Future<void> inicializar();

  Future<List<Predio>> obtenerPredios();

  Future<List<Hato>> obtenerHatos();

  Future<List<Animal>> obtenerAnimales({
    String? consulta,
    String? estadoSync,
  });

  Future<Animal> crearAnimal(Animal animal);

  Future<Animal> actualizarAnimal(Animal animal);

  Future<void> eliminarAnimal(String idAnimal);

  Future<int> sincronizarPendientes();

  Future<void> cerrar();
}

/// Datos iniciales del contexto ganadero de Tarija (Actividad 3) sembrados solo en la primera creación.
class DatosSemillaAgroSync {
  static const String idUsuarioBase = 'usr-tarija-001';

  static final DateTime _fechaBase = DateTime(2026, 12, 1, 8, 30);

  static Map<String, Object?> usuarioInicial() => {
        'idUsuario': idUsuarioBase,
        'nombreCompleto': 'Douglas Salinas Prudencio',
        'rol': 'Ganadero',
        'telefono': '72900112',
        'estadoSync': 'SINCRONIZADO',
        'fechaActualizacion': _fechaBase.toIso8601String(),
      };

  static List<Predio> prediosIniciales() => [
        Predio(
          idPredio: 'pred-palmar-01',
          idUsuarioFK: idUsuarioBase,
          nombre: 'Estancia El Palmar',
          ubicacion: 'Villa Montes – Chaco Tarijeño',
          tipoActividad: 'Ganadero',
          estadoSync: 'SINCRONIZADO',
          fechaActualizacion: _fechaBase,
        ),
        Predio(
          idPredio: 'pred-concepcion-02',
          idUsuarioFK: idUsuarioBase,
          nombre: 'Finca La Concepción',
          ubicacion: 'Uriondo – Valle Central',
          tipoActividad: 'Mixto',
          estadoSync: 'SINCRONIZADO',
          fechaActualizacion: _fechaBase,
        ),
      ];

  static List<Hato> hatosIniciales() => [
        Hato(
          idHato: 'hato-norte-01',
          idPredioFK: 'pred-palmar-01',
          nombre: 'Potrero Norte – Engorde',
          capacidadMaxima: 80,
          estadoSync: 'SINCRONIZADO',
          fechaActualizacion: _fechaBase,
        ),
        Hato(
          idHato: 'hato-sur-02',
          idPredioFK: 'pred-palmar-01',
          nombre: 'Potrero Sur – Cría',
          capacidadMaxima: 60,
          estadoSync: 'SINCRONIZADO',
          fechaActualizacion: _fechaBase,
        ),
        Hato(
          idHato: 'hato-valle-03',
          idPredioFK: 'pred-concepcion-02',
          nombre: 'Corral Valle – Sinergia Vid',
          capacidadMaxima: 40,
          estadoSync: 'SINCRONIZADO',
          fechaActualizacion: _fechaBase,
        ),
      ];

  static List<Animal> animalesIniciales() => [
        Animal(
          idAnimal: 'ani-001',
          idHatoFK: 'hato-norte-01',
          numeroCaravana: 'TJ-001',
          raza: 'Nelore',
          sexo: 'Macho',
          fechaNacimiento: DateTime(2024, 5, 14),
          pesoActualKg: 425.5,
          estado: 'Activo',
          estadoSync: 'PENDIENTE',
          fechaActualizacion: _fechaBase,
        ),
        Animal(
          idAnimal: 'ani-002',
          idHatoFK: 'hato-sur-02',
          numeroCaravana: 'TJ-002',
          raza: 'Brahman',
          sexo: 'Hembra',
          fechaNacimiento: DateTime(2023, 11, 20),
          pesoActualKg: 380.0,
          estado: 'Activo',
          estadoSync: 'SINCRONIZADO',
          fechaActualizacion: _fechaBase,
        ),
        Animal(
          idAnimal: 'ani-003',
          idHatoFK: 'hato-valle-03',
          numeroCaravana: 'TJ-003',
          raza: 'Criollo Chaqueño',
          sexo: 'Hembra',
          fechaNacimiento: DateTime(2024, 2, 8),
          pesoActualKg: 342.0,
          estado: 'Activo',
          estadoSync: 'PENDIENTE',
          fechaActualizacion: _fechaBase,
        ),
      ];
}
