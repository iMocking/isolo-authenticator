import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../widgets/status_bar.dart';
import '../providers/providers.dart';
import '../models/enums.dart';
import '../l10n/app_localizations.dart';

/// 设置页
class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appState = ref.watch(appStateProvider);
    final theme = ref.watch(themeProvider).theme;
    final settings = appState.settings;
    final loc = AppLocalizations.of(context);

    return Column(children: [
      StatusBar(title: loc.translate('statusBar.config'),
        status: 'online', statusText: loc.translate('statusBar.online')),
      Expanded(child: ListView(padding: const EdgeInsets.only(top: 16, bottom: 80), children: [
        _section(theme, loc.translate('settings.security'), [
          _toggle(theme, loc.translate('settings.biometric'), settings.biometricLock, () {
            final newValue = !settings.biometricLock;
            appState.toggleSetting('biometricLock');
            // 即时生效：同步到 AuthState
            ref.read(authStateProvider).setBiometricEnabled(newValue);
          }),
          _action(theme, loc.translate('settings.setPin'), () => _showPinSetupDialog(theme, context, ref)),
          _value(theme, loc.translate('settings.autoLock'), loc.translate('settings.autoLockValue')),
          _value(theme, loc.translate('settings.encryption'), loc.translate('settings.encryptionValue')),
        ]),
        _section(theme, loc.translate('settings.system'), [
          _themeDropdown(theme, loc),
          _langDropdown(theme, loc),
          _toggle(theme, loc.translate('settings.notifications'), settings.notificationAlerts, () => appState.toggleSetting('notificationAlerts')),
          _value(theme, loc.translate('settings.clipboard'), loc.translate('settings.clipboardValue')),
          _toggle(theme, loc.translate('settings.scanAnimation'), settings.scanAnimation, () => appState.toggleSetting('scanAnimation')),
          _slider(theme, loc.translate('settings.gridSize'), settings.gridSize, 16, 80, '${settings.gridSize.toStringAsFixed(0)} px', (v) => appState.updateGridSize(v)),
          _slider(theme, loc.translate('settings.gridOpacity'), settings.gridOpacity, 0, 0.15, '${(settings.gridOpacity * 100).toStringAsFixed(0)}%', (v) => appState.updateGridOpacity(v)),
        ]),
        _section(theme, loc.translate('settings.data'), [
          _action(theme, loc.translate('settings.export')),
          _toggle(theme, loc.translate('settings.cloudSync'), settings.cloudSync, () => appState.toggleSetting('cloudSync')),
          _danger(theme, loc.translate('settings.purge'), () {
            showDialog<void>(
              context: context,
              builder: (ctx) => AlertDialog(
                backgroundColor: theme.bgSurface,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(theme.radiusLg),
                  side: BorderSide(color: theme.borderDefault, width: 1),
                ),
                title: Text(loc.translate('settings.purgeTitle'),
                  style: theme.displayFont.copyWith(
                    fontSize: 14, fontWeight: FontWeight.w600,
                    color: theme.error)),
                content: Text(loc.translate('settings.purgeContent'),
                  style: theme.monoFont.copyWith(
                    fontSize: 12, color: theme.fgPrimary)),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.of(ctx).pop(),
                    child: Text(loc.translate('settings.cancel'),
                      style: theme.monoFont.copyWith(
                        fontSize: 12, color: theme.fgTertiary))),
                  TextButton(
                    onPressed: () {
                      Navigator.of(ctx).pop();
                      appState.purgeAll();
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(loc.translate('settings.purgeDone'),
                            style: theme.monoFont.copyWith(
                              fontSize: 12, color: theme.fgPrimary)),
                          backgroundColor: theme.bgElevated,
                          behavior: SnackBarBehavior.floating,
                        ));
                    },
                    child: Text(loc.translate('settings.purgeConfirm'),
                      style: theme.monoFont.copyWith(
                        fontSize: 12, color: theme.error))),
                ],
              ),
            );
          }),
        ]),
        const SizedBox(height: 24),
        Center(child: Text(loc.translate('settings.version'),
          style: theme.monoFont.copyWith(fontSize: 10, color: theme.fgTertiary, letterSpacing: 0.1))),
      ])),
    ]);
  }

  Widget _section(AppThemeData theme, String title, List<Widget> items) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Padding(padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
        child: Text(title, style: theme.displayFont.copyWith(fontSize: 11, fontWeight: FontWeight.w600,
          color: theme.primary, letterSpacing: 0.12))),
      Container(margin: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(color: theme.bgSurface,
          border: Border.all(color: theme.borderDefault, width: 1),
          borderRadius: BorderRadius.circular(theme.radiusLg)),
        child: Column(children: items)),
      const SizedBox(height: 16),
    ]);
  }

  Widget _toggle(AppThemeData theme, String label, bool value, VoidCallback onToggle) {
    return _row(theme, Row(children: [
      _lab(theme, label), const Spacer(),
      Switch(value: value, onChanged: (_) => onToggle(),
        activeThumbColor: theme.primary, activeTrackColor: theme.primary.withValues(alpha: 0.5),
        inactiveThumbColor: theme.bgPrimary, inactiveTrackColor: theme.fgTertiary.withValues(alpha: 0.3)),
    ]));
  }

  Widget _value(AppThemeData theme, String label, String value) {
    return _row(theme, Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Row(children: [
        _lab(theme, label), const Spacer(),
        Text(value, style: theme.monoFont.copyWith(fontSize: 13, color: theme.fgSecondary)),
        const SizedBox(width: 8), Icon(Icons.chevron_right, size: 18, color: theme.fgTertiary),
      ]),
    ));
  }

  Widget _slider(AppThemeData theme, String label, double value, double min, double max, String display, ValueChanged<double> onChange) {
    return _row(theme, Padding(padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          _lab(theme, label), const Spacer(),
          Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(color: theme.primaryBg, borderRadius: BorderRadius.circular(theme.radiusSm),
              border: Border.all(color: theme.borderDefault, width: 1)),
            child: Text(display, style: theme.monoFont.copyWith(fontSize: 12, color: theme.primary, fontWeight: FontWeight.w600))),
        ]),
        SliderTheme(data: SliderThemeData(activeTrackColor: theme.primary, inactiveTrackColor: theme.borderDefault,
          thumbColor: theme.primary, trackHeight: 2, thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 8),
          overlayColor: theme.primary.withValues(alpha: 0.1)),
          child: Slider(value: value, min: min, max: max, onChanged: onChange)),
      ])));
  }

  Widget _action(AppThemeData theme, String label, [VoidCallback? onTap]) {
    return GestureDetector(
      onTap: onTap,
      child: _row(theme, Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Row(children: [
          _lab(theme, label), const Spacer(), Icon(Icons.chevron_right, size: 18, color: theme.fgTertiary),
        ]),
      )),
    );
  }

  Widget _danger(AppThemeData theme, String label, [VoidCallback? onTap]) {
    return GestureDetector(
      onTap: onTap,
      child: _row(theme, Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Row(children: [
          Expanded(child: Text(label, style: theme.monoFont.copyWith(fontSize: 14, fontWeight: FontWeight.w500,
            color: theme.error, letterSpacing: 0.05))),
          Icon(Icons.chevron_right, size: 18, color: theme.error),
        ]),
      )),
    );
  }

  Widget _themeDropdown(AppThemeData theme, AppLocalizations loc) {
    return Consumer(builder: (context, ref, _) {
      final tProv = ref.watch(themeProvider);
      return _row(theme, Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(children: [
          _lab(theme, loc.translate('settings.theme')), const SizedBox(width: 12),
          Container(constraints: const BoxConstraints(minWidth: 140), padding: const EdgeInsets.symmetric(horizontal: 10),
            decoration: BoxDecoration(color: theme.bgSurface, borderRadius: BorderRadius.circular(theme.radiusSm),
              border: Border.all(color: theme.borderDefault, width: 1)),
            child: DropdownButtonHideUnderline(child: DropdownButton<String>(
              value: tProv.currentTheme.name, dropdownColor: theme.bgElevated,
              style: theme.monoFont.copyWith(fontSize: 13, color: theme.fgPrimary),
              icon: Icon(Icons.keyboard_arrow_down, size: 18, color: theme.fgTertiary), isDense: true,
              items: [
                DropdownMenuItem(value: 'nexus', child: Text(loc.translate('settings.themeNexus'))),
                DropdownMenuItem(value: 'ironcore', child: Text(loc.translate('settings.themeIroncore'))),
                DropdownMenuItem(value: 'comiket', child: Text(loc.translate('settings.themeComiket'))),
              ],
              onChanged: (v) {
                if (v == 'nexus') tProv.setTheme(ThemeType.nexus);
                else if (v == 'ironcore') tProv.setTheme(ThemeType.ironcore);
                else if (v == 'comiket') tProv.setTheme(ThemeType.comiket);
              },
            ))),
        ]),
      ));
    });
  }

  Widget _langDropdown(AppThemeData theme, AppLocalizations loc) {
    return Consumer(builder: (context, ref, _) {
      final langProv = ref.watch(languageProvider);
      return _row(theme, Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(children: [
          _lab(theme, loc.translate('settings.language')), const SizedBox(width: 12),
          Container(constraints: const BoxConstraints(minWidth: 140), padding: const EdgeInsets.symmetric(horizontal: 10),
            decoration: BoxDecoration(color: theme.bgSurface, borderRadius: BorderRadius.circular(theme.radiusSm),
              border: Border.all(color: theme.borderDefault, width: 1)),
            child: DropdownButtonHideUnderline(child: DropdownButton<String>(
              value: langProv.locale.languageCode, dropdownColor: theme.bgElevated,
              style: theme.monoFont.copyWith(fontSize: 13, color: theme.fgPrimary),
              icon: Icon(Icons.keyboard_arrow_down, size: 18, color: theme.fgTertiary), isDense: true,
              items: [
                DropdownMenuItem(value: 'en', child: Text(loc.translate('settings.languageEn'))),
                DropdownMenuItem(value: 'zh', child: Text(loc.translate('settings.languageZh'))),
              ],
              onChanged: (v) {
                if (v != null) {
                  langProv.setLocale(Locale(v));
                  // 持久化语言偏好
                  ref.read(appStateProvider).updateSetting(languageCode: v);
                }
              },
            ))),
        ]),
      ));
    });
  }

  /// PIN 码设置对话框
  void _showPinSetupDialog(AppThemeData theme, BuildContext context, WidgetRef ref) {
    final pinController = TextEditingController();
    final authNotifier = ref.read(authStateProvider);
    final loc = AppLocalizations.of(context);

    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: theme.bgSurface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(theme.radiusLg),
          side: BorderSide(color: theme.borderDefault, width: 1),
        ),
        title: Text(
          authNotifier.pinManager.hasPin ? loc.translate('settings.pinModifyTitle') : loc.translate('settings.pinSetupTitle'),
          style: theme.displayFont.copyWith(
            fontSize: 14, fontWeight: FontWeight.w600, color: theme.primary),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(loc.translate('settings.pinDesc'),
              style: theme.monoFont.copyWith(
                fontSize: 11, color: theme.fgSecondary)),
            const SizedBox(height: 16),
            TextField(
              controller: pinController,
              obscureText: true,
              keyboardType: TextInputType.number,
              maxLength: 8,
              textAlign: TextAlign.center,
              style: theme.monoFont.copyWith(
                fontSize: 20, fontWeight: FontWeight.w700,
                color: theme.fgPrimary, letterSpacing: 0.2),
              decoration: InputDecoration(
                hintText: loc.translate('settings.pinHint'),
                hintStyle: theme.monoFont.copyWith(
                  fontSize: 14, color: theme.fgTertiary),
                filled: true, fillColor: theme.bgPrimary,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(theme.radiusSm),
                  borderSide: BorderSide(color: theme.borderDefault)),
                counterText: '',
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16, vertical: 12),
              ),
            ),
          ],
        ),
        actions: [
          if (authNotifier.pinManager.hasPin)
            TextButton(
              onPressed: () {
                authNotifier.clearPin();
                // 持久化：删除已存储的 PIN 哈希
                ref.read(storageServiceProvider).savePinHash(null);
                Navigator.of(ctx).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(loc.translate('settings.pinCleared'),
                    style: theme.monoFont.copyWith(
                      fontSize: 12, color: theme.fgPrimary)),
                    backgroundColor: theme.bgElevated,
                    behavior: SnackBarBehavior.floating));
              },
              child: Text(loc.translate('settings.pinClear'),
                style: theme.monoFont.copyWith(
                  fontSize: 12, color: theme.error))),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(loc.translate('settings.cancel'),
              style: theme.monoFont.copyWith(
                fontSize: 12, color: theme.fgTertiary))),
          TextButton(
            onPressed: () {
              final pin = pinController.text.trim();
              if (!PinManager.isValidPin(pin)) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(loc.translate('settings.pinInvalid'),
                    style: theme.monoFont.copyWith(
                      fontSize: 12, color: theme.error)),
                    backgroundColor: theme.bgElevated,
                    behavior: SnackBarBehavior.floating));
                return;
              }
              authNotifier.setPin(pin);
              // 持久化 PIN 哈希
              ref.read(storageServiceProvider).savePinHash(authNotifier.pinStorage);
              Navigator.of(ctx).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(loc.translate('settings.pinSet'),
                  style: theme.monoFont.copyWith(
                    fontSize: 12, color: theme.success)),
                  backgroundColor: theme.bgElevated,
                  behavior: SnackBarBehavior.floating));
            },
            child: Text(loc.translate('settings.pinSave'),
              style: theme.monoFont.copyWith(
                fontSize: 12, color: theme.primary))),
        ],
      ),
    );
  }

  Widget _row(AppThemeData theme, Widget child) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(border: Border(bottom: BorderSide(color: theme.borderDefault, width: 0.5))),
      child: child,
    );
  }

  Widget _lab(AppThemeData theme, String text) {
    return Expanded(child: Text(text, style: theme.monoFont.copyWith(
      fontSize: 14, fontWeight: FontWeight.w500, color: theme.fgPrimary, letterSpacing: 0.05)));
  }
}
