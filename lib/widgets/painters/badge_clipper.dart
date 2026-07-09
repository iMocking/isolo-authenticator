import 'package:flutter/material.dart';

/// 成就徽章斜角裁剪器
class BadgeClipper extends CustomClipper<Path> {
  const BadgeClipper();

  @override
  Path getClip(Size size) {
    return Path()
      ..moveTo(size.width * 0.1, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width, size.height * 0.8)
      ..lineTo(size.width * 0.9, size.height)
      ..lineTo(0, size.height)
      ..lineTo(0, size.height * 0.2)
      ..close();
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}
