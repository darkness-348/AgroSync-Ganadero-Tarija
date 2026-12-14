import 'dart:isolate';

/// Ejecuta cálculo intensivo de CPU en un Isolate paralelo real (Dart 3 Isolate.run).
Future<R> ejecutarEnIsolate<Q, R>(R Function(Q) tarea, Q parametro) {
  return Isolate.run(() => tarea(parametro));
}
