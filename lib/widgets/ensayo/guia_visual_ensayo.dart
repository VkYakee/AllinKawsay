import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../data/zampona_catalogo.dart';
import '../../models/zampona_nota.dart';
import '../../models/timing_numerofonia.dart';
import '../../models/timing_zampona.dart';
import '../../theme/colors.dart';

/// Guía de práctica inspirada en la referencia: carriles de timing separados
/// y una zampoña que identifica la nota activa.
class GuiaVisualEnsayo extends StatelessWidget {
  final List<TimingZampona> zampona;
  final List<TimingNumerofonia> tabla;
  final Duration posicion;
  final Duration duracion;
  final String? notaActiva;
  final void Function(ZamponaNota)? onTapNota;

  const GuiaVisualEnsayo({
    super.key, required this.zampona, required this.tabla,
    required this.posicion, required this.duracion, required this.notaActiva,
    this.onTapNota,
  });

  @override
  Widget build(BuildContext context) {
    final coincidentes = zamponaNotas.where((n) => n.id == notaActiva).toList();
    final nota = coincidentes.isEmpty ? null : coincidentes.first;
    final numero = nota?.posicion;
    final fila = nota?.fila;
    final flecha = fila == 7 ? '↑' : fila == 6 ? '↓' : '—';

    return Column(mainAxisSize: MainAxisSize.min, children: [
      Container(
        height: 104,
        margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        padding: const EdgeInsets.fromLTRB(10, 8, 10, 6),
        decoration: BoxDecoration(
          color: const Color(0xFF062C27), borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.dorado.withOpacity(0.28)),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('SECUENCIA · TABLA / ZAMPOÑA',
              style: TextStyle(color: Color(0xFFE8D7A4), fontSize: 9,
                  fontWeight: FontWeight.w800, letterSpacing: 1.1)),
          const SizedBox(height: 5),
          Expanded(child: CustomPaint(
            painter: _CarrilesEnsayoPainter(
              zampona: zampona, tabla: tabla,
              posicionMs: posicion.inMilliseconds, duracionMs: duracion.inMilliseconds,
            ),
            child: const SizedBox.expand(),
          )),
          const Row(children: [
            _Leyenda(color: Color(0xFFE76B9B), texto: 'Numerofonía'),
            SizedBox(width: 12),
            _Leyenda(color: Color(0xFF63B9E8), texto: 'Zampoña'),
          ]),
        ]),
      ),
      Container(
        margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        decoration: BoxDecoration(
          color: const Color(0xFF062C27), borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.dorado.withOpacity(0.22)),
        ),
        child: Row(children: [
          Expanded(child: _ZamponaTubos(notaActiva: notaActiva, onTapNota: onTapNota)),
          const SizedBox(width: 10),
          Container(
            width: 76, padding: const EdgeInsets.symmetric(vertical: 8),
            decoration: BoxDecoration(
              color: nota == null ? Colors.white.withOpacity(0.06) : const Color(0xFF174A3D),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.dorado.withOpacity(0.35)),
            ),
            child: Column(children: [
              Text(numero?.toString() ?? '—',
                  style: const TextStyle(color: Color(0xFFFFD66B),
                      fontSize: 34, fontWeight: FontWeight.w900, height: 1)),
              Text(flecha, style: const TextStyle(color: Colors.white,
                  fontSize: 22, fontWeight: FontWeight.bold, height: 1)),
              Text(nota == null ? 'ESPERA' : 'SOPLA',
                  style: const TextStyle(color: Colors.white, fontSize: 9,
                      fontWeight: FontWeight.w800, letterSpacing: 1)),
              if (nota != null) Text('FILA $fila', style: const TextStyle(
                  color: Color(0xFFD6C9A6), fontSize: 8)),
            ]),
          ),
        ]),
      ),
    ]);
  }
}

class _Leyenda extends StatelessWidget {
  final Color color;
  final String texto;
  const _Leyenda({required this.color, required this.texto});
  @override
  Widget build(BuildContext context) => Row(mainAxisSize: MainAxisSize.min, children: [
    Container(width: 7, height: 7, decoration: BoxDecoration(
        color: color, borderRadius: BorderRadius.circular(2))),
    const SizedBox(width: 4),
    Text(texto, style: const TextStyle(color: Colors.white70, fontSize: 8)),
  ]);
}

class _CarrilesEnsayoPainter extends CustomPainter {
  final List<TimingZampona> zampona;
  final List<TimingNumerofonia> tabla;
  final int posicionMs;
  final int duracionMs;
  _CarrilesEnsayoPainter({required this.zampona, required this.tabla,
      required this.posicionMs, required this.duracionMs});

  @override
  void paint(Canvas canvas, Size size) {
    const ventanaMs = 10000.0;
    final inicio = math.max(0.0, posicionMs - 2000.0).toDouble();
    final fin = math.min(duracionMs.toDouble(), inicio + ventanaMs).toDouble();
    final rango = math.max(1.0, fin - inicio).toDouble();
    final cursorX = ((posicionMs - inicio) / rango * size.width).clamp(0.0, size.width).toDouble();
    final fondo = Paint()..color = Colors.white.withOpacity(0.10);
    final tablaPaint = Paint()..color = const Color(0xFFE76B9B);
    final zamponaPaint = Paint()..color = const Color(0xFF63B9E8);
    final cursorPaint = Paint()..color = const Color(0xFFFFD66B)..strokeWidth = 1.5;

    for (final y in [size.height * 0.30, size.height * 0.76]) {
      canvas.drawRRect(RRect.fromRectAndRadius(
          Rect.fromLTWH(0, y - 5, size.width, 10), const Radius.circular(4)), fondo);
    }
    for (final item in tabla) {
      final a = item.inicio.inMilliseconds.toDouble();
      final b = item.fin.inMilliseconds.toDouble();
      if (b < inicio || a > fin) continue;
      final x = ((a - inicio) / rango * size.width).clamp(0.0, size.width).toDouble();
      final right = ((b - inicio) / rango * size.width).clamp(0.0, size.width).toDouble();
      final rect = Rect.fromLTRB(x, size.height * 0.30 - 5,
          math.max(x + 3, right).toDouble(), size.height * 0.30 + 5);
      canvas.drawRRect(RRect.fromRectAndRadius(rect, const Radius.circular(3)), tablaPaint);
    }
    for (final item in zampona) {
      final a = item.inicio.inMilliseconds.toDouble();
      final b = item.fin.inMilliseconds.toDouble();
      if (b < inicio || a > fin) continue;
      final x = ((a - inicio) / rango * size.width).clamp(0.0, size.width);
      final right = ((b - inicio) / rango * size.width).clamp(0.0, size.width);
      final rect = Rect.fromLTRB(x, size.height * 0.76 - 5,
          math.max(x + 3, right), size.height * 0.76 + 5);
      canvas.drawRRect(RRect.fromRectAndRadius(rect, const Radius.circular(3)), zamponaPaint);
    }
    canvas.drawLine(Offset(cursorX, 0), Offset(cursorX, size.height), cursorPaint);
    _drawLabel(canvas, 'TABLA', const Offset(0, 0));
    _drawLabel(canvas, 'ZAMPOÑA', Offset(0, size.height * 0.49));
  }

  void _drawLabel(Canvas canvas, String text, Offset offset) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: const TextStyle(color: Colors.white70,
          fontSize: 7, fontWeight: FontWeight.w700)),
      textDirection: TextDirection.ltr,
    )..layout();
    painter.paint(canvas, offset);
  }

  @override
  bool shouldRepaint(covariant _CarrilesEnsayoPainter oldDelegate) =>
      oldDelegate.posicionMs != posicionMs || oldDelegate.duracionMs != duracionMs ||
      oldDelegate.zampona != zampona || oldDelegate.tabla != tabla;
}

class _ZamponaTubos extends StatelessWidget {
  final String? notaActiva;
  final void Function(ZamponaNota)? onTapNota;
  const _ZamponaTubos({required this.notaActiva, this.onTapNota});

  @override
  Widget build(BuildContext context) => Column(mainAxisSize: MainAxisSize.min, children: [
    _fila(7),
    const SizedBox(height: 5),
    Container(height: 4, decoration: BoxDecoration(color: const Color(0xFF3B2413),
        borderRadius: BorderRadius.circular(3))),
    const SizedBox(height: 5),
    _fila(6),
  ]);

  Widget _fila(int fila) {
    final notas = zamponaNotas.where((n) => n.fila == fila).toList();
    return Row(mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end, children: [
      for (final nota in notas)
        Expanded(child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 1.5),
          child: GestureDetector(
            onTap: onTapNota == null ? null : () => onTapNota!(nota),
            child: AnimatedContainer(
            duration: const Duration(milliseconds: 100),
            height: 44 + nota.posicion * 5.0,
            decoration: BoxDecoration(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(5)),
              gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter,
                colors: nota.id == notaActiva
                    ? [const Color(0xFFFFE58A), const Color(0xFFC58B32), const Color(0xFF70451B)]
                    : [const Color(0xFFE8C77F), const Color(0xFFAD7835), const Color(0xFF57351D)],
              ),
              border: Border.all(
                color: nota.id == notaActiva ? const Color(0xFFFFF0B2) : const Color(0xFF6D4B29),
                width: nota.id == notaActiva ? 2 : 1,
              ),
              boxShadow: nota.id == notaActiva
                  ? [BoxShadow(color: const Color(0xFFFFD66B).withOpacity(0.8), blurRadius: 12)]
                  : const [],
            ),
            alignment: Alignment.topCenter,
            padding: const EdgeInsets.only(top: 4),
            child: Text('${nota.posicion}', style: TextStyle(
                color: nota.id == notaActiva ? const Color(0xFF39210E) : Colors.white,
                fontSize: 10, fontWeight: FontWeight.w900)),
          ),
          ),
        )),
    ]);
  }
}
