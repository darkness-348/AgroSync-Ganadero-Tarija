import 'dart:convert';
import 'dart:io';

import 'package:flutter/widgets.dart';

/// Resuelve la foto adjunta de un bovino en Android/iOS/Desktop: ruta de archivo local
/// (guardada por image_picker) o, si viene de un pull Web, un data URI en base64.
ImageProvider? fotoAnimalProvider(String? fotoPath) {
  if (fotoPath == null || fotoPath.isEmpty) return null;
  if (fotoPath.startsWith('data:')) {
    final base64Str = fotoPath.substring(fotoPath.indexOf(',') + 1);
    return MemoryImage(base64Decode(base64Str));
  }
  final archivo = File(fotoPath);
  if (!archivo.existsSync()) return null;
  return FileImage(archivo);
}
