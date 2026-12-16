import 'package:flutter/foundation.dart';

@immutable
class TimingZampona {
  final String id;
  final String notaId;
  final int fila;
  final int posicion;
  final Duration inicio;
  final Duration fin;
  final double velocity;

  const TimingZampona({
    required this.id,
    required this.notaId,
    required this.fila,
    required this.posicion,
    required this.inicio,
    required this.fin,
    this.velocity = 0.7,
  });

  Duration get duracion => fin - inicio;

  TimingZampona copyWith({
    Duration? inicio,
    Duration? fin,
    double? velocity,
  }) {
    return TimingZampona(
      id: id,
      notaId: notaId,
      fila: fila,
      posicion: posicion,
      inicio: inicio ?? this.inicio,
      fin: fin ?? this.fin,
      velocity: velocity ?? this.velocity,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'notaId': notaId,
        'fila': fila,
        'posicion': posicion,
        'inicioMs': inicio.inMilliseconds,
        'finMs': fin.inMilliseconds,
        'velocity': velocity,
      };

  factory TimingZampona.fromJson(Map<String, dynamic> json) =>
      TimingZampona(
        id: json['id'] as String,
        notaId: json['notaId'] as String,
        fila: json['fila'] as int,
        posicion: json['posicion'] as int,
        inicio: Duration(milliseconds: json['inicioMs'] as int),
        fin: Duration(milliseconds: json['finMs'] as int),
        velocity: (json['velocity'] as num?)?.toDouble() ?? 0.7,
      );
}
