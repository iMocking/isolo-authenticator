// ignore_for_file: non_const_argument_for_const_parameter

import 'package:flutter/material.dart';
import 'enums.dart';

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
    'iconCodePoint': icon.codePoint,
    'iconFontFamily': icon.fontFamily,
    'color': color.name,
    'unlocked': unlocked,
  };

  factory Achievement.fromJson(Map<String, dynamic> json) => Achievement(
    id: json['id'] as String,
    name: json['name'] as String,
    icon: IconData(
      json['iconCodePoint'] as int,
      fontFamily: json['iconFontFamily'] as String?,
    ),
    color: AchievementColor.values.firstWhere(
      (e) => e.name == json['color'],
      orElse: () => AchievementColor.primary,
    ),
    unlocked: json['unlocked'] as bool? ?? false,
  );
}
