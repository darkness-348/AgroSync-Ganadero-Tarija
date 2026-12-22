import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';

import '../../domain/entities/animal.dart';

/// Exportación del listado de bovinos a PDF o CSV (RF-10). Útil para compartir
/// el inventario con el veterinario o acreditarlo ante SENASAG, sin depender
/// de conectividad: opera siempre sobre los datos ya cargados en memoria.
///
/// La construcción del documento (testeable sin canales de plataforma) está
/// separada de la acción de compartir/imprimir (que sí requiere el SO real).
class ExportadorAnimales {
  const ExportadorAnimales._();

  static const _encabezados = [
    'Caravana',
    'Raza',
    'Sexo',
    'Peso (kg)',
    'Estado',
    'Hato',
    'Notas',
  ];

  static String _fecha(DateTime fecha) =>
      '${fecha.day.toString().padLeft(2, '0')}/${fecha.month.toString().padLeft(2, '0')}/${fecha.year}';

  static List<String> _fila(Animal a, String Function(Animal) nombreHato) => [
        a.numeroCaravana,
        a.raza,
        a.sexo,
        a.pesoActualKg.toStringAsFixed(1),
        a.estado,
        nombreHato(a),
        a.notas ?? '',
      ];

  /// Construye el documento PDF tabulado del hato (no toca el SO; testeable).
  static pw.Document construirPdf(
    List<Animal> animales,
    String Function(Animal) nombreHato,
  ) {
    final doc = pw.Document();
    final filas = animales.map((a) => _fila(a, nombreHato)).toList();

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4.landscape,
        header: (context) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(
              'AgroSync Ganadero Tarija - Inventario bovino',
              style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold),
            ),
            pw.Text(
              'Generado el ${_fecha(DateTime.now())} - ${animales.length} animales',
              style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey700),
            ),
            pw.SizedBox(height: 10),
          ],
        ),
        build: (context) => [
          pw.TableHelper.fromTextArray(
            headers: _encabezados,
            data: filas,
            headerStyle: pw.TextStyle(
              fontWeight: pw.FontWeight.bold,
              fontSize: 10,
              color: PdfColors.white,
            ),
            headerDecoration: const pw.BoxDecoration(color: PdfColors.black),
            cellStyle: const pw.TextStyle(fontSize: 9),
            cellAlignment: pw.Alignment.centerLeft,
            border: pw.TableBorder.all(color: PdfColors.grey400, width: 0.5),
          ),
        ],
      ),
    );
    return doc;
  }

  /// Construye el CSV (UTF-8 con BOM) como texto plano (no toca el SO; testeable).
  static String construirCsv(
    List<Animal> animales,
    String Function(Animal) nombreHato,
  ) {
    String escapar(String valor) => '"${valor.replaceAll('"', '""')}"';

    final buffer = StringBuffer();
    buffer.writeln(_encabezados.map(escapar).join(','));
    for (final a in animales) {
      buffer.writeln(_fila(a, nombreHato).map(escapar).join(','));
    }
    return buffer.toString();
  }

  /// Abre el diálogo de impresión/guardado nativo con el PDF del hato.
  static Future<void> exportarPdf(
    List<Animal> animales,
    String Function(Animal) nombreHato,
  ) async {
    final doc = construirPdf(animales, nombreHato);
    await Printing.layoutPdf(
      onLayout: (format) async => doc.save(),
      name: 'inventario_agrosync_${DateTime.now().millisecondsSinceEpoch}.pdf',
    );
  }

  /// Comparte un CSV del listado (se abre directamente en Excel/Sheets/LibreOffice).
  static Future<void> exportarCsv(
    List<Animal> animales,
    String Function(Animal) nombreHato,
  ) async {
    final csv = construirCsv(animales, nombreHato);
    // BOM UTF-8: evita que Excel muestre mal las tildes/eñes al abrir el CSV.
    final bytes = Uint8List.fromList([0xEF, 0xBB, 0xBF, ...csv.codeUnits]);
    final nombreArchivo =
        'inventario_agrosync_${DateTime.now().millisecondsSinceEpoch}.csv';

    await SharePlus.instance.share(
      ShareParams(
        files: [XFile.fromData(bytes, mimeType: 'text/csv', name: nombreArchivo)],
        fileNameOverrides: [nombreArchivo],
      ),
    );
  }
}
