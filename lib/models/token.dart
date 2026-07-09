// ignore_for_file: non_const_argument_for_const_parameter

import 'package:flutter/material.dart';
import '../utils/icon_registry.dart';

/// 2FA 令牌数据模型
class Token {
  final String id;
  final String name;
  final String issuer;
  final IconData icon;
  final String secret;
  final int xp;
  final DateTime createdAt;

  const Token({
    required this.id,
    required this.name,
    required this.issuer,
    required this.icon,
    required this.secret,
    this.xp = 0,
    required this.createdAt,
  });

  Token copyWith({
    String? id,
    String? name,
    String? issuer,
    IconData? icon,
    String? secret,
    int? xp,
    DateTime? createdAt,
  }) {
    return Token(
      id: id ?? this.id,
      name: name ?? this.name,
      issuer: issuer ?? this.issuer,
      icon: icon ?? this.icon,
      secret: secret ?? this.secret,
      xp: xp ?? this.xp,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  /// 序列化为 JSON Map（存图标名称而非 codePoint）
  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'issuer': issuer,
    'iconName': iconNameOf(icon),
    'secret': secret,
    'xp': xp,
    'createdAt': createdAt.toIso8601String(),
  };

  /// 从 JSON Map 反序列化（兼容旧格式 iconCodePoint + iconFontFamily）
  factory Token.fromJson(Map<String, dynamic> json) {
    IconData icon;
    final iconName = json['iconName'] as String?;
    if (iconName != null && iconName.isNotEmpty) {
      icon = resolveIcon(iconName);
    } else {
      // 向后兼容：旧格式使用 iconCodePoint
      icon = IconData(
        json['iconCodePoint'] as int? ?? Icons.vpn_key.codePoint,
        fontFamily: json['iconFontFamily'] as String?,
      );
    }
    return Token(
      id: json['id'] as String,
      name: json['name'] as String,
      issuer: json['issuer'] as String,
      icon: icon,
      secret: json['secret'] as String,
      xp: json['xp'] as int? ?? 0,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }
}
