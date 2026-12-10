import 'dart:math' as math;

import 'package:flutter/widgets.dart';

class AppStarPainter extends CustomPainter {
  const AppStarPainter(
      {required this.color, required this.isFilled, required this.strokeWidth});

  final Color color;
  final bool isFilled;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final outer = size.shortestSide / 2 - strokeWidth;
    final inner = outer * 0.45;
    final path = Path();
    for (var i = 0; i < 10; i++) {
      final radius = i.isEven ? outer : inner;
      final angle = -math.pi / 2 + i * math.pi / 5;
      final point =
          center + Offset(math.cos(angle) * radius, math.sin(angle) * radius);
      i == 0
          ? path.moveTo(point.dx, point.dy)
          : path.lineTo(point.dx, point.dy);
    }
    path.close();
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..strokeJoin = StrokeJoin.round
      ..style = isFilled ? PaintingStyle.fill : PaintingStyle.stroke;
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(AppStarPainter oldDelegate) =>
      oldDelegate.color != color ||
      oldDelegate.isFilled != isFilled ||
      oldDelegate.strokeWidth != strokeWidth;
}
