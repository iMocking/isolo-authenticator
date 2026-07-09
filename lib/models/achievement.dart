// ignore_for_file: non_const_argument_for_const_parameter

import 'package:flutter/material.dart';
import 'enums.dart';
import '../utils/icon_registry.dart';

/// 成就徽章数据模型
class Achievement {
  final String id;
  final String name;
  final IconData icon;
  final AchievementColor color;
  final bool unlocked;

  const Achievement({
    required this.id,
    required this.name,
    required this.icon,
    required this.color,
    this.unlocked = false,
  });

  Achievement copyWith({
    String? id,
    String? name,
    IconData? icon,
    AchievementColor? color,
    bool? unlocked,
  }) {
    return Achievement(
      id: id ?? this.id,
      name: name ?? this.name,
      icon: icon ?? this.icon,
      color: color ?? this.color,
      unlocked: unlocked ?? this.unlocked,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'iconName': iconNameOf(icon),
    'color': color.name,
    'unlocked': unlocked,
  };

  factory Achievement.fromJson(Map<String, dynamic> json) {
    IconData icon;
    final iconName = json['iconName'] as String?;
    if (iconName != null && iconName.isNotEmpty) {
      icon = resolveIcon(iconName);
    } else {
      icon = IconData(
        json['iconCodePoint'] as int? ?? Icons.star.codePoint,
        fontFamily: json['iconFontFamily'] as String?,
      );
    }
    return Achievement(
      id: json['id'] as String,
      name: json['name'] as String,
      icon: icon,
      color: AchievementColor.values.firstWhere(
        (e) => e.name == json['color'],
        orElse: () => AchievementColor.primary,
      ),
      unlocked: json['unlocked'] as bool? ?? false,
    );
  }
}
