import 'package:equatable/equatable.dart';

enum RolUsuario { administrador, operario }

class UsuarioSesion extends Equatable {
  const UsuarioSesion({
    required this.idUsuario,
    required this.nombreCompleto,
    required this.correo,
    required this.rol,
    required this.predioAsignado,
  });

  final String idUsuario;
  final String nombreCompleto;
  final String correo;
  final RolUsuario rol;
  final String predioAsignado;

  bool get esAdministrador => rol == RolUsuario.administrador;
  bool get puedeEliminar => esAdministrador;
  bool get puedeExportarReportes => esAdministrador;
  bool get puedeAccederConcurrenciaAdmin => esAdministrador;

  String get etiquetaRol =>
      esAdministrador ? 'Administrador' : 'Operario de Campo';

  @override
  List<Object?> get props => [
    idUsuario,
    nombreCompleto,
    correo,
    rol,
    predioAsignado,
  ];
}

