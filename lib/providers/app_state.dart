import 'package:flutter/material.dart';
import '../models/token.dart';
import '../models/user_profile.dart';
import '../models/achievement.dart';
import '../models/settings_state.dart';
import '../models/verification_log.dart';
import '../models/enums.dart';

class AppState extends ChangeNotifier {
  final List<Token> _tokens = [
    Token(
      id: '1',
      name: 'GITHUB-SECURE',
      issuer: 'GitHub',
      icon: Icons.code,
      secret: 'JBSWY3DPEHPK3PXP',
      xp: 50,
      createdAt: DateTime(2024, 3, 15),
    ),
    Token(
      id: '2',
      name: 'GOOGLE-SHIELD',
      issuer: 'Google',
      icon: Icons.security,
      secret: 'KRSXG5DBMJSXA33VN5SW4Y3PNFXGG33MN5ZWKIDUNBQW4ZLQOBXXE2L=',
      xp: 50,
      createdAt: DateTime(2024, 3, 20),
    ),
    Token(
      id: '3',
      name: 'DISCORD-COMM',
      issuer: 'Discord',
      icon: Icons.chat,
      secret: 'MZXW6YTBOJQXG5DTEB2G64TBMRWW633SN5XXG5DSN5XXG5DS',
      xp: 30,
      createdAt: DateTime(2024, 4, 1),
    ),
    Token(
      id: '4',
      name: 'STEAM-VAULT',
      issuer: 'Steam',
      icon: Icons.videogame_asset,
      secret: 'PJXXK3TBN5XXK5DTEB2G64TBMRWW633S',
      xp: 50,
      createdAt: DateTime(2024, 4, 10),
    ),
  ];

  UserProfile _profile = UserProfile(
    codename: 'OPERATOR-X',
    level: 3,
    clearance: 'ALPHA',
    xp: 2450,
    missions: 128,
    streak: 14,
    rank: 'ELITE',
    operativeSince: '2024.03',
  );

  final List<Achievement> _achievements = [
    Achievement(
      id: '1',
      name: 'FIRST LOGIN',
      icon: Icons.login,
      color: AchievementColor.primary,
      unlocked: true,
    ),
    Achievement(
      id: '2',
      name: '100 SCANS',
      icon: Icons.qr_code_scanner,
      color: AchievementColor.primary,
      unlocked: true,
    ),
    Achievement(
      id: '3',
      name: 'IRONCLAD',
      icon: Icons.shield,
      color: AchievementColor.accent,
      unlocked: true,
    ),
    Achievement(
      id: '4',
      name: 'SPEED DEMON',
      icon: Icons.bolt,
      color: AchievementColor.success,
      unlocked: true,
    ),
    Achievement(
      id: '5',
      name: 'NIGHT OWL',
      icon: Icons.dark_mode,
      color: AchievementColor.primary,
      unlocked: false,
    ),
    Achievement(
      id: '6',
      name: 'LEGENDARY',
      icon: Icons.star,
      color: AchievementColor.accent,
      unlocked: false,
    ),
  ];

  SettingsState _settings = SettingsState(
    biometricLock: true,
    autoLockTimer: 30,
    encryptionLevel: 'AES-256',
    themeDisplay: ThemeType.nexus,
    notificationAlerts: true,
    clipboardAutoClear: 10,
    cloudSync: false,
    gridSize: 32,
    gridOpacity: 0.04,
  );

  final List<VerificationLog> _verificationLogs = [
    VerificationLog(
      id: '1',
      tokenId: '1',
      status: VerificationStatus.success,
      timestamp: DateTime.now().subtract(const Duration(minutes: 2)),
    ),
    VerificationLog(
      id: '2',
      tokenId: '1',
      status: VerificationStatus.success,
      timestamp: DateTime.now().subtract(const Duration(minutes: 5)),
    ),
    VerificationLog(
      id: '3',
      tokenId: '1',
      status: VerificationStatus.expired,
      timestamp: DateTime.now().subtract(const Duration(minutes: 30)),
    ),
  ];

  List<Token> get tokens => List.unmodifiable(_tokens);
  UserProfile get profile => _profile;
  List<Achievement> get achievements => List.unmodifiable(_achievements);
  SettingsState get settings => _settings;
  List<VerificationLog> get verificationLogs => List.unmodifiable(_verificationLogs);

  int get activeTokensCount => _tokens.length;

  Token? getTokenById(String id) {
    try {
      return _tokens.firstWhere((t) => t.id == id);
    } catch (e) {
      return null;
    }
  }

  List<VerificationLog> getLogsByTokenId(String tokenId) {
    final logs = _verificationLogs
        .where((l) => l.tokenId == tokenId)
        .toList()
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return List.unmodifiable(logs);
  }

  void toggleSetting(String key) {
    switch (key) {
      case 'biometricLock':
        _settings.biometricLock = !_settings.biometricLock;
        break;
      case 'notificationAlerts':
        _settings.notificationAlerts = !_settings.notificationAlerts;
        break;
      case 'cloudSync':
        _settings.cloudSync = !_settings.cloudSync;
        break;
    }
    notifyListeners();
  }

  void updateGridSize(double value) {
    _settings.gridSize = value;
    notifyListeners();
  }

  void updateGridOpacity(double value) {
    _settings.gridOpacity = value;
    notifyListeners();
  }

  void logVerification(String tokenId, VerificationStatus status) {
    _verificationLogs.insert(
      0,
      VerificationLog(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        tokenId: tokenId,
        status: status,
        timestamp: DateTime.now(),
      ),
    );
    notifyListeners();
  }

  String formatTime(DateTime date) {
    final h = date.hour.toString().padLeft(2, '0');
    final m = date.minute.toString().padLeft(2, '0');
    final s = date.second.toString().padLeft(2, '0');
    return '$h:$m:$s';
  }
}
