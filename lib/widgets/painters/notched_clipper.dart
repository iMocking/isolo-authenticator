import 'package:flutter/material.dart';

/// 缺角矩形裁剪器
class NotchedClipper extends CustomClipper<Path> {
  final double notchSize;

  const NotchedClipper(this.notchSize);

  @override
  Path getClip(Size size) {
    return Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width, size.height - notchSize)
      ..lineTo(size.width - notchSize, size.height)
      ..lineTo(0, size.height)
      ..close();
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}
