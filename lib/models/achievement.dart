import 'package:flutter/material.dart';
import 'enums.dart';

class Achievement {
  final String id;
  final String name;
  final IconData icon;
  final AchievementColor color;
  final bool unlocked;

  Achievement({
    required this.id,
    required this.name,
    required this.icon,
    required this.color,
    required this.unlocked,
  });
}
