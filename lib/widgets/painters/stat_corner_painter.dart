import 'package:flutter/material.dart';

/// 统计卡片左上角装饰绘制器
class StatCornerPainter extends CustomPainter {
  final Color color;
  final double lineWidth;

  const StatCornerPainter(this.color, this.lineWidth);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = lineWidth
      ..style = PaintingStyle.stroke;

    canvas.drawLine(Offset.zero, Offset(size.width, 0), paint);
    canvas.drawLine(Offset.zero, Offset(0, size.height), paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
