import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'core/di/injection_container.dart';
import 'core/theme/app_theme.dart';
import 'domain/entities/usuario_sesion.dart';
import 'domain/repositories/agro_repository.dart';
import 'presentation/bloc/agro_bloc.dart';
import 'presentation/bloc/agro_event.dart';
import 'presentation/screens/home_shell.dart';
import 'presentation/screens/login_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    AgroSyncApp(repository: InjectionContainer.crearRepositoryPorDefecto()),
  );
}

class AgroSyncApp extends StatefulWidget {
  const AgroSyncApp({
    super.key,
    required this.repository,
    this.usuarioInicial,
  });

  final AgroRepository repository;
  final UsuarioSesion? usuarioInicial;

  @override
  State<AgroSyncApp> createState() => _AgroSyncAppState();
}

class _AgroSyncAppState extends State<AgroSyncApp> {
  late UsuarioSesion? _usuarioActivo = widget.usuarioInicial;

  @override
  Widget build(BuildContext context) {
    return RepositoryProvider<AgroRepository>.value(
      value: widget.repository,
      child: BlocProvider<AgroBloc>(
        create: (_) => InjectionContainer.crearAgroBloc(
          repository: widget.repository,
        )..add(const CargarDatosInicialesEvent()),
        child: MaterialApp(
          title: 'AgroSync Ganadero Tarija',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.claro(),
          home: _usuarioActivo == null
              ? LoginScreen(
                  onAutenticado: (usuario) =>
                      setState(() => _usuarioActivo = usuario),
                )
              : HomeShell(
                  usuario: _usuarioActivo!,
                  onCerrarSesion: () => setState(() => _usuarioActivo = null),
                ),
        ),
      ),
    );
  }
}
