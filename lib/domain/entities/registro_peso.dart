import 'package:equatable/equatable.dart';

/// Un pesaje puntual de un bovino, parte de su historial de peso (RF-09).
class RegistroPeso extends Equatable {
  const RegistroPeso({
    required this.idRegistro,
    required this.idAnimalFK,
    required this.fecha,
    required this.pesoKg,
  });

  final String idRegistro;
  final String idAnimalFK;
  final DateTime fecha;
  final double pesoKg;

  @override
  List<Object?> get props => [idRegistro, idAnimalFK, fecha, pesoKg];
}
