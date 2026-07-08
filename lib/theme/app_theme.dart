import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/enums.dart';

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

  AppThemeData({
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

class AppTheme {
  static AppThemeData getThemeData(ThemeType type) {
    switch (type) {
      case ThemeType.nexus:
        return _nexusTheme();
      case ThemeType.ironcore:
        return _ironcoreTheme();
      case ThemeType.comiket:
        return _comiketTheme();
    }
  }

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
          fontSize: 13,
          color: t.primary,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.1,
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

  static AppThemeData _nexusTheme() {
    return AppThemeData(
      brightness: Brightness.dark,
      primary: const Color(0xFF00F0FF),
      primaryHover: const Color(0xFF00D4E0),
      primaryActive: const Color(0xFF00B8C4),
      primaryBg: const Color(0xFF00F0FF).withValues(alpha: 0.08),
      primaryBgHover: const Color(0xFF00F0FF).withValues(alpha: 0.14),
      primaryBgActive: const Color(0xFF00F0FF).withValues(alpha: 0.20),
      primaryBorder: const Color(0xFF00F0FF).withValues(alpha: 0.25),
      primaryForeground: const Color(0xFF0A0E1A),
      accent: const Color(0xFFFF2D95),
      accentHover: const Color(0xFFE0267F),
      accentBg: const Color(0xFFFF2D95).withValues(alpha: 0.10),
      accentBorder: const Color(0xFFFF2D95).withValues(alpha: 0.30),
      bgPrimary: const Color(0xFF0A0E1A),
      bgSecondary: const Color(0xFF0F1428),
      bgTertiary: const Color(0xFF141A36),
      bgElevated: const Color(0xFF1A2142),
      bgSurface: const Color(0xFF0D1225),
      bgOverlay: const Color(0xFF0A0E1A).withValues(alpha: 0.92),
      fgPrimary: const Color(0xFFE8F0FF),
      fgSecondary: const Color(0xFF8A9CC0),
      fgTertiary: const Color(0xFF5A6A8A),
      fgOnPrimary: const Color(0xFF0A0E1A),
      borderDefault: const Color(0xFF00F0FF).withValues(alpha: 0.12),
      borderStrong: const Color(0xFF00F0FF).withValues(alpha: 0.25),
      borderFocus: const Color(0xFF00F0FF).withValues(alpha: 0.50),
      success: const Color(0xFF00FF88),
      successBg: const Color(0xFF00FF88).withValues(alpha: 0.10),
      warning: const Color(0xFFFFAA00),
      warningBg: const Color(0xFFFFAA00).withValues(alpha: 0.10),
      error: const Color(0xFFFF3355),
      errorBg: const Color(0xFFFF3355).withValues(alpha: 0.10),
      info: const Color(0xFF00F0FF),
      infoBg: const Color(0xFF00F0FF).withValues(alpha: 0.08),
      radiusSm: 4,
      radiusMd: 8,
      radiusLg: 12,
      radiusFull: 9999,
      displayFont: GoogleFonts.orbitron(),
      bodyFont: GoogleFonts.rajdhani(),
      monoFont: GoogleFonts.jetBrainsMono(),
    );
  }

  static AppThemeData _ironcoreTheme() {
    return AppThemeData(
      brightness: Brightness.dark,
      primary: const Color(0xFFF0A030),
      primaryHover: const Color(0xFFD89020),
      primaryActive: const Color(0xFFC08018),
      primaryBg: const Color(0xFFF0A030).withValues(alpha: 0.08),
      primaryBgHover: const Color(0xFFF0A030).withValues(alpha: 0.14),
      primaryBgActive: const Color(0xFFF0A030).withValues(alpha: 0.20),
      primaryBorder: const Color(0xFFF0A030).withValues(alpha: 0.25),
      primaryForeground: const Color(0xFF1A1C20),
      accent: const Color(0xFF4ECDC4),
      accentHover: const Color(0xFF3EBBB3),
      accentBg: const Color(0xFF4ECDC4).withValues(alpha: 0.10),
      accentBorder: const Color(0xFF4ECDC4).withValues(alpha: 0.30),
      bgPrimary: const Color(0xFF1A1C20),
      bgSecondary: const Color(0xFF22252B),
      bgTertiary: const Color(0xFF2A2E36),
      bgElevated: const Color(0xFF2E323A),
      bgSurface: const Color(0xFF1E2128),
      bgOverlay: const Color(0xFF1A1C20).withValues(alpha: 0.92),
      fgPrimary: const Color(0xFFE0DDD4),
      fgSecondary: const Color(0xFF8A8778),
      fgTertiary: const Color(0xFF5A5850),
      fgOnPrimary: const Color(0xFF1A1C20),
      borderDefault: const Color(0xFFF0A030).withValues(alpha: 0.12),
      borderStrong: const Color(0xFFF0A030).withValues(alpha: 0.22),
      borderFocus: const Color(0xFFF0A030).withValues(alpha: 0.45),
      success: const Color(0xFF4ECDC4),
      successBg: const Color(0xFF4ECDC4).withValues(alpha: 0.10),
      warning: const Color(0xFFF0A030),
      warningBg: const Color(0xFFF0A030).withValues(alpha: 0.10),
      error: const Color(0xFFE74C3C),
      errorBg: const Color(0xFFE74C3C).withValues(alpha: 0.10),
      info: const Color(0xFF4ECDC4),
      infoBg: const Color(0xFF4ECDC4).withValues(alpha: 0.08),
      radiusSm: 2,
      radiusMd: 6,
      radiusLg: 8,
      radiusFull: 9999,
      displayFont: GoogleFonts.chakraPetch(),
      bodyFont: GoogleFonts.chakraPetch(),
      monoFont: GoogleFonts.jetBrainsMono(),
    );
  }

  static AppThemeData _comiketTheme() {
    return AppThemeData(
      brightness: Brightness.light,
      primary: const Color(0xFFFF6B9D),
      primaryHover: const Color(0xFFFF528A),
      primaryActive: const Color(0xFFFF3D7A),
      primaryBg: const Color(0xFFFF6B9D).withValues(alpha: 0.08),
      primaryBgHover: const Color(0xFFFF6B9D).withValues(alpha: 0.14),
      primaryBgActive: const Color(0xFFFF6B9D).withValues(alpha: 0.20),
      primaryBorder: const Color(0xFFFF6B9D).withValues(alpha: 0.25),
      primaryForeground: Colors.white,
      accent: const Color(0xFFA78BFA),
      accentHover: const Color(0xFF9370F7),
      accentBg: const Color(0xFFA78BFA).withValues(alpha: 0.10),
      accentBorder: const Color(0xFFA78BFA).withValues(alpha: 0.30),
      bgPrimary: const Color(0xFFFAF5FF),
      bgSecondary: const Color(0xFFF3E8FF),
      bgTertiary: const Color(0xFFEDE9FE),
      bgElevated: Colors.white,
      bgSurface: Colors.white,
      bgOverlay: const Color(0xFFFAF5FF).withValues(alpha: 0.92),
      fgPrimary: const Color(0xFF4A3F5C),
      fgSecondary: const Color(0xFF7C6F8F),
      fgTertiary: const Color(0xFFA89BBC),
      fgOnPrimary: Colors.white,
      borderDefault: const Color(0xFFFF6B9D).withValues(alpha: 0.15),
      borderStrong: const Color(0xFFFF6B9D).withValues(alpha: 0.30),
      borderFocus: const Color(0xFFFF6B9D).withValues(alpha: 0.50),
      success: const Color(0xFF34D399),
      successBg: const Color(0xFF34D399).withValues(alpha: 0.10),
      warning: const Color(0xFFFBBF24),
      warningBg: const Color(0xFFFBBF24).withValues(alpha: 0.10),
      error: const Color(0xFFF87171),
      errorBg: const Color(0xFFF87171).withValues(alpha: 0.10),
      info: const Color(0xFF60A5FA),
      infoBg: const Color(0xFF60A5FA).withValues(alpha: 0.08),
      radiusSm: 6,
      radiusMd: 12,
      radiusLg: 16,
      radiusFull: 9999,
      displayFont: GoogleFonts.mPlusRounded1c(),
      bodyFont: GoogleFonts.mPlusRounded1c(),
      monoFont: GoogleFonts.jetBrainsMono(),
    );
  }
}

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
