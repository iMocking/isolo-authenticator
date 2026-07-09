import 'package:flutter/material.dart';

/// 令牌详情页四角装饰绘制器
class DetailCornerPainter extends CustomPainter {
  final Color color;
  final String position;
  final double lineWidth;

  const DetailCornerPainter(this.color, this.position, this.lineWidth);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = lineWidth
      ..style = PaintingStyle.stroke;

    switch (position) {
      case 'tl':
        canvas.drawLine(Offset.zero, Offset(size.width, 0), paint);
        canvas.drawLine(Offset.zero, Offset(0, size.height), paint);
        break;
      case 'tr':
        canvas.drawLine(Offset(size.width, 0), Offset(0, 0), paint);
        canvas.drawLine(
            Offset(size.width, 0), Offset(size.width, size.height), paint);
        break;
      case 'bl':
        canvas.drawLine(Offset(0, size.height), Offset(size.width, size.height), paint);
        canvas.drawLine(Offset(0, size.height), Offset(0, 0), paint);
        break;
      case 'br':
        canvas.drawLine(Offset(size.width, size.height), Offset(0, size.height), paint);
        canvas.drawLine(
            Offset(size.width, size.height), Offset(size.width, 0), paint);
        break;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
