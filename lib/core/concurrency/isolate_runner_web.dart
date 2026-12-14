import 'package:flutter/foundation.dart';

/// En Web utiliza compute() de Flutter para mantener compatibilidad sin dart:isolate.
Future<R> ejecutarEnIsolate<Q, R>(R Function(Q) tarea, Q parametro) {
  return compute(tarea, parametro);
}
