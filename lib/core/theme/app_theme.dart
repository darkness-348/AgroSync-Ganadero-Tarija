import 'package:material_ui/material_ui.dart';

/// Configuración centralizada del tema Material 3 de alto contraste para trabajo en campo (RNF-01).
class AppTheme {
  static ThemeData claro() {
    final esquema = ColorScheme.fromSeed(
      seedColor: const Color(0xFF245238),
      contrastLevel: 0.5,
      brightness: Brightness.light,
    );

    return ThemeData(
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
    );
  }
}
