import 'package:flutter/material.dart';

/// 六边形按钮裁剪器
class HexButtonClipper extends CustomClipper<Path> {
  final double cutSize;

  const HexButtonClipper(this.cutSize);

  @override
  Path getClip(Size size) {
    return Path()
      ..moveTo(cutSize, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width - cutSize, size.height)
      ..lineTo(0, size.height)
      ..close();
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}
