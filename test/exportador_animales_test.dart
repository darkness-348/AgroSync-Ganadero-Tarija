import 'package:agrosync_ganadero_tarija/core/export/exportador_animales.dart';
import 'package:agrosync_ganadero_tarija/domain/entities/animal.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ExportadorAnimales (RF-10) — construcción de PDF y CSV', () {
    final animales = [
      Animal(
        idAnimal: 'ani-exp-01',
        idHatoFK: 'hato-norte-01',
        numeroCaravana: 'TJ-EXP-01',
        raza: 'Nelore',
        sexo: 'Macho',
        fechaNacimiento: DateTime(2023, 1, 1),
        pesoActualKg: 410.5,
        fechaActualizacion: DateTime.now(),
        notas: 'Vacuna "aftosa" aplicada',
      ),
      Animal(
        idAnimal: 'ani-exp-02',
        idHatoFK: 'hato-norte-01',
        numeroCaravana: 'TJ-EXP-02',
        raza: 'Brahman',
        sexo: 'Hembra',
        fechaNacimiento: DateTime(2023, 1, 1),
        pesoActualKg: 320.0,
        fechaActualizacion: DateTime.now(),
      ),
    ];

    String nombreHato(Animal a) => 'Potrero Norte';

    test('construirCsv incluye encabezado y una fila por animal', () {
      final csv = ExportadorAnimales.construirCsv(animales, nombreHato);
      final lineas = csv.trim().split('\n');
      expect(lineas, hasLength(3));
      expect(lineas.first, contains('Caravana'));
      expect(lineas[1], contains('TJ-EXP-01'));
      expect(lineas[2], contains('TJ-EXP-02'));
    });

    test('construirCsv escapa comillas dobles dentro de las notas', () {
      final csv = ExportadorAnimales.construirCsv(animales, nombreHato);
      expect(csv, contains('Vacuna ""aftosa"" aplicada'));
    });

    test('construirCsv usa cadena vacía cuando el animal no tiene notas', () {
      final csv = ExportadorAnimales.construirCsv(animales, nombreHato);
      final lineaSinNotas = csv
          .trim()
          .split('\n')
          .firstWhere((l) => l.contains('TJ-EXP-02'));
      expect(lineaSinNotas.trim().endsWith(',""'), isTrue);
    });

    test('construirPdf genera un documento con bytes no vacíos', () async {
      final doc = ExportadorAnimales.construirPdf(animales, nombreHato);
      final bytes = await doc.save();
      expect(bytes, isNotEmpty);
      // Firma de archivo PDF: "%PDF-"
      expect(String.fromCharCodes(bytes.take(5)), '%PDF-');
    });

    test('construirPdf no falla con una lista vacía de animales', () async {
      final doc = ExportadorAnimales.construirPdf([], nombreHato);
      final bytes = await doc.save();
      expect(bytes, isNotEmpty);
    });
  });
}
