import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../widgets/status_bar.dart';
import '../providers/providers.dart';
import '../models/enums.dart';
import '../models/user_profile.dart';
import '../l10n/app_localizations.dart';
import '../widgets/painters/stat_corner_painter.dart';
import '../widgets/painters/badge_clipper.dart';
import '../models/achievement.dart';

/// 用户档案页
class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appState = ref.watch(appStateProvider);
    final theme = ref.watch(themeProvider).theme;
    final loc = AppLocalizations.of(context);
    final profile = appState.profile;

    return Column(children: [
      StatusBar(title: loc.translate('statusBar.profile'),
        status: 'online', statusText: loc.translate('profile.synced')),
      Expanded(child: ListView(
        padding: const EdgeInsets.only(top: 32, bottom: 80),
        children: [
          _buildProfileHeader(theme, loc, profile),
          const SizedBox(height: 24),
          _buildStatsGrid(theme, loc, profile),
          const SizedBox(height: 24),
          _buildAchievements(theme, loc, appState),
          const SizedBox(height: 24),
          _buildActionButtons(theme, loc, context, ref),
        ],
      )),
    ]);
  }

  Widget _buildProfileHeader(AppThemeData theme, AppLocalizations loc, UserProfile profile) {
    return Center(child: Column(children: [
      Container(width: 80, height: 80,
        decoration: BoxDecoration(shape: BoxShape.circle,
          border: Border.all(color: theme.primary, width: 2), color: theme.bgSurface,
          boxShadow: [BoxShadow(color: theme.primary.withValues(alpha: 0.15), blurRadius: 20)]),
        child: Icon(Icons.person_outline, size: 40, color: theme.primary.withValues(alpha: 0.7))),
      const SizedBox(height: 16),
      Text(profile.codename, style: theme.displayFont.copyWith(fontSize: 28, fontWeight: FontWeight.w700,
        color: theme.fgPrimary, letterSpacing: 0.08,
        shadows: [Shadow(color: theme.primary.withValues(alpha: 0.2), blurRadius: 16)])),
      const SizedBox(height: 12),
      Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        decoration: BoxDecoration(color: theme.accentBg,
          border: Border.all(color: theme.accentBorder, width: 1),
          borderRadius: BorderRadius.circular(theme.radiusSm)),
        child: Text('${loc.translate('profile.clearanceLevel')}${profile.level}',
          style: theme.monoFont.copyWith(fontSize: 12, fontWeight: FontWeight.w600,
            color: theme.accent, letterSpacing: 0.1))),
      const SizedBox(height: 8),
      Text('${loc.translate('profile.operativeSince')}: ${profile.operativeSince}',
        style: theme.monoFont.copyWith(fontSize: 11, color: theme.fgTertiary)),
    ]));
  }

  Widget _buildStatsGrid(AppThemeData theme, AppLocalizations loc, UserProfile profile) {
    return Padding(padding: const EdgeInsets.symmetric(horizontal: 16),
      child: GridView.count(shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
        crossAxisCount: 2, mainAxisSpacing: 12, crossAxisSpacing: 12, childAspectRatio: 1.4,
        children: [
          _statCard(theme, loc.translate('profile.totalXp'), profile.xp.toString(), theme.primary),
          _statCard(theme, loc.translate('profile.missions'), profile.missions.toString(), theme.primary),
          _statCard(theme, loc.translate('profile.streak'), '${profile.streak} ${loc.translate('profile.days')}', theme.success),
          _statCard(theme, loc.translate('profile.rank'), profile.rank, theme.accent),
        ]));
  }

  Widget _statCard(AppThemeData theme, String label, String value, Color color) {
    return Container(
      decoration: BoxDecoration(color: theme.bgSurface,
        border: Border.all(color: theme.borderDefault, width: 1),
        borderRadius: BorderRadius.circular(theme.radiusLg),
        boxShadow: [BoxShadow(color: theme.primary.withValues(alpha: 0.08), blurRadius: 20)]),
      child: Stack(clipBehavior: Clip.none, children: [
        Positioned(top: -1, left: -1,
          child: SizedBox(width: 10, height: 10,
            child: CustomPaint(painter: StatCornerPainter(color, 1.0)))),
        Padding(padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(label, style: theme.monoFont.copyWith(
              fontSize: 11, fontWeight: FontWeight.w500, color: theme.fgTertiary, letterSpacing: 0.1)),
            const SizedBox(height: 8),
            Text(value, style: theme.displayFont.copyWith(fontSize: 28, fontWeight: FontWeight.w700, color: color,
              shadows: [Shadow(color: color.withValues(alpha: 0.15), blurRadius: 12)])),
          ])),
      ]));
  }

  Widget _buildAchievements(AppThemeData theme, AppLocalizations loc, AppState appState) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Padding(padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text(loc.translate('profile.achievements'),
            style: theme.displayFont.copyWith(fontSize: 11, fontWeight: FontWeight.w600,
              color: theme.fgSecondary, letterSpacing: 0.12)),
          Text('${appState.achievements.where((a) => a.unlocked).length} / ${appState.achievements.length}',
            style: theme.monoFont.copyWith(fontSize: 11, color: theme.fgTertiary)),
        ])),
      const SizedBox(height: 12),
      Padding(padding: const EdgeInsets.symmetric(horizontal: 16),
        child: GridView.count(shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 3, mainAxisSpacing: 12, crossAxisSpacing: 12, childAspectRatio: 1.0,
          children: appState.achievements.map<Widget>((Achievement badge) {
            final color = _achColor(theme, badge.color);
            final bgColor = _achBg(theme, badge.color);
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
              decoration: BoxDecoration(color: theme.bgSurface,
                border: Border.all(color: _achBorder(theme, badge.color), width: 1),
                borderRadius: BorderRadius.circular(theme.radiusMd)),
              child: Opacity(opacity: badge.unlocked ? 1 : 0.4,
                child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Container(width: 40, height: 40,
                    decoration: BoxDecoration(color: bgColor,
                      borderRadius: BorderRadius.circular(theme.radiusSm)),
                    child: ClipPath(clipper: const BadgeClipper(),
                      child: Container(color: bgColor,
                        child: Center(child: Icon(badge.icon, size: 18, color: color))))),
                  const SizedBox(height: 8),
                  Text(loc.translate(achievementNameKey(badge.id)), textAlign: TextAlign.center,
                    style: theme.monoFont.copyWith(fontSize: 10, fontWeight: FontWeight.w500,
                      color: color, letterSpacing: 0.05)),
                ])));
          }).toList())),
    ]);
  }

  Widget _buildActionButtons(AppThemeData theme, AppLocalizations loc,
      BuildContext context, WidgetRef ref) {
    return Padding(padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(children: [
        Expanded(child: OutlinedButton.icon(
          onPressed: () => _showEditProfileDialog(context, ref, theme, loc),
          icon: Icon(Icons.edit, size: 18, color: theme.primary),
          label: Text(loc.translate('profile.editProfile'),
            style: theme.displayFont.copyWith(fontSize: 14, fontWeight: FontWeight.w600, color: theme.primary)),
          style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14),
            side: BorderSide(color: theme.primary, width: 1),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(theme.radiusMd))))),
        const SizedBox(width: 12),
        Expanded(child: OutlinedButton.icon(
          onPressed: () => _exportData(context, ref, theme, loc),
          icon: Icon(Icons.download, size: 18, color: theme.fgTertiary),
          label: Text(loc.translate('profile.exportData'),
            style: theme.displayFont.copyWith(fontSize: 14, fontWeight: FontWeight.w600, color: theme.fgTertiary)),
          style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14),
            side: BorderSide(color: theme.fgTertiary, width: 1),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(theme.radiusMd))))),
      ]));
  }

  /// 编辑档案对话框
  void _showEditProfileDialog(BuildContext context, WidgetRef ref,
      AppThemeData theme, AppLocalizations loc) {
    final appState = ref.read(appStateProvider);
    final controller = TextEditingController(text: appState.profile.codename);

    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: theme.bgSurface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(theme.radiusLg),
          side: BorderSide(color: theme.borderDefault, width: 1),
        ),
        title: Text(loc.translate('profile.editCodename'),
          style: theme.displayFont.copyWith(
            fontSize: 14, fontWeight: FontWeight.w600, color: theme.primary)),
        content: TextField(
          controller: controller,
          autofocus: true,
          style: theme.monoFont.copyWith(
            fontSize: 14, color: theme.fgPrimary),
          decoration: InputDecoration(
            hintText: loc.translate('profile.codename'),
            hintStyle: theme.monoFont.copyWith(
              fontSize: 14, color: theme.fgTertiary),
            filled: true, fillColor: theme.bgPrimary,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(theme.radiusSm),
              borderSide: BorderSide(color: theme.borderDefault)),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16, vertical: 12),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(loc.translate('detail.return'),
              style: theme.monoFont.copyWith(
                fontSize: 12, color: theme.fgTertiary))),
          TextButton(
            onPressed: () {
              final newName = controller.text.trim().toUpperCase();
              if (newName.isNotEmpty) {
                appState.updateProfile(
                  appState.profile.copyWith(codename: newName));
              }
              Navigator.of(ctx).pop();
            },
            child: Text(loc.translate('profile.save'),
              style: theme.monoFont.copyWith(
                fontSize: 12, color: theme.primary))),
        ],
      ),
    );
  }

  /// 导出数据到剪贴板
  void _exportData(BuildContext context, WidgetRef ref,
      AppThemeData theme, AppLocalizations loc) {
    final appState = ref.read(appStateProvider);
    final tokens = appState.tokens;
    final profile = appState.profile;

    // 构建导出数据（不包含密钥明文）
    final exportData = {
      'exportVersion': '1.0',
      'exportedAt': DateTime.now().toIso8601String(),
      'profile': profile.toJson(),
      'tokens': tokens.map((t) => {
        'id': t.id,
        'name': t.name,
        'issuer': t.issuer,
        'xp': t.xp,
        'createdAt': t.createdAt.toIso8601String(),
      }).toList(),
      'achievements': appState.achievements.map((a) => a.toJson()).toList(),
    };

    final jsonStr = const JsonEncoder.withIndent('  ').convert(exportData);
    Clipboard.setData(ClipboardData(text: jsonStr));

    // 由于 context 可能在对话框关闭后无效，使用 ScaffoldMessenger
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(loc.translate('profile.exportDone'),
          style: theme.monoFont.copyWith(
            fontSize: 12, color: theme.fgPrimary)),
        backgroundColor: theme.bgElevated,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  Color _achColor(AppThemeData theme, AchievementColor color) {
    switch (color) { case AchievementColor.primary: return theme.primary; case AchievementColor.accent: return theme.accent; case AchievementColor.success: return theme.success; }
  }
  Color _achBg(AppThemeData theme, AchievementColor color) {
    switch (color) { case AchievementColor.primary: return theme.primaryBg; case AchievementColor.accent: return theme.accentBg; case AchievementColor.success: return theme.successBg; }
  }
  Color _achBorder(AppThemeData theme, AchievementColor color) {
    switch (color) { case AchievementColor.primary: return theme.primaryBorder; case AchievementColor.accent: return theme.accentBorder; case AchievementColor.success: return theme.success.withValues(alpha: 0.25); }
  }

  /// 根据成就 ID 返回对应的翻译键名
  String achievementNameKey(String id) {
    switch (id) {
      case '1': return 'achievement.firstLogin';
      case '2': return 'achievement.hundredScans';
      case '3': return 'achievement.ironclad';
      case '4': return 'achievement.speedDemon';
      case '5': return 'achievement.nightOwl';
      case '6': return 'achievement.legendary';
      default: return id;
    }
  }
}
