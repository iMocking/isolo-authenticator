import 'package:flutter/foundation.dart';
import 'package:local_auth/local_auth.dart';

/// 生物特征认证服务
///
/// 封装 local_auth 的底层 API，提供统一的认证能力。
/// AuthProvider 通过此服务驱动 UI 状态。
///
/// 【技术专家】错误策略：
/// - 设备不支持 → 返回 false，不抛异常
/// - 用户取消 → 返回 false（非异常）
/// - 系统错误 → 捕获并返回 false，日志记录
class AuthService {
  final LocalAuthentication _localAuth;

  AuthService({LocalAuthentication? localAuth})
      : _localAuth = localAuth ?? LocalAuthentication();

  /// 检查设备是否支持生物识别
  Future<bool> canCheckBiometrics() async {
    try {
      return await _localAuth.canCheckBiometrics;
    } catch (e) {
      debugPrint('canCheckBiometrics 失败: $e');
      return false;
    }
  }

  /// 获取可用生物识别类型列表
  Future<List<BiometricType>> getAvailableBiometrics() async {
    try {
      return await _localAuth.getAvailableBiometrics();
    } catch (e) {
      debugPrint('getAvailableBiometrics 失败: $e');
      return [];
    }
  }

  /// 发起身份验证
  ///
  /// [reason] 向用户展示的验证原因
  /// [stickyAuth] 为 true 时，验证通过前不会因为 App 进入后台而取消
  Future<bool> authenticate({
    String reason = 'Verify your identity to unlock application',
    bool stickyAuth = true,
  }) async {
    try {
      return await _localAuth.authenticate(
        localizedReason: reason,
        options: AuthenticationOptions(
          stickyAuth: stickyAuth,
          biometricOnly: false,
        ),
      );
    } catch (e) {
      debugPrint('authenticate 失败: $e');
      return false;
    }
  }

  /// 释放资源
  void dispose() {
    _localAuth.stopAuthentication();
  }
}
