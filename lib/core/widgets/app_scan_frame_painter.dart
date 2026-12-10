import 'package:flutter/widgets.dart';

class AppScanFramePainter extends CustomPainter {
  const AppScanFramePainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final corner = size.width * 40 / 232;
    final cornerPaint = Paint()
      ..color = color
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    final width = size.width;
    final height = size.height;
    final path = Path()
      ..moveTo(0, corner)
      ..lineTo(0, 0)
      ..lineTo(corner, 0)
      ..moveTo(width - corner, 0)
      ..lineTo(width, 0)
      ..lineTo(width, corner)
      ..moveTo(width, height - corner)
      ..lineTo(width, height)
      ..lineTo(width - corner, height)
      ..moveTo(corner, height)
      ..lineTo(0, height)
      ..lineTo(0, height - corner);
    canvas.drawPath(path, cornerPaint);
    final linePaint = Paint()
      ..color = color
      ..strokeWidth = 2;
    canvas.drawLine(
        Offset(12, height / 2), Offset(width - 12, height / 2), linePaint);
  }

  @override
  bool shouldRepaint(AppScanFramePainter oldDelegate) =>
      oldDelegate.color != color;
}
