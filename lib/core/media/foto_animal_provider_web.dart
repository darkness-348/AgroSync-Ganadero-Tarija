import 'dart:convert';

import 'package:flutter/widgets.dart';

/// Resuelve la foto adjunta de un bovino en Flutter Web: siempre un data URI en base64
/// (no existe sistema de archivos persistente accesible desde el navegador).
ImageProvider? fotoAnimalProvider(String? fotoPath) {
  if (fotoPath == null || fotoPath.isEmpty) return null;
  if (!fotoPath.startsWith('data:')) return null;
  final base64Str = fotoPath.substring(fotoPath.indexOf(',') + 1);
  return MemoryImage(base64Decode(base64Str));
}
