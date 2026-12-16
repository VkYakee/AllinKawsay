import 'timing_letra.dart';
import 'timing_zampona.dart';
import 'timing_numerofonia.dart';

class TimingCancion {
  final List<TimingLetra> letras;
  final List<TimingZampona> zampona;
  final List<TimingNumerofonia> tabla;
  final Duration duracionTotal;

  const TimingCancion({
    this.letras = const [],
    this.zampona = const [],
    this.tabla = const [],
    this.duracionTotal = Duration.zero,
  });

  bool get estaVacio => letras.isEmpty && zampona.isEmpty && tabla.isEmpty;

  TimingCancion copyWith({
    List<TimingLetra>? letras,
    List<TimingZampona>? zampona,
    List<TimingNumerofonia>? tabla,
    Duration? duracionTotal,
  }) {
    return TimingCancion(
      letras: letras ?? this.letras,
      zampona: zampona ?? this.zampona,
      tabla: tabla ?? this.tabla,
      duracionTotal: duracionTotal ?? this.duracionTotal,
    );
  }
}
