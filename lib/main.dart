import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'bloc/agro_bloc.dart';
import 'bloc/agro_event.dart';
import 'data/agro_repository.dart';
import 'data/repository_factory.dart';
import 'screens/home_shell.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(AgroSyncApp(repository: crearAgroRepositoryPorDefecto()));
}

class AgroSyncApp extends StatelessWidget {
  const AgroSyncApp({super.key, required this.repository});

  final AgroRepository repository;

  @override
  Widget build(BuildContext context) {
    final esquema = ColorScheme.fromSeed(
      seedColor: const Color(0xFF245238),
      contrastLevel: 0.5,
      brightness: Brightness.light,
    );

    return BlocProvider<AgroBloc>(
      create: (_) =>
          AgroBloc(repository: repository)
            ..add(const CargarDatosInicialesEvent()),
      child: MaterialApp(
        title: 'AgroSync Ganadero Tarija',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: esquema,
          scaffoldBackgroundColor: const Color(0xFFF3F5EF),
          inputDecorationTheme: InputDecorationTheme(
            filled: true,
            fillColor: esquema.surface,
            border: const OutlineInputBorder(
              borderRadius: BorderRadius.all(Radius.circular(12)),
            ),
            errorMaxLines: 3,
          ),
          appBarTheme: AppBarTheme(
            backgroundColor: esquema.primary,
            foregroundColor: esquema.onPrimary,
            elevation: 0,
          ),
        ),
        home: const HomeShell(),
      ),
    );
  }
}
