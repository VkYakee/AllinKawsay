import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Símbolo multicolor de Google dibujado en vector.
class GoogleIcon extends StatelessWidget {
  final double size;
  const GoogleIcon({super.key, this.size = 24});

  @override
  Widget build(BuildContext context) => SizedBox(
        width: size,
        height: size,
        child: CustomPaint(painter: _GoogleMarkPainter()),
      );
}

class _GoogleMarkPainter extends CustomPainter {
  static const _blue = Color(0xFF4285F4);
  static const _red = Color(0xFFEA4335);
  static const _yellow = Color(0xFFFBBC05);
  static const _green = Color(0xFF34A853);

  @override
  void paint(Canvas canvas, Size size) {
    final side = size.shortestSide;
    final center = Offset(size.width / 2, size.height / 2);
    final radius = side * 0.39;
    final stroke = side * 0.18;
    final rect = Rect.fromCircle(center: center, radius: radius);

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.butt
      ..isAntiAlias = true;

    // Cuatro segmentos separados y proporcionados alrededor de la G.
    void arc(Color color, double start, double end) {
      paint.color = color;
      canvas.drawArc(rect, start, end - start, false, paint);
    }

    arc(_blue, -math.pi / 2 - 0.10, -0.48);
    arc(_green, 0.48, math.pi / 2 + 0.10);
    arc(_yellow, math.pi / 2 + 0.16, math.pi - 0.10);
    arc(_red, math.pi + 0.10, math.pi * 1.5 - 0.16);

    // Brazo horizontal azul de la G.
    paint
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.butt
      ..color = _blue
      ..strokeWidth = stroke;
    canvas.drawLine(
      Offset(center.dx, center.dy),
      Offset(center.dx + radius + stroke * 0.35, center.dy),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant _GoogleMarkPainter oldDelegate) => false;
}
