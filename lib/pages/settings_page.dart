import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../widgets/status_bar.dart';
import '../theme/app_theme.dart';
import '../providers/app_state.dart';
import '../providers/language_provider.dart';
import '../l10n/app_localizations.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);
    final theme = Provider.of<AppThemeProvider>(context).theme;
    final themeProvider = Provider.of<AppThemeProvider>(context);
    final languageProvider = Provider.of<LanguageProvider>(context);
    final settings = appState.settings;
    final loc = AppLocalizations.of(context);

    final sections = [
      {
        'title': loc.translate('settings.security'),
        'items': [
          {'key': 'biometricLock', 'label': loc.translate('settings.biometric'), 'type': 'toggle'},
          {
            'key': 'autoLockTimer',
            'label': loc.translate('settings.autoLock'),
            'type': 'value',
            'value': loc.translate('settings.autoLockValue')
          },
          {
            'key': 'encryptionLevel',
            'label': loc.translate('settings.encryption'),
            'type': 'value',
            'value': loc.translate('settings.encryptionValue')
          },
        ],
      },
      {
        'title': loc.translate('settings.system'),
        'items': [
          {'key': 'themeDisplay', 'label': loc.translate('settings.theme'), 'type': 'theme'},
          {'key': 'language', 'label': loc.translate('settings.language'), 'type': 'language'},
          {
            'key': 'notificationAlerts',
            'label': loc.translate('settings.notifications'),
            'type': 'toggle'
          },
          {
            'key': 'clipboardAutoClear',
            'label': loc.translate('settings.clipboard'),
            'type': 'value',
            'value': loc.translate('settings.clipboardValue')
          },
          {
            'key': 'gridSize',
            'label': loc.translate('settings.gridSize'),
            'type': 'slider',
            'min': 16.0,
            'max': 80.0,
            'value': settings.gridSize,
          },
          {
            'key': 'gridOpacity',
            'label': loc.translate('settings.gridOpacity'),
            'type': 'slider',
            'min': 0.0,
            'max': 0.15,
            'value': settings.gridOpacity,
          },
        ],
      },
      {
        'title': loc.translate('settings.data'),
        'items': [
          {'key': 'export', 'label': loc.translate('settings.export'), 'type': 'action'},
          {'key': 'cloudSync', 'label': loc.translate('settings.cloudSync'), 'type': 'toggle'},
          {'key': 'purge', 'label': loc.translate('settings.purge'), 'type': 'danger'},
        ],
      },
    ];

    bool getToggleValue(String key) {
      switch (key) {
        case 'biometricLock':
          return settings.biometricLock;
        case 'notificationAlerts':
          return settings.notificationAlerts;
        case 'cloudSync':
          return settings.cloudSync;
        default:
          return false;
      }
    }

    return Column(
      children: [
        StatusBar(
          title: loc.translate('statusBar.config'),
          status: 'online',
          statusText: loc.translate('statusBar.online'),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.only(top: 16, bottom: 80),
            children: [
              ...List.generate(sections.length, (sIdx) {
                final section = sections[sIdx];
                final items = section['items'] as List;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                      child: Text(
                        section['title'] as String,
                        style: theme.displayFont.copyWith(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: theme.primary,
                          letterSpacing: 0.12,
                        ),
                      ),
                    ),
                    Container(
                      margin: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(
                        color: theme.bgSurface,
                        border:
                            Border.all(color: theme.borderDefault, width: 1),
                        borderRadius: BorderRadius.circular(theme.radiusLg),
                        boxShadow: [
                          BoxShadow(
                            color: theme.primary.withValues(alpha: 0.05),
                            blurRadius: 20,
                            spreadRadius: 0,
                          ),
                        ],
                      ),
                      child: Column(
                        children: List.generate(items.length, (idx) {
                          final item = items[idx];
                          final type = item['type'] as String;
                          final isLast = idx == items.length - 1;
                          final label = item['label'] as String;
                          final value = type == 'value' ? item['value'] as String? : null;
                          final sliderMin = type == 'slider' ? item['min'] as double : null;
                          final sliderMax = type == 'slider' ? item['max'] as double : null;
                          final sliderValue = type == 'slider' ? item['value'] as double : null;

                          return _buildSettingRow(
                            theme: theme,
                            label: label,
                            type: type,
                            value: value,
                            isLast: isLast,
                            toggleValue: getToggleValue(item['key'] as String),
                            onToggle: () {
                              appState.toggleSetting(item['key'] as String);
                            },
                            onThemeTap: () {
                              themeProvider.cycleTheme();
                            },
                            themeDisplayName: themeProvider.themeDisplayName,
                            onLanguageTap: () {
                              languageProvider.toggleLanguage();
                            },
                            languageDisplayName: languageProvider.languageName,
                            sliderMin: sliderMin,
                            sliderMax: sliderMax,
                            sliderValue: sliderValue,
                            onSliderChanged: (newValue) {
                              final key = item['key'] as String;
                              if (key == 'gridSize') {
                                appState.updateGridSize(newValue);
                              } else if (key == 'gridOpacity') {
                                appState.updateGridOpacity(newValue);
                              }
                            },
                          );
                        }),
                      ),
                    ),
                    SizedBox(height: sIdx < sections.length - 1 ? 16 : 0),
                  ],
                );
              }),
              const SizedBox(height: 24),
              Center(
                child: Text(
                  loc.translate('settings.version'),
                  style: theme.monoFont.copyWith(
                    fontSize: 10,
                    color: theme.fgTertiary,
                    letterSpacing: 0.1,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSettingRow({
    required AppThemeData theme,
    required String label,
    required String type,
    required bool isLast,
    String? value,
    bool toggleValue = false,
    VoidCallback? onToggle,
    VoidCallback? onThemeTap,
    String? themeDisplayName,
    VoidCallback? onLanguageTap,
    String? languageDisplayName,
    double? sliderMin,
    double? sliderMax,
    double? sliderValue,
    ValueChanged<double>? onSliderChanged,
  }) {
    Color textColor = theme.fgPrimary;
    if (type == 'danger') {
      textColor = theme.error;
    }

    if (type == 'slider') {
      final val = sliderValue ?? 0;
      final min = sliderMin ?? 0;
      final max = sliderMax ?? 1;
      final isOpacity = max <= 1;
      final displayValue = isOpacity
          ? '${(val * 100).toStringAsFixed(0)}%'
          : '${val.toStringAsFixed(0)} px';

      return Container(
        padding: const EdgeInsets.fromLTRB(16, 10, 8, 10),
        decoration: BoxDecoration(
          border: isLast
              ? null
              : Border(
                  bottom: BorderSide(color: theme.borderDefault, width: 1),
                ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    label,
                    style: theme.monoFont.copyWith(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: textColor,
                      letterSpacing: 0.05,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: theme.primaryBg,
                    borderRadius: BorderRadius.circular(theme.radiusSm),
                    border: Border.all(color: theme.borderDefault, width: 1),
                  ),
                  child: Text(
                    displayValue,
                    style: theme.monoFont.copyWith(
                      fontSize: 12,
                      color: theme.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            SliderTheme(
              data: SliderThemeData(
                activeTrackColor: theme.primary,
                inactiveTrackColor: theme.borderDefault,
                thumbColor: theme.primary,
                trackHeight: 2,
                thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 8),
                overlayColor: theme.primary.withValues(alpha: 0.1),
              ),
              child: Slider(
                value: val,
                min: min,
                max: max,
                onChanged: onSliderChanged,
              ),
            ),
          ],
        ),
      );
    }

    return GestureDetector(
      onTap: () {
        if (type == 'toggle' && onToggle != null) {
          onToggle();
        } else if (type == 'theme' && onThemeTap != null) {
          onThemeTap();
        } else if (type == 'language' && onLanguageTap != null) {
          onLanguageTap();
        }
      },
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          border: isLast
              ? null
              : Border(
                  bottom: BorderSide(color: theme.borderDefault, width: 1),
                ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: theme.monoFont.copyWith(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: textColor,
                  letterSpacing: 0.05,
                ),
              ),
            ),
            if (type == 'toggle')
              Switch(
                value: toggleValue,
                onChanged: (_) => onToggle?.call(),
                activeThumbColor: theme.primary,
                activeTrackColor: theme.primary.withValues(alpha: 0.5),
                inactiveThumbColor: theme.bgPrimary,
                inactiveTrackColor: theme.fgTertiary.withValues(alpha: 0.3),
              )
            else if (type == 'value')
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    value ?? '',
                    style: theme.monoFont.copyWith(
                      fontSize: 13,
                      color: theme.fgSecondary,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(Icons.chevron_right,
                      size: 18, color: theme.fgTertiary),
                ],
              )
            else if (type == 'theme')
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    themeDisplayName ?? '',
                    style: theme.monoFont.copyWith(
                      fontSize: 13,
                      color: theme.fgSecondary,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(Icons.chevron_right,
                      size: 18, color: theme.fgTertiary),
                ],
              )
            else if (type == 'language')
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    languageDisplayName ?? '',
                    style: theme.monoFont.copyWith(
                      fontSize: 13,
                      color: theme.fgSecondary,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(Icons.chevron_right,
                      size: 18, color: theme.fgTertiary),
                ],
              )
            else if (type == 'action')
              Icon(Icons.chevron_right, size: 18, color: theme.fgTertiary)
            else if (type == 'danger')
              Icon(Icons.chevron_right, size: 18, color: theme.error),
          ],
        ),
      ),
    );
  }
}
