import 'package:flutter/material.dart';
import '../models/enums.dart';
import 'nexus_theme.dart';
import 'ironcore_theme.dart';
import 'comiket_theme.dart';

/// 主题数据容器（38 个颜色/字体/圆角字段）
class AppThemeData {
  final Brightness brightness;
  final Color primary;
  final Color primaryHover;
  final Color primaryActive;
  final Color primaryBg;
  final Color primaryBgHover;
  final Color primaryBgActive;
  final Color primaryBorder;
  final Color primaryForeground;
  final Color accent;
  final Color accentHover;
  final Color accentBg;
  final Color accentBorder;
  final Color bgPrimary;
  final Color bgSecondary;
  final Color bgTertiary;
  final Color bgElevated;
  final Color bgSurface;
  final Color bgOverlay;
  final Color fgPrimary;
  final Color fgSecondary;
  final Color fgTertiary;
  final Color fgOnPrimary;
  final Color borderDefault;
  final Color borderStrong;
  final Color borderFocus;
  final Color success;
  final Color successBg;
  final Color warning;
  final Color warningBg;
  final Color error;
  final Color errorBg;
  final Color info;
  final Color infoBg;
  final double radiusSm;
  final double radiusMd;
  final double radiusLg;
  final double radiusFull;
  final TextStyle displayFont;
  final TextStyle bodyFont;
  final TextStyle monoFont;

  const AppThemeData({
    required this.brightness,
    required this.primary,
    required this.primaryHover,
    required this.primaryActive,
    required this.primaryBg,
    required this.primaryBgHover,
    required this.primaryBgActive,
    required this.primaryBorder,
    required this.primaryForeground,
    required this.accent,
    required this.accentHover,
    required this.accentBg,
    required this.accentBorder,
    required this.bgPrimary,
    required this.bgSecondary,
    required this.bgTertiary,
    required this.bgElevated,
    required this.bgSurface,
    required this.bgOverlay,
    required this.fgPrimary,
    required this.fgSecondary,
    required this.fgTertiary,
    required this.fgOnPrimary,
    required this.borderDefault,
    required this.borderStrong,
    required this.borderFocus,
    required this.success,
    required this.successBg,
    required this.warning,
    required this.warningBg,
    required this.error,
    required this.errorBg,
    required this.info,
    required this.infoBg,
    required this.radiusSm,
    required this.radiusMd,
    required this.radiusLg,
    required this.radiusFull,
    required this.displayFont,
    required this.bodyFont,
    required this.monoFont,
  });
}

/// 主题管理器
class AppTheme {
  /// 根据枚举类型获取主题数据
  static AppThemeData getThemeData(ThemeType type) {
    switch (type) {
      case ThemeType.nexus:
        return nexusTheme();
      case ThemeType.ironcore:
        return ironcoreTheme();
      case ThemeType.comiket:
        return comiketTheme();
    }
  }

  /// 生成 Material ThemeData
  static ThemeData getMaterialTheme(ThemeType type) {
    final t = getThemeData(type);
    return ThemeData(
      useMaterial3: true,
      brightness: t.brightness,
      scaffoldBackgroundColor: t.bgPrimary,
      colorScheme: ColorScheme(
        brightness: t.brightness,
        primary: t.primary,
        onPrimary: t.fgOnPrimary,
        primaryContainer: t.primaryBg,
        onPrimaryContainer: t.primary,
        secondary: t.accent,
        onSecondary: t.fgOnPrimary,
        secondaryContainer: t.accentBg,
        onSecondaryContainer: t.accent,
        surface: t.bgSurface,
        onSurface: t.fgPrimary,
        error: t.error,
        onError: t.fgOnPrimary,
        errorContainer: t.errorBg,
        onErrorContainer: t.error,
        outline: t.borderDefault,
        outlineVariant: t.borderStrong,
      ),
      textTheme: TextTheme(
        displayLarge: t.displayFont.copyWith(fontSize: 36),
        displayMedium: t.displayFont.copyWith(fontSize: 28),
        displaySmall: t.displayFont.copyWith(fontSize: 21),
        headlineLarge: t.displayFont.copyWith(fontSize: 28),
        headlineMedium: t.displayFont.copyWith(fontSize: 21),
        headlineSmall: t.displayFont.copyWith(fontSize: 17),
        titleLarge: t.displayFont.copyWith(fontSize: 17, fontWeight: FontWeight.w600),
        titleMedium: t.displayFont.copyWith(fontSize: 15, fontWeight: FontWeight.w600),
        titleSmall: t.displayFont.copyWith(fontSize: 13, fontWeight: FontWeight.w600),
        bodyLarge: t.bodyFont.copyWith(fontSize: 15),
        bodyMedium: t.bodyFont.copyWith(fontSize: 13),
        bodySmall: t.bodyFont.copyWith(fontSize: 11),
        labelLarge: t.displayFont.copyWith(fontSize: 13, fontWeight: FontWeight.w600),
        labelMedium: t.monoFont.copyWith(fontSize: 11, fontWeight: FontWeight.w500),
        labelSmall: t.monoFont.copyWith(fontSize: 11),
      ),
      dividerColor: t.borderDefault,
      appBarTheme: AppBarTheme(
        backgroundColor: t.bgPrimary,
        foregroundColor: t.fgPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: t.displayFont.copyWith(
          fontSize: 13, color: t.primary,
          fontWeight: FontWeight.w600, letterSpacing: 0.1,
        ),
      ),
      cardTheme: CardThemeData(
        color: t.bgSurface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(t.radiusLg),
          side: BorderSide(color: t.borderDefault, width: 1),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: t.bgSurface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(t.radiusMd),
          borderSide: BorderSide(color: t.borderDefault, width: 1),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(t.radiusMd),
          borderSide: BorderSide(color: t.borderDefault, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(t.radiusMd),
          borderSide: BorderSide(color: t.primary, width: 1),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      ),
    );
  }
}

/// 主题状态 Provider
class AppThemeProvider extends ChangeNotifier {
  ThemeType _currentTheme = ThemeType.nexus;

  ThemeType get currentTheme => _currentTheme;
  AppThemeData get theme => AppTheme.getThemeData(_currentTheme);
  ThemeData get materialTheme => AppTheme.getMaterialTheme(_currentTheme);

  void setTheme(ThemeType type) {
    _currentTheme = type;
    notifyListeners();
  }

  void cycleTheme() {
    final themes = ThemeType.values;
    final idx = themes.indexOf(_currentTheme);
    final next = themes[(idx + 1) % themes.length];
    setTheme(next);
  }

  String get themeDisplayName {
    switch (_currentTheme) {
      case ThemeType.nexus:
        return 'NEON HUD';
      case ThemeType.ironcore:
        return 'METAL GEAR';
      case ThemeType.comiket:
        return 'PASTEL DREAM';
    }
  }
}
