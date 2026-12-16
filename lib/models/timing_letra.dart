import 'package:flutter/foundation.dart';

@immutable
class TimingLetra {
  final String id;
  final String texto;
  final Duration inicio;
  final Duration fin;
  final int lineaIndex;
  final int? estrofaIndex;

  const TimingLetra({
    required this.id,
    required this.texto,
    required this.inicio,
    required this.fin,
    required this.lineaIndex,
    this.estrofaIndex,
  });

  Duration get duracion => fin - inicio;

  TimingLetra copyWith({
    String? id,
    String? texto,
    Duration? inicio,
    Duration? fin,
    int? lineaIndex,
    int? estrofaIndex,
  }) {
    return TimingLetra(
      id: id ?? this.id,
      texto: texto ?? this.texto,
      inicio: inicio ?? this.inicio,
      fin: fin ?? this.fin,
      lineaIndex: lineaIndex ?? this.lineaIndex,
      estrofaIndex: estrofaIndex ?? this.estrofaIndex,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'texto': texto,
        'inicioMs': inicio.inMilliseconds,
        'finMs': fin.inMilliseconds,
        'lineaIndex': lineaIndex,
        'estrofaIndex': estrofaIndex,
      };

  factory TimingLetra.fromJson(Map<String, dynamic> json) => TimingLetra(
        id: json['id'] as String,
        texto: json['texto'] as String,
        inicio: Duration(milliseconds: json['inicioMs'] as int),
        fin: Duration(milliseconds: json['finMs'] as int),
        lineaIndex: json['lineaIndex'] as int,
        estrofaIndex: json['estrofaIndex'] as int?,
      );
}
