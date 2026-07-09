import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/token.dart';
import '../models/user_profile.dart';
import '../models/achievement.dart';
import '../models/verification_log.dart';
import '../models/settings_state.dart';

/// 数据持久化服务
///
/// 职责：
/// - 非敏感设置 → shared_preferences
/// - Token 密钥 → flutter_secure_storage（加密存储）
/// - 结构化数据 → shared_preferences（JSON 序列化）
///
/// 【技术专家】错误策略：
/// 所有方法内部捕获异常，不向外抛出 — 存储失败不应阻塞应用运行。
class StorageService {
  static const _keyTokens = 'vault_tokens';
  static const _keyProfile = 'vault_profile';
  static const _keyAchievements = 'vault_achievements';
  static const _keyLogs = 'vault_logs';
  static const _keySettings = 'vault_settings';
  static const _keyPinHash = 'vault_pin_hash';

  final FlutterSecureStorage _secure;
  SharedPreferences? _prefs;

  StorageService({
    FlutterSecureStorage? secure,
  }) : _secure = secure ?? const FlutterSecureStorage();

  /// 初始化 SharedPreferences
  Future<void> init() async {
    try {
      _prefs = await SharedPreferences.getInstance();
    } catch (e) {
      debugPrint('[Storage] SharedPreferences 初始化失败: $e');
    }
  }

  // ==================== 设置 ====================

  /// 保存设置（存到 shared_preferences 以便快速读取）
  Future<void> saveSettings(SettingsState settings) async {
    try {
      await _prefs?.setString(_keySettings, jsonEncode(settings.toJson()));
    } catch (e) {
      debugPrint('[Storage] saveSettings 失败: $e');
    }
  }

  /// 加载设置，失败时返回 null
  Future<SettingsState?> loadSettings() async {
    try {
      final raw = _prefs?.getString(_keySettings);
      if (raw == null || raw.isEmpty) return null;
      return SettingsState.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  // ==================== Token ====================

  /// 保存令牌列表
  Future<void> saveTokens(List<Token> tokens) async {
    try {
      final data = tokens.map((t) => t.toJson()).toList();
      await _prefs?.setString(_keyTokens, jsonEncode(data));
      // 密钥单独加密存储
      for (final token in tokens) {
        await _secure.write(key: 'secret_${token.id}', value: token.secret);
      }
    } catch (e) {
      debugPrint('[Storage] 操作失败: $e');
    }
  }

  /// 加载令牌列表
  Future<List<Token>> loadTokens() async {
    try {
      final raw = _prefs?.getString(_keyTokens);
      if (raw == null || raw.isEmpty) return [];
      final list = jsonDecode(raw) as List<dynamic>;
      final tokens = list
          .map((e) => Token.fromJson(e as Map<String, dynamic>))
          .toList();
      // 从安全存储中还原密钥
      for (int i = 0; i < tokens.length; i++) {
        try {
          final secret = await _secure.read(key: 'secret_${tokens[i].id}');
          if (secret != null) {
            tokens[i] = tokens[i].copyWith(secret: secret);
          }
        } catch (e) {
      debugPrint('[Storage] 操作失败: $e');
    }
      }
      return tokens;
    } catch (_) {
      return [];
    }
  }

  // ==================== 用户档案 ====================

  Future<void> saveProfile(UserProfile profile) async {
    try {
      await _prefs?.setString(_keyProfile, jsonEncode(profile.toJson()));
    } catch (e) {
      debugPrint('[Storage] 操作失败: $e');
    }
  }

  Future<UserProfile?> loadProfile() async {
    try {
      final raw = _prefs?.getString(_keyProfile);
      if (raw == null || raw.isEmpty) return null;
      return UserProfile.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  // ==================== 成就 ====================

  Future<void> saveAchievements(List<Achievement> achievements) async {
    try {
      final data = achievements.map((a) => a.toJson()).toList();
      await _prefs?.setString(_keyAchievements, jsonEncode(data));
    } catch (e) {
      debugPrint('[Storage] 操作失败: $e');
    }
  }

  Future<List<Achievement>> loadAchievements() async {
    try {
      final raw = _prefs?.getString(_keyAchievements);
      if (raw == null || raw.isEmpty) return [];
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .map((e) => Achievement.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  // ==================== 验证记录 ====================

  Future<void> saveVerificationLogs(List<VerificationLog> logs) async {
    try {
      final data = logs.map((l) => l.toJson()).toList();
      await _prefs?.setString(_keyLogs, jsonEncode(data));
    } catch (e) {
      debugPrint('[Storage] 操作失败: $e');
    }
  }

  Future<List<VerificationLog>> loadVerificationLogs() async {
    try {
      final raw = _prefs?.getString(_keyLogs);
      if (raw == null || raw.isEmpty) return [];
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .map((e) => VerificationLog.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  // ==================== PIN 哈希 ====================

  /// 保存 PIN 哈希
  Future<void> savePinHash(String? hash) async {
    try {
      if (hash != null) {
        await _prefs?.setString(_keyPinHash, hash);
      } else {
        await _prefs?.remove(_keyPinHash);
      }
    } catch (e) {
      debugPrint('[Storage] savePinHash 失败: $e');
    }
  }

  /// 加载 PIN 哈希
  Future<String?> loadPinHash() async {
    try {
      return _prefs?.getString(_keyPinHash);
    } catch (e) {
      debugPrint('[Storage] loadPinHash 失败: $e');
      return null;
    }
  }

  // ==================== 全部清除 ====================

  /// 清除所有存储的数据
  Future<void> purgeAll() async {
    try {
      await _prefs?.clear();
      await _secure.deleteAll();
    } catch (e) {
      debugPrint('[Storage] 操作失败: $e');
    }
  }
}
