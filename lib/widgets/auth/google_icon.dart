import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Símbolo multicolor de Google.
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
    final radius = side * 0.38;
    final stroke = side * 0.19;
    final rect = Rect.fromCircle(center: center, radius: radius);
    const gap = 0.08;

    final paint = Paint()
      ..isAntiAlias = true;

    void arc(Color color, double start, double end) {
      paint.color = color;
      paint
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.butt;
      canvas.drawArc(rect, start, end - start, false, paint);
    }

    arc(_blue, -math.pi / 2 + gap, -gap);
    arc(_green, gap, math.pi / 2 - gap);
    arc(_yellow, math.pi / 2 + gap, math.pi - gap);
    arc(_red, math.pi + gap, math.pi * 1.5 - gap);

    paint
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.butt
      ..color = _blue
      ..strokeWidth = stroke;
    canvas.drawLine(
      Offset(center.dx + radius * 0.05, center.dy),
      Offset(center.dx + radius + stroke * 0.45, center.dy),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant _GoogleMarkPainter oldDelegate) => false;
}
