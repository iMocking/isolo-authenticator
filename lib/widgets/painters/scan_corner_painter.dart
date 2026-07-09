import 'package:flutter/material.dart';

/// 扫描取景器四角装饰绘制器
class ScanCornerPainter extends CustomPainter {
  final Color color;
  final String position;
  final double lineWidth;

  const ScanCornerPainter(this.color, this.position, this.lineWidth);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = lineWidth
      ..style = PaintingStyle.stroke;

    // 发光效果（模糊层）
    final blurPaint = Paint()
      ..color = color
      ..strokeWidth = lineWidth
      ..style = PaintingStyle.stroke
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2);

    switch (position) {
      case 'tl':
        canvas.drawLine(Offset.zero, Offset(size.width, 0), blurPaint);
        canvas.drawLine(Offset.zero, Offset(size.width, 0), paint);
        canvas.drawLine(Offset.zero, Offset(0, size.height), blurPaint);
        canvas.drawLine(Offset.zero, Offset(0, size.height), paint);
        break;
      case 'tr':
        canvas.drawLine(Offset(size.width, 0), Offset(0, 0), blurPaint);
        canvas.drawLine(Offset(size.width, 0), Offset(0, 0), paint);
        canvas.drawLine(
            Offset(size.width, 0), Offset(size.width, size.height), blurPaint);
        canvas.drawLine(
            Offset(size.width, 0), Offset(size.width, size.height), paint);
        break;
      case 'bl':
        canvas.drawLine(
            Offset(0, size.height), Offset(size.width, size.height), blurPaint);
        canvas.drawLine(
            Offset(0, size.height), Offset(size.width, size.height), paint);
        canvas.drawLine(Offset(0, size.height), Offset(0, 0), blurPaint);
        canvas.drawLine(Offset(0, size.height), Offset(0, 0), paint);
        break;
      case 'br':
        canvas.drawLine(
            Offset(size.width, size.height), Offset(0, size.height), blurPaint);
        canvas.drawLine(
            Offset(size.width, size.height), Offset(0, size.height), paint);
        canvas.drawLine(
            Offset(size.width, size.height), Offset(size.width, 0), blurPaint);
        canvas.drawLine(
            Offset(size.width, size.height), Offset(size.width, 0), paint);
        break;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
