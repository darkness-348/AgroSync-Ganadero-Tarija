import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'core/di/injection_container.dart';
import 'core/theme/app_theme.dart';
import 'domain/repositories/agro_repository.dart';
import 'presentation/bloc/agro_bloc.dart';
import 'presentation/bloc/agro_event.dart';
import 'presentation/screens/home_shell.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    AgroSyncApp(repository: InjectionContainer.crearRepositoryPorDefecto()),
  );
}

class AgroSyncApp extends StatelessWidget {
  const AgroSyncApp({super.key, required this.repository});

  final AgroRepository repository;

  @override
  Widget build(BuildContext context) {
    return RepositoryProvider<AgroRepository>.value(
      value: repository,
      child: BlocProvider<AgroBloc>(
        create: (_) => InjectionContainer.crearAgroBloc(repository: repository)
          ..add(const CargarDatosInicialesEvent()),
        child: MaterialApp(
          title: 'AgroSync Ganadero Tarija',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.claro(),
          home: const HomeShell(),
        ),
      ),
    );
  }
}
