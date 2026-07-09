import 'enums.dart';

/// 应用设置状态（不可变数据类）
class SettingsState {
  final bool biometricLock;
  final int autoLockTimer;
  final String encryptionLevel;
  final ThemeType themeDisplay;
  final bool notificationAlerts;
  final int clipboardAutoClear;
  final bool cloudSync;
  final double gridSize;
  final double gridOpacity;
  final bool scanAnimation;
  final String languageCode;

  const SettingsState({
    this.biometricLock = false,
    this.autoLockTimer = 30,
    this.encryptionLevel = 'AES-256',
    this.themeDisplay = ThemeType.nexus,
    this.notificationAlerts = true,
    this.clipboardAutoClear = 10,
    this.cloudSync = false,
    this.gridSize = 32,
    this.gridOpacity = 0.04,
    this.scanAnimation = false,
    this.languageCode = 'zh',
  });

  SettingsState copyWith({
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
    return SettingsState(
      biometricLock: biometricLock ?? this.biometricLock,
      autoLockTimer: autoLockTimer ?? this.autoLockTimer,
      encryptionLevel: encryptionLevel ?? this.encryptionLevel,
      themeDisplay: themeDisplay ?? this.themeDisplay,
      notificationAlerts: notificationAlerts ?? this.notificationAlerts,
      clipboardAutoClear: clipboardAutoClear ?? this.clipboardAutoClear,
      cloudSync: cloudSync ?? this.cloudSync,
      gridSize: gridSize ?? this.gridSize,
      gridOpacity: gridOpacity ?? this.gridOpacity,
      scanAnimation: scanAnimation ?? this.scanAnimation,
      languageCode: languageCode ?? this.languageCode,
    );
  }

  Map<String, dynamic> toJson() => {
    'biometricLock': biometricLock,
    'autoLockTimer': autoLockTimer,
    'encryptionLevel': encryptionLevel,
    'themeDisplay': themeDisplay.name,
    'notificationAlerts': notificationAlerts,
    'clipboardAutoClear': clipboardAutoClear,
    'cloudSync': cloudSync,
    'gridSize': gridSize,
    'gridOpacity': gridOpacity,
    'scanAnimation': scanAnimation,
    'languageCode': languageCode,
  };

  factory SettingsState.fromJson(Map<String, dynamic> json) => SettingsState(
    biometricLock: json['biometricLock'] as bool? ?? false,
    autoLockTimer: json['autoLockTimer'] as int? ?? 30,
    encryptionLevel: json['encryptionLevel'] as String? ?? 'AES-256',
    themeDisplay: ThemeType.values.firstWhere(
      (e) => e.name == json['themeDisplay'],
      orElse: () => ThemeType.nexus,
    ),
    notificationAlerts: json['notificationAlerts'] as bool? ?? true,
    clipboardAutoClear: json['clipboardAutoClear'] as int? ?? 10,
    cloudSync: json['cloudSync'] as bool? ?? false,
    gridSize: (json['gridSize'] as num?)?.toDouble() ?? 32,
    gridOpacity: (json['gridOpacity'] as num?)?.toDouble() ?? 0.04,
    scanAnimation: json['scanAnimation'] as bool? ?? false,
    languageCode: json['languageCode'] as String? ?? 'zh',
  );
}
