import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../widgets/status_bar.dart';
import '../providers/providers.dart';
import '../widgets/token_card.dart';
import '../l10n/app_localizations.dart';

/// 令牌列表页（首页）
class TokenListPage extends ConsumerWidget {
  const TokenListPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appState = ref.watch(appStateProvider);
    final theme = ref.watch(themeProvider).theme;
    final loc = AppLocalizations.of(context);
    final profile = appState.profile;
    final tokens = appState.tokens;

    return Column(
      children: [
        StatusBar(
          title: loc.translate('statusBar.tokens'),
          status: 'online',
          statusText: loc.translate('statusBar.online'),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.only(top: 16, bottom: 80),
            children: [
              // 用户信息头部
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                profile.codename,
                                style: theme.displayFont.copyWith(
                                  fontSize: 20, fontWeight: FontWeight.w700,
                                  color: theme.fgPrimary, letterSpacing: 0.08,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: theme.accentBg,
                                  border: Border.all(
                                      color: theme.accentBorder, width: 1),
                                ),
                                child: Text(
                                  '${loc.translate('profile.level')}${profile.level}',
                                  style: theme.monoFont.copyWith(
                                    fontSize: 10, fontWeight: FontWeight.w600,
                                    color: theme.accent,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${loc.translate('tokens.totalXp')}: ${profile.xp}',
                            style: theme.monoFont.copyWith(
                              fontSize: 11, color: theme.fgTertiary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        border: Border.all(color: theme.primaryBorder, width: 1),
                      ),
                      child: Text(
                        profile.clearance,
                        style: theme.displayFont.copyWith(
                          fontSize: 10, fontWeight: FontWeight.w700,
                          color: theme.primary, letterSpacing: 0.1,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // 搜索框
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Container(
                  decoration: BoxDecoration(
                    color: theme.bgSecondary,
                    border: Border.all(color: theme.borderDefault, width: 1),
                    borderRadius: BorderRadius.circular(theme.radiusSm),
                  ),
                  child: TextField(
                    style: theme.monoFont.copyWith(
                      fontSize: 12, color: theme.fgPrimary,
                    ),
                    decoration: InputDecoration(
                      hintText: loc.translate('tokens.search'),
                      hintStyle: theme.monoFont.copyWith(
                        fontSize: 12, color: theme.fgTertiary,
                      ),
                      prefixIcon: Icon(
                        Icons.search, size: 16, color: theme.fgTertiary,
                      ),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 10),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // 标题行
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      loc.translate('tokens.section'),
                      style: theme.displayFont.copyWith(
                        fontSize: 11, fontWeight: FontWeight.w600,
                        color: theme.fgSecondary, letterSpacing: 0.12,
                      ),
                    ),
                    Text(
                      '${appState.activeTokensCount} ${loc.translate('tokens.active')}',
                      style: theme.monoFont.copyWith(
                        fontSize: 11, color: theme.fgTertiary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // Token 列表
              if (tokens.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(40),
                  child: Center(
                    child: Text(
                      loc.translate('tokens.empty'),
                      style: theme.monoFont.copyWith(
                        fontSize: 13, color: theme.fgTertiary,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                )
              else
                ...tokens.map((token) => TokenCard(
                  token: token,
                  onTap: () => context.push('/tokens/${token.id}'),
                )),
            ],
          ),
        ),
      ],
    );
  }
}
