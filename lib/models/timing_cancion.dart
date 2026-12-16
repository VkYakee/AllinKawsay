import 'timing_letra.dart';
import 'timing_zampona.dart';

class TimingCancion {
  final List<TimingLetra> letras;
  final List<TimingZampona> zampona;
  final Duration duracionTotal;

  const TimingCancion({
    this.letras = const [],
    this.zampona = const [],
    this.duracionTotal = Duration.zero,
  });

  bool get estaVacio => letras.isEmpty && zampona.isEmpty;

  TimingCancion copyWith({
    List<TimingLetra>? letras,
    List<TimingZampona>? zampona,
    Duration? duracionTotal,
  }) {
    return TimingCancion(
      letras: letras ?? this.letras,
      zampona: zampona ?? this.zampona,
      duracionTotal: duracionTotal ?? this.duracionTotal,
    );
  }
}
