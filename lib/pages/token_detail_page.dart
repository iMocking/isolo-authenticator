import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/providers.dart';
import '../models/enums.dart';
import '../models/verification_log.dart';
import '../l10n/app_localizations.dart';
import '../widgets/otp_display.dart';

/// 令牌详情页
class TokenDetailPage extends ConsumerWidget {
  final String tokenId;

  const TokenDetailPage({super.key, required this.tokenId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appState = ref.watch(appStateProvider);
    final theme = ref.watch(themeProvider).theme;
    final loc = AppLocalizations.of(context);
    final token = appState.getTokenById(tokenId);
    final logs = appState.getLogsByTokenId(tokenId);

    if (token == null) {
      return Scaffold(
        backgroundColor: theme.bgPrimary,
        body: Center(child: Text(loc.translate('detail.notFound'))),
      );
    }

    return Scaffold(
      backgroundColor: theme.bgPrimary,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(children: [
          // 返回按钮
          Padding(
            padding: const EdgeInsets.only(top: 12, left: 4),
            child: Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: () => Navigator.pop(context),
                icon: Icon(Icons.arrow_back_ios, size: 16, color: theme.primary),
                label: Text(loc.translate('detail.return'),
                  style: theme.monoFont.copyWith(fontSize: 13, color: theme.primary, letterSpacing: 0.12)),
              ),
            ),
          ),

          // 令牌名称
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(token.name,
                  style: theme.monoFont.copyWith(fontSize: 18, fontWeight: FontWeight.w600,
                    color: theme.fgPrimary, letterSpacing: 0.12)),
                const SizedBox(width: 12),
                Transform.rotate(angle: -0.05,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(border: Border.all(color: theme.accent, width: 1.5)),
                    child: Text(loc.translate('detail.classified'),
                      style: theme.displayFont.copyWith(fontSize: 10, fontWeight: FontWeight.w700,
                        color: theme.accent, letterSpacing: 0.15)),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 40),

          // OTP 显示 + 倒计时 + 操作按钮
          OtpDisplay(tokenId: tokenId, secret: token.secret),
          const SizedBox(height: 32),

          // 验证记录
          _buildMissionLog(theme, logs, appState, loc),
          const SizedBox(height: 24),

          // XP 横幅
          _buildXpBanner(theme, token.xp, loc),

          // 底部留白
          const SizedBox(height: 60),
        ]),
      ),
    ),
    );
  }

  Widget _buildMissionLog(AppThemeData theme, List<VerificationLog> logs, AppState appState, AppLocalizations loc) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.bgSecondary,
        border: Border.all(color: theme.borderDefault, width: 1),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(loc.translate('detail.missionLog'),
          style: theme.monoFont.copyWith(fontSize: 11, fontWeight: FontWeight.w600,
            color: theme.fgSecondary, letterSpacing: 0.12)),
        const SizedBox(height: 12),
        if (logs.isEmpty)
          Padding(padding: const EdgeInsets.all(8),
            child: Text(loc.translate('detail.noRecords'),
              style: theme.monoFont.copyWith(fontSize: 11, color: theme.fgTertiary)))
        else
          ...List.generate(logs.length > 5 ? 5 : logs.length, (index) {
            final log = logs[index];
            final isSuccess = log.status == VerificationStatus.success;
            return Padding(padding: const EdgeInsets.only(bottom: 8),
              child: Row(children: [
                Text(isSuccess ? loc.translate('detail.verified') : loc.translate('detail.denied'),
                  style: theme.monoFont.copyWith(fontSize: 11,
                    color: isSuccess ? theme.success : theme.error, letterSpacing: 0.12)),
                const Spacer(),
                Text('// ${appState.formatTime(log.timestamp)} //',
                  style: theme.monoFont.copyWith(fontSize: 11, color: theme.fgTertiary, letterSpacing: 0.12)),
                const SizedBox(width: 16),
                Text(isSuccess ? loc.translate('detail.success') : loc.translate('detail.expired'),
                  style: theme.monoFont.copyWith(fontSize: 11,
                    color: isSuccess ? theme.success : theme.error, letterSpacing: 0.12)),
              ]));
          }),
      ]),
    );
  }

  Widget _buildXpBanner(AppThemeData theme, int xp, AppLocalizations loc) {
    return Center(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        decoration: BoxDecoration(
          color: theme.accentBg,
          border: Border.all(color: theme.accentBorder, width: 1),
          boxShadow: [BoxShadow(color: theme.accent.withValues(alpha: 0.15), blurRadius: 20)],
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(Icons.star, size: 16, color: theme.accent),
          const SizedBox(width: 8),
          Text('+$xp ${loc.translate('detail.xpEarned')}',
            style: theme.displayFont.copyWith(fontSize: 14, fontWeight: FontWeight.w700,
              color: theme.accent, letterSpacing: 0.12)),
        ]),
      ),
    );
  }
}
