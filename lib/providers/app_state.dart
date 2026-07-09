import 'package:flutter/material.dart';
import '../services/storage_service.dart';
import '../models/token.dart';
import '../models/user_profile.dart';
import '../models/achievement.dart';
import '../models/settings_state.dart';
import '../models/verification_log.dart';
import '../models/enums.dart';

/// 应用主状态（支持持久化）
///
/// 【项目经理】职责范围：管理 Token、Profile、成就、设置、验证记录的
/// 内存状态，并在每次变更后自动持久化。
///
/// 【技术专家】错误策略：持久化失败不阻断业务操作，静默记录日志。
class AppState extends ChangeNotifier {
  final StorageService _storage;

  List<Token> _tokens = [];
  UserProfile _profile = const UserProfile();
  List<Achievement> _achievements = [];
  SettingsState _settings = const SettingsState();
  List<VerificationLog> _verificationLogs = [];

  bool _loaded = false;

  AppState({StorageService? storage})
      : _storage = storage ?? StorageService();

  // ==================== 初始化 ====================

  /// 是否已完成数据加载
  bool get isLoaded => _loaded;

  /// 从持久化存储加载数据
  Future<void> loadFromStorage() async {
    _tokens = await _storage.loadTokens();
    _profile = (await _storage.loadProfile()) ?? UserProfile(
      codename: 'OPERATOR-X',
      level: 3,
      clearance: 'ALPHA',
      xp: 2450,
      missions: 128,
      streak: 14,
      rank: 'ELITE',
      operativeSince: '2024.03',
    );
    _achievements = await _storage.loadAchievements();
    if (_achievements.isEmpty) {
      _achievements = _defaultAchievements();
    }
    _verificationLogs = await _storage.loadVerificationLogs();
    _loaded = true;
    notifyListeners();
  }

  /// 覆盖设置（由初始化时从存储加载）
  void overrideSettings(SettingsState settings) {
    _settings = settings;
    notifyListeners();
  }

  // ==================== Token ====================

  List<Token> get tokens => List.unmodifiable(_tokens);
  int get activeTokensCount => _tokens.length;

  Token? getTokenById(String id) {
    try {
      return _tokens.firstWhere((t) => t.id == id);
    } catch (_) {
      return null;
    }
  }

  /// 添加新令牌并持久化
  String addToken(Token token) {
    _tokens.add(token);
    notifyListeners();
    _persist();
    return token.id;
  }

  // ==================== 用户档案 ====================

  UserProfile get profile => _profile;

  /// 更新用户档案并持久化
  void updateProfile(UserProfile newProfile) {
    _profile = newProfile;
    notifyListeners();
    _persist();
  }

  // ==================== 成就 ====================

  List<Achievement> get achievements => List.unmodifiable(_achievements);

  // ==================== 设置（不可变） ====================

  SettingsState get settings => _settings;

  void toggleSetting(String key) {
    final updated = _settings.copyWith(
      biometricLock: key == 'biometricLock'
          ? !_settings.biometricLock
          : _settings.biometricLock,
      notificationAlerts: key == 'notificationAlerts'
          ? !_settings.notificationAlerts
          : _settings.notificationAlerts,
      cloudSync: key == 'cloudSync'
          ? !_settings.cloudSync
          : _settings.cloudSync,
      scanAnimation: key == 'scanAnimation'
          ? !_settings.scanAnimation
          : _settings.scanAnimation,
    );
    if (updated != _settings) {
      _settings = updated;
      notifyListeners();
      _persist();
    }
  }

  void updateSetting({
    bool? biometricLock,
    int? autoLockTimer,
    String? encryptionLevel,
    ThemeType? themeDisplay,
    bool? notificationAlerts,
    int? clipboardAutoClear,
    bool? cloudSync,
    double? gridSize,
    double? gridOpacity,
    bool? scanAnimation,
    String? languageCode,
  }) {
    _settings = _settings.copyWith(
      biometricLock: biometricLock,
      autoLockTimer: autoLockTimer,
      encryptionLevel: encryptionLevel,
      themeDisplay: themeDisplay,
      notificationAlerts: notificationAlerts,
      clipboardAutoClear: clipboardAutoClear,
      cloudSync: cloudSync,
      gridSize: gridSize,
      gridOpacity: gridOpacity,
      scanAnimation: scanAnimation,
      languageCode: languageCode,
    );
    notifyListeners();
    _persist();
  }

  void updateGridSize(double value) {
    _settings = _settings.copyWith(gridSize: value);
    notifyListeners();
    _persist();
  }

  void updateGridOpacity(double value) {
    _settings = _settings.copyWith(gridOpacity: value);
    notifyListeners();
    _persist();
  }

  // ==================== 验证记录 ====================

  List<VerificationLog> get verificationLogs =>
      List.unmodifiable(_verificationLogs);

  List<VerificationLog> getLogsByTokenId(String tokenId) {
    final logs = _verificationLogs
        .where((l) => l.tokenId == tokenId)
        .toList()
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return List.unmodifiable(logs);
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
    _persist();
  }

  // ==================== 工具 ====================

  String formatTime(DateTime date) {
    final h = date.hour.toString().padLeft(2, '0');
    final m = date.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  // ==================== 清除所有数据 ====================

  Future<void> purgeAll() async {
    _tokens = [];
    _profile = const UserProfile();
    _achievements = _defaultAchievements();
    _verificationLogs = [];
    _settings = const SettingsState();
    notifyListeners();
    await _storage.purgeAll();
  }

  // ==================== 持久化 ====================

  /// 异步持久化当前状态到存储
  void _persist() {
    _storage.saveTokens(_tokens);
    _storage.saveProfile(_profile);
    _storage.saveAchievements(_achievements);
    _storage.saveVerificationLogs(_verificationLogs);
    _storage.saveSettings(_settings);
  }

  // ==================== 默认数据 ====================

  static List<Achievement> _defaultAchievements() {
    return [
      Achievement(
        id: '1', name: 'FIRST LOGIN', icon: Icons.login,
        color: AchievementColor.primary, unlocked: true,
      ),
      Achievement(
        id: '2', name: '100 SCANS', icon: Icons.qr_code_scanner,
        color: AchievementColor.primary, unlocked: true,
      ),
      Achievement(
        id: '3', name: 'IRONCLAD', icon: Icons.shield,
        color: AchievementColor.accent, unlocked: true,
      ),
      Achievement(
        id: '4', name: 'SPEED DEMON', icon: Icons.bolt,
        color: AchievementColor.success, unlocked: true,
      ),
      Achievement(
        id: '5', name: 'NIGHT OWL', icon: Icons.dark_mode,
        color: AchievementColor.primary, unlocked: false,
      ),
      Achievement(
        id: '6', name: 'LEGENDARY', icon: Icons.star,
        color: AchievementColor.accent, unlocked: false,
      ),
    ];
  }
}
