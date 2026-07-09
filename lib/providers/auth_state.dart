import 'dart:convert';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:crypto/crypto.dart';

/// 认证状态
class AuthState {
  /// 是否已通过生物特征验证（解锁状态）
  final bool isUnlocked;

  /// 是否已启用生物锁
  final bool biometricEnabled;

  /// 正在验证中
  final bool isAuthenticating;

  /// 上次验证失败时间（用于冷却）
  final DateTime? lastFailureAt;

  /// 连续失败次数
  final int failCount;

  /// 已设置 PIN 码
  final bool hasPin;

  const AuthState({
    this.isUnlocked = false,
    this.biometricEnabled = false,
    this.isAuthenticating = false,
    this.lastFailureAt,
    this.failCount = 0,
    this.hasPin = false,
  });

  AuthState copyWith({
    bool? isUnlocked,
    bool? biometricEnabled,
    bool? isAuthenticating,
    DateTime? lastFailureAt,
    int? failCount,
    bool? hasPin,
  }) {
    return AuthState(
      isUnlocked: isUnlocked ?? this.isUnlocked,
      biometricEnabled: biometricEnabled ?? this.biometricEnabled,
      isAuthenticating: isAuthenticating ?? this.isAuthenticating,
      lastFailureAt: lastFailureAt ?? this.lastFailureAt,
      failCount: failCount ?? this.failCount,
      hasPin: hasPin ?? this.hasPin,
    );
  }

  bool get isLocked => !isUnlocked && biometricEnabled;
  bool get shouldCoolDown =>
      failCount >= 3 &&
      lastFailureAt != null &&
      DateTime.now().difference(lastFailureAt!).inSeconds < 30;
}

/// PIN 码管理器（SHA256 哈希存储，不存明文）
class PinManager {
  /// 存储的 PIN 哈希值（hex 字符串），空字符串表示未设置
  String _pinHash = '';

  /// 是否已设置 PIN
  bool get hasPin => _pinHash.isNotEmpty;

  /// 计算 PIN 的 SHA256 哈希
  static String _hashPin(String pin) {
    final bytes = utf8.encode(pin);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }

  /// 生成安全的随机 PIN（6 位数字）
  static String generateRandomPin() {
    final rng = Random.secure();
    final pin = List.generate(6, (_) => rng.nextInt(10)).join();
    return pin;
  }

  /// 验证 PIN 格式（4-8 位数字）
  static bool isValidPin(String pin) {
    if (pin.isEmpty || pin.length < 4 || pin.length > 8) return false;
    return RegExp(r'^\d+$').hasMatch(pin);
  }

  /// 设置新 PIN（存储哈希）
  void setPin(String pin) {
    _pinHash = _hashPin(pin);
  }

  /// 验证 PIN 是否匹配
  bool verifyPin(String pin) {
    if (_pinHash.isEmpty) return false;
    return _pinHash == _hashPin(pin);
  }

  /// 从持久化字符串恢复
  void fromStorage(String? hash) {
    _pinHash = hash ?? '';
  }

  /// 导出为持久化字符串
  String? toStorage() => _pinHash.isNotEmpty ? _pinHash : null;
}

/// 认证状态管理器（ChangeNotifier 用于 go_router 的 refreshListenable）
class AuthStateNotifier extends ChangeNotifier {
  AuthState _state = const AuthState();
  final PinManager _pinManager = PinManager();

  AuthState get state => _state;
  PinManager get pinManager => _pinManager;

  /// 初始化：启用或禁用生物锁
  void setBiometricEnabled(bool enabled) {
    _state = _state.copyWith(
      biometricEnabled: enabled,
      isUnlocked: !enabled, // 如果禁用生物锁，直接解锁
    );
    notifyListeners();
  }

  /// 锁定
  void lock() {
    _state = _state.copyWith(isUnlocked: false, failCount: 0);
    notifyListeners();
  }

  /// 解锁
  void unlock() {
    _state = _state.copyWith(isUnlocked: true, failCount: 0);
    notifyListeners();
  }

  /// 开始认证
  void startAuthenticating() {
    _state = _state.copyWith(isAuthenticating: true);
    notifyListeners();
  }

  /// 结束认证
  void stopAuthenticating() {
    _state = _state.copyWith(isAuthenticating: false);
    notifyListeners();
  }

  /// 记录认证失败
  void recordFailure() {
    _state = _state.copyWith(
      isAuthenticating: false,
      failCount: _state.failCount + 1,
      lastFailureAt: DateTime.now(),
    );
    notifyListeners();
  }

  /// 重置为锁定状态（用于应用进入后台）
  void resetLock() {
    if (_state.biometricEnabled) {
      _state = _state.copyWith(isUnlocked: false);
      notifyListeners();
    }
  }

  /// 设置 PIN 码
  void setPin(String pin) {
    _pinManager.setPin(pin);
    _state = _state.copyWith(hasPin: true);
    notifyListeners();
  }

  /// 验证 PIN 码
  bool verifyPin(String pin) {
    final valid = _pinManager.verifyPin(pin);
    if (valid) {
      unlock();
    } else {
      recordFailure();
    }
    return valid;
  }

  /// 从存储恢复 PIN 哈希
  void restorePinFromStorage(String? hash) {
    _pinManager.fromStorage(hash);
    if (_pinManager.hasPin) {
      _state = _state.copyWith(hasPin: true);
      notifyListeners();
    }
  }

  /// 获取 PIN 持久化字符串
  String? get pinStorage => _pinManager.toStorage();

  /// 清除 PIN
  void clearPin() {
    _pinManager.fromStorage('');
    _state = _state.copyWith(hasPin: false);
    notifyListeners();
  }
}
