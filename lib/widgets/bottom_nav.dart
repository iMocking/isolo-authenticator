import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../l10n/app_localizations.dart';

class BottomNav extends StatelessWidget {
  final int currentIndex;
  final void Function(int) onTap;

  const BottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Provider.of<AppThemeProvider>(context).theme;
    final loc = AppLocalizations.of(context);

    final items = [
      _NavItem(icon: Icons.vpn_key, label: loc.translate('nav.tokens')),
      _NavItem(icon: Icons.qr_code_scanner, label: loc.translate('nav.scan')),
      _NavItem(icon: Icons.settings, label: loc.translate('nav.config')),
      _NavItem(icon: Icons.person_outline, label: loc.translate('nav.agent')),
    ];

    return Container(
      height: 64 + MediaQuery.of(context).padding.bottom,
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).padding.bottom,
      ),
      decoration: BoxDecoration(
        color: theme.bgSecondary,
        border: Border(
          top: BorderSide(color: theme.borderDefault, width: 1),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: List.generate(items.length, (index) {
          final isActive = currentIndex == index;
          final item = items[index];
          return Expanded(
            child: GestureDetector(
              onTap: () => onTap(index),
              behavior: HitTestBehavior.opaque,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: 24,
                    height: 24,
                    child: Icon(
                      item.icon,
                      size: 20,
                      color:
                          isActive ? theme.primary : theme.fgTertiary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    item.label,
                    style: theme.displayFont.copyWith(
                      fontSize: 10,
                      color: isActive
                          ? theme.primary
                          : theme.fgTertiary,
                      fontWeight: isActive
                          ? FontWeight.w500
                          : FontWeight.w400,
                      letterSpacing: 0.08,
                    ),
                  ),
                  const SizedBox(height: 2),
                  if (isActive)
                    Container(
                      width: 16,
                      height: 2,
                      decoration: BoxDecoration(
                        color: theme.primary,
                        borderRadius: BorderRadius.circular(1),
                      ),
                    ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }
}

class _NavItem {
  final IconData icon;
  final String label;

  _NavItem({required this.icon, required this.label});
}
