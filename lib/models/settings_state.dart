import 'enums.dart';

class SettingsState {
  bool biometricLock;
  int autoLockTimer;
  String encryptionLevel;
  ThemeType themeDisplay;
  bool notificationAlerts;
  int clipboardAutoClear;
  bool cloudSync;
  double gridSize;
  double gridOpacity;

  SettingsState({
    required this.biometricLock,
    required this.autoLockTimer,
    required this.encryptionLevel,
    required this.themeDisplay,
    required this.notificationAlerts,
    required this.clipboardAutoClear,
    required this.cloudSync,
    required this.gridSize,
    required this.gridOpacity,
  });
}
