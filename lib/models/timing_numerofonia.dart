import 'package:flutter/foundation.dart';

@immutable
class TimingNumerofonia {
  final String id;
  final int estrofa;
  final int columna;
  final bool esFila7;
  final int notaIndex;
  final Duration inicio;
  final Duration fin;

  const TimingNumerofonia({
    required this.id,
    required this.estrofa,
    required this.columna,
    required this.esFila7,
    required this.notaIndex,
    required this.inicio,
    required this.fin,
  });

  TimingNumerofonia copyWith({Duration? inicio, Duration? fin}) =>
      TimingNumerofonia(
        id: id, estrofa: estrofa, columna: columna, esFila7: esFila7,
        notaIndex: notaIndex, inicio: inicio ?? this.inicio,
        fin: fin ?? this.fin,
      );

  Map<String, dynamic> toJson() => {
    'id': id, 'estrofa': estrofa, 'columna': columna,
    'esFila7': esFila7, 'notaIndex': notaIndex,
    'inicioMs': inicio.inMilliseconds, 'finMs': fin.inMilliseconds,
  };

  factory TimingNumerofonia.fromJson(Map<String, dynamic> json) =>
      TimingNumerofonia(
        id: json['id'] as String,
        estrofa: (json['estrofa'] as num).toInt(),
        columna: (json['columna'] as num).toInt(),
        esFila7: json['esFila7'] as bool,
        notaIndex: (json['notaIndex'] as num).toInt(),
        inicio: Duration(milliseconds: (json['inicioMs'] as num).toInt()),
        fin: Duration(milliseconds: (json['finMs'] as num).toInt()),
      );
}
