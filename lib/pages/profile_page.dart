import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../widgets/status_bar.dart';
import '../theme/app_theme.dart';
import '../providers/app_state.dart';
import '../models/enums.dart';
import '../l10n/app_localizations.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);
    final theme = Provider.of<AppThemeProvider>(context).theme;
    final themeProvider = Provider.of<AppThemeProvider>(context);
    final loc = AppLocalizations.of(context);
    final profile = appState.profile;

    final stats = [
      {'label': loc.translate('profile.totalXp'), 'value': profile.xp.toString(), 'color': 'primary'},
      {'label': loc.translate('profile.missions'), 'value': profile.missions.toString(), 'color': 'primary'},
      {'label': loc.translate('profile.streak'), 'value': '${profile.streak} ${loc.translate('profile.days')}', 'color': 'success'},
      {'label': loc.translate('profile.rank'), 'value': profile.rank, 'color': 'accent'},
    ];

    Color getStatColor(String colorName) {
      switch (colorName) {
        case 'primary':
          return theme.primary;
        case 'accent':
          return theme.accent;
        case 'success':
          return theme.success;
        default:
          return theme.primary;
      }
    }

    Color getAchievementColor(AchievementColor color) {
      switch (color) {
        case AchievementColor.primary:
          return theme.primary;
        case AchievementColor.accent:
          return theme.accent;
        case AchievementColor.success:
          return theme.success;
      }
    }

    Color getAchievementBg(AchievementColor color) {
      switch (color) {
        case AchievementColor.primary:
          return theme.primaryBg;
        case AchievementColor.accent:
          return theme.accentBg;
        case AchievementColor.success:
          return theme.successBg;
      }
    }

    Color getAchievementBorder(AchievementColor color) {
      switch (color) {
        case AchievementColor.primary:
          return theme.primaryBorder;
        case AchievementColor.accent:
          return theme.accentBorder;
        case AchievementColor.success:
          return theme.success.withValues(alpha: 0.25);
      }
    }

    return Column(
      children: [
        StatusBar(
          title: loc.translate('statusBar.profile'),
          status: 'online',
          statusText: loc.translate('profile.synced'),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.only(top: 32, bottom: 80),
            children: [
              Center(
                child: Column(
                  children: [
                    Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: theme.primary, width: 2),
                        color: theme.bgSurface,
                        boxShadow: [
                          BoxShadow(
                            color: theme.primary.withValues(alpha: 0.15),
                            blurRadius: 20,
                            spreadRadius: 0,
                          ),
                        ],
                      ),
                      child: Icon(
                        Icons.person_outline,
                        size: 40,
                        color: theme.primary.withValues(alpha: 0.7),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      profile.codename,
                      style: theme.displayFont.copyWith(
                        fontSize: 28,
                        fontWeight: FontWeight.w700,
                        color: theme.fgPrimary,
                        letterSpacing: 0.08,
                        shadows: [
                          Shadow(
                            color: theme.primary.withValues(alpha: 0.2),
                            blurRadius: 16,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(
                        color: theme.accentBg,
                        border: Border.all(color: theme.accentBorder, width: 1),
                        borderRadius: BorderRadius.circular(theme.radiusSm),
                      ),
                      child: Text(
                        '${loc.translate('profile.clearanceLevel')}${profile.level}',
                        style: theme.monoFont.copyWith(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: theme.accent,
                          letterSpacing: 0.1,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${loc.translate('profile.operativeSince')}: ${profile.operativeSince}',
                      style: theme.monoFont.copyWith(
                        fontSize: 11,
                        color: theme.fgTertiary,
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextButton(
                      onPressed: () {
                        themeProvider.cycleTheme();
                      },
                      child: Text(
                        '${loc.translate('profile.theme')}${themeProvider.themeDisplayName}',
                        style: theme.monoFont.copyWith(
                          fontSize: 11,
                          color: theme.fgTertiary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: 2,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 1.5,
                  children: List.generate(stats.length, (index) {
                    final stat = stats[index];
                    final color = getStatColor(stat['color'] as String);
                    return Container(
                      decoration: BoxDecoration(
                        color: theme.bgSurface,
                        border: Border.all(color: theme.borderDefault, width: 1),
                        borderRadius: BorderRadius.circular(theme.radiusLg),
                        boxShadow: stat['color'] == 'primary'
                            ? [
                                BoxShadow(
                                  color: theme.primary.withValues(alpha: 0.08),
                                  blurRadius: 20,
                                  spreadRadius: 0,
                                ),
                              ]
                            : null,
                      ),
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Positioned(
                            top: -1,
                            left: -1,
                            child: _buildStatCorner(color),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  stat['label'] as String,
                                  style: theme.monoFont.copyWith(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w500,
                                    color: theme.fgTertiary,
                                    letterSpacing: 0.1,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  stat['value'] as String,
                                  style: theme.displayFont.copyWith(
                                    fontSize: 28,
                                    fontWeight: FontWeight.w700,
                                    color: color,
                                    shadows: [
                                      Shadow(
                                        color: color.withValues(alpha: 0.15),
                                        blurRadius: 12,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ),
              ),
              const SizedBox(height: 24),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      loc.translate('profile.achievements'),
                      style: theme.displayFont.copyWith(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: theme.fgSecondary,
                        letterSpacing: 0.12,
                      ),
                    ),
                    Text(
                      '${appState.achievements.where((a) => a.unlocked).length} / ${appState.achievements.length}',
                      style: theme.monoFont.copyWith(
                        fontSize: 11,
                        color: theme.fgTertiary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 120,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: appState.achievements.length,
                  itemBuilder: (context, index) {
                    final badge = appState.achievements[index];
                    final color = getAchievementColor(badge.color);
                    final bgColor = getAchievementBg(badge.color);
                    final borderColor = getAchievementBorder(badge.color);
                    return Container(
                      width: 100,
                      margin: EdgeInsets.only(
                          right: index < appState.achievements.length - 1
                              ? 12
                              : 0),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 16),
                      decoration: BoxDecoration(
                        color: theme.bgSurface,
                        border: Border.all(color: borderColor, width: 1),
                        borderRadius: BorderRadius.circular(theme.radiusMd),
                      ),
                      child: Opacity(
                        opacity: badge.unlocked ? 1 : 0.4,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: bgColor,
                                borderRadius:
                                    BorderRadius.circular(theme.radiusSm),
                              ),
                              child: ClipPath(
                                clipper: _BadgeClipper(),
                                child: Container(
                                  color: bgColor,
                                  child: Center(
                                    child: Icon(
                                      badge.icon,
                                      size: 18,
                                      color: color,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              badge.name,
                              textAlign: TextAlign.center,
                              style: theme.monoFont.copyWith(
                                fontSize: 10,
                                fontWeight: FontWeight.w500,
                                color: color,
                                letterSpacing: 0.05,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 24),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {},
                        icon: Icon(Icons.edit, size: 18, color: theme.primary),
                        label: Text(
                          loc.translate('profile.editProfile'),
                          style: theme.displayFont.copyWith(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: theme.primary,
                            letterSpacing: 0.12,
                          ),
                        ),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          side: BorderSide(color: theme.primary, width: 1),
                          shape: RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius.circular(theme.radiusMd),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {},
                        icon: Icon(Icons.download,
                            size: 18, color: theme.fgTertiary),
                        label: Text(
                          loc.translate('profile.exportData'),
                          style: theme.displayFont.copyWith(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: theme.fgTertiary,
                            letterSpacing: 0.12,
                          ),
                        ),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          side:
                              BorderSide(color: theme.fgTertiary, width: 1),
                          shape: RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius.circular(theme.radiusMd),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStatCorner(Color color) {
    const size = 10.0;
    const lineWidth = 1.0;
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _StatCornerPainter(color, lineWidth),
      ),
    );
  }
}

class _StatCornerPainter extends CustomPainter {
  final Color color;
  final double lineWidth;

  _StatCornerPainter(this.color, this.lineWidth);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = lineWidth
      ..style = PaintingStyle.stroke;

    canvas.drawLine(Offset.zero, Offset(size.width, 0), paint);
    canvas.drawLine(Offset.zero, Offset(0, size.height), paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _BadgeClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path()
      ..moveTo(size.width * 0.1, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width, size.height * 0.8)
      ..lineTo(size.width * 0.9, size.height)
      ..lineTo(0, size.height)
      ..lineTo(0, size.height * 0.2)
      ..close();
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}
