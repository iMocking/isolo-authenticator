// ignore_for_file: non_const_argument_for_const_parameter

import 'package:flutter/material.dart';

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

  /// 序列化为 JSON Map
  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'issuer': issuer,
    'iconCodePoint': icon.codePoint,
    'iconFontFamily': icon.fontFamily,
    'secret': secret,
    'xp': xp,
    'createdAt': createdAt.toIso8601String(),
  };

  /// 从 JSON Map 反序列化
  factory Token.fromJson(Map<String, dynamic> json) => Token(
    id: json['id'] as String,
    name: json['name'] as String,
    issuer: json['issuer'] as String,
    icon: IconData(
      json['iconCodePoint'] as int,
      fontFamily: json['iconFontFamily'] as String?,
    ),
    secret: json['secret'] as String,
    xp: json['xp'] as int? ?? 0,
    createdAt: DateTime.parse(json['createdAt'] as String),
  );
}
