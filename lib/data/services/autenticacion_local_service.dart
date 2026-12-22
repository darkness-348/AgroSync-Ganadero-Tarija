import '../../domain/entities/usuario_sesion.dart';

class AutenticacionLocalService {
  const AutenticacionLocalService();

  static const UsuarioSesion adminDemo = UsuarioSesion(
    idUsuario: 'usr-admin-tarija-01',
    nombreCompleto: 'Ing. Douglas Salinas Prudencio',
    correo: 'admin@agrosync.bo',
    rol: RolUsuario.administrador,
    predioAsignado: 'Estancia El Palmar – Valle Central Tarija',
  );

  static const UsuarioSesion operarioDemo = UsuarioSesion(
    idUsuario: 'usr-operario-tarija-02',
    nombreCompleto: 'Carlos Méndez Rojas',
    correo: 'operario@agrosync.bo',
    rol: RolUsuario.operario,
    predioAsignado: 'Estancia El Palmar – Corral Norte',
  );

  static const Map<String, ({String password, UsuarioSesion usuario})>
  _cuentas = {
    'admin@agrosync.bo': (password: 'admin123', usuario: adminDemo),
    'operario@agrosync.bo': (password: 'campo123', usuario: operarioDemo),
  };

  UsuarioSesion? autenticar({
    required String correo,
    required String password,
  }) {
    final clave = correo.trim().toLowerCase();
    final registro = _cuentas[clave];
    if (registro == null) return null;
    if (registro.password != password) return null;
    return registro.usuario;
  }
}

