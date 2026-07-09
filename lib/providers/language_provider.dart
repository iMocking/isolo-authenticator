import 'package:flutter/material.dart';

/// 语言偏好管理
///
/// 语言设置通过 AppState 的 settings 持久化。
/// 此 Provider 管理运行时的语言切换并同步到持久化存储。
class LanguageProvider extends ChangeNotifier {
  Locale _locale = const Locale('zh');
  bool _loaded = false;

  /// 外部注入的 AppState 引用（由初始化时设置）
  // ignore: use_setters_to_change_properties
  void attachAppState(dynamic appState) {
    // AppState 通过 Provider 获取，不存储引用
  }

  Locale get locale => _locale;
  bool get isLoaded => _loaded;

  /// 获取当前语言的显示名称
  String get languageName {
    switch (_locale.languageCode) {
      case 'en':
        return 'ENGLISH';
      case 'zh':
        return '中文';
      default:
        return '中文';
    }
  }

  /// 从已恢复的设置中恢复语言（由 initializeApp 调用）
  Future<void> restoreLanguage(String languageCode) async {
    if (languageCode == 'en' || languageCode == 'zh') {
      _locale = Locale(languageCode);
    }
    _loaded = true;
    notifyListeners();
  }

  /// 切换语言
  void toggleLanguage() {
    if (_locale.languageCode == 'zh') {
      _locale = const Locale('en');
    } else {
      _locale = const Locale('zh');
    }
    notifyListeners();
  }

  /// 设置语言（并持久化到 AppState.settings）
  void setLocale(Locale locale, {dynamic appState}) {
    _locale = locale;
    notifyListeners();
    // 持久化语言设置
    if (appState != null) {
      try {
        appState.updateSetting(languageCode: locale.languageCode);
      } catch (_) {}
    }
  }
}
