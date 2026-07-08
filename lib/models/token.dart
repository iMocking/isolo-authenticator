import 'package:flutter/material.dart';

class Token {
  final String id;
  final String name;
  final String issuer;
  final IconData icon;
  final String secret;
  final int xp;
  final DateTime createdAt;

  Token({
    required this.id,
    required this.name,
    required this.issuer,
    required this.icon,
    required this.secret,
    required this.xp,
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
}
