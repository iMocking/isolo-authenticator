import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/storage_service.dart';
import '../services/auth_service.dart';
import 'app_state.dart';
import 'auth_state.dart';
import 'language_provider.dart';
import '../theme/app_theme.dart';

// ==================== 类型导出（方便各页面通过单个 import 引用）====================
export 'app_state.dart';
export 'auth_state.dart';
export 'language_provider.dart';
export '../services/storage_service.dart';
export '../services/auth_service.dart';
export '../theme/app_theme.dart';

// ==================== 服务层 Provider ====================

/// 持久化存储服务（单例）
final storageServiceProvider = Provider<StorageService>((ref) {
  final service = StorageService();
  service.init();
  return service;
});

/// 生物认证服务（单例）
final authServiceProvider = Provider<AuthService>((ref) {
  return AuthService();
});

// ==================== 业务状态 Provider ====================

/// 应用主状态（含持久化）
final appStateProvider = ChangeNotifierProvider<AppState>((ref) {
  final storage = ref.watch(storageServiceProvider);
  return AppState(storage: storage);
});

/// 主题状态
final themeProvider = ChangeNotifierProvider<AppThemeProvider>((ref) {
  return AppThemeProvider();
});

/// 语言状态
final languageProvider = ChangeNotifierProvider<LanguageProvider>((ref) {
  return LanguageProvider();
});

/// 认证状态（go_router 的 refreshListenable 依赖此 provider）
final authStateProvider = ChangeNotifierProvider<AuthStateNotifier>((ref) {
  return AuthStateNotifier();
});

/// 认证状态的只读快照
final authStateSnapshotProvider = Provider<AuthState>((ref) {
  return ref.watch(authStateProvider).state;
});

/// 路由是否显示锁屏
final showLockScreenProvider = Provider<bool>((ref) {
  final auth = ref.watch(authStateSnapshotProvider);
  return auth.isLocked;
});

/// 扫码页面是否处于激活 Tab（用于控制相机启停）
final isScanTabActiveProvider = StateProvider<bool>((ref) => false);

// ==================== 初始化 ====================

/// 应用初始化（确保在 runApp 前调用）
Future<void> initializeApp(Ref ref) async {
  final storage = ref.read(storageServiceProvider);
  final appState = ref.read(appStateProvider);
  final themeProv = ref.read(themeProvider);
  final langProv = ref.read(languageProvider);
  final auth = ref.read(authStateProvider);

  // 1. 加载设置
  final savedSettings = await storage.loadSettings();
  if (savedSettings != null) {
    appState.overrideSettings(savedSettings);
    themeProv.setTheme(savedSettings.themeDisplay);
    auth.setBiometricEnabled(savedSettings.biometricLock);
    // 恢复语言设置
    if (savedSettings.languageCode.isNotEmpty) {
      await langProv.restoreLanguage(savedSettings.languageCode);
    }
  }

  // 2. 恢复 PIN 哈希
  final pinHash = await storage.loadPinHash();
  auth.restorePinFromStorage(pinHash);

  // 3. 加载令牌数据（AppState 内部从 storage 加载）
  await appState.loadFromStorage();
}

/// 应用初始化 Provider（供 main.dart 调用）
final appInitProvider = FutureProvider<void>((ref) async {
  await initializeApp(ref);
});
