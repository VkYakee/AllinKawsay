import 'package:flutter/material.dart';

/// Logotipo G multicolor de Google, dibujado en vector para conservar
/// sus proporciones y nitidez a cualquier tamaño.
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
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.shortestSide * .39;
    final stroke = size.shortestSide * .19;
    final rect = Rect.fromCircle(center: center, radius: radius);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.butt;

    // Segmentos del símbolo oficial, dejando abierta la zona derecha.
    paint.color = const Color(0xFF4285F4);
    canvas.drawArc(rect, -0.48, 1.02, false, paint);
    paint.color = const Color(0xFF34A853);
    canvas.drawArc(rect, 0.55, 1.35, false, paint);
    paint.color = const Color(0xFFFBBC05);
    canvas.drawArc(rect, 1.90, 1.18, false, paint);
    paint.color = const Color(0xFFEA4335);
    canvas.drawArc(rect, 3.08, 2.72, false, paint);

    // Barra horizontal azul característica de la G.
    paint
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.butt
      ..color = const Color(0xFF4285F4)
      ..strokeWidth = stroke;
    canvas.drawLine(
      Offset(center.dx + radius * .08, center.dy),
      Offset(center.dx + radius * 1.02, center.dy),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
