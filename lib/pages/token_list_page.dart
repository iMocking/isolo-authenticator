import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../widgets/status_bar.dart';
import '../widgets/token_card.dart';
import '../theme/app_theme.dart';
import '../providers/app_state.dart';
import '../l10n/app_localizations.dart';

class TokenListPage extends StatefulWidget {
  const TokenListPage({super.key});

  @override
  State<TokenListPage> createState() => _TokenListPageState();
}

class _TokenListPageState extends State<TokenListPage> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);
    final theme = Provider.of<AppThemeProvider>(context).theme;
    final loc = AppLocalizations.of(context);

    final filteredTokens = _searchQuery.isEmpty
        ? appState.tokens
        : appState.tokens
            .where((t) =>
                t.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
                t.issuer.toLowerCase().contains(_searchQuery.toLowerCase()))
            .toList();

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
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: theme.primaryBg,
                        borderRadius: BorderRadius.circular(theme.radiusSm),
                        border: Border.all(color: theme.borderStrong, width: 1),
                      ),
                      child: Icon(
                        Icons.person_outline,
                        color: theme.primary,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  appState.profile.codename,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.displayFont.copyWith(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: theme.fgPrimary,
                                    letterSpacing: 0.05,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: theme.warningBg,
                                  borderRadius:
                                      BorderRadius.circular(theme.radiusSm),
                                ),
                                child: Text(
                                  '${loc.translate('profile.level')}${appState.profile.level}',
                                  style: theme.monoFont.copyWith(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                    color: theme.warning,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(
                            loc.translate('profile.clearance'),
                            style: theme.monoFont.copyWith(
                              fontSize: 11,
                              color: theme.fgTertiary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          loc.translate('profile.totalXp'),
                          style: theme.monoFont.copyWith(
                            fontSize: 10,
                            color: theme.fgTertiary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          appState.profile.xp.toString(),
                          style: theme.displayFont.copyWith(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: theme.accent,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: TextField(
                  controller: _searchController,
                  onChanged: (value) {
                    setState(() {
                      _searchQuery = value;
                    });
                  },
                  style: theme.monoFont.copyWith(
                    fontSize: 13,
                    color: theme.fgPrimary,
                  ),
                  decoration: InputDecoration(
                    hintText: loc.translate('search.hint'),
                    hintStyle: theme.monoFont.copyWith(
                      fontSize: 13,
                      color: theme.fgTertiary,
                    ),
                    prefixIcon: Icon(
                      Icons.search,
                      size: 18,
                      color: theme.fgTertiary,
                    ),
                    filled: true,
                    fillColor: theme.bgSurface,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(theme.radiusMd),
                      borderSide:
                          BorderSide(color: theme.borderDefault, width: 1),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(theme.radiusMd),
                      borderSide:
                          BorderSide(color: theme.borderDefault, width: 1),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(theme.radiusMd),
                      borderSide:
                          BorderSide(color: theme.primary, width: 1),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 12),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      loc.translate('tokens.section'),
                      style: theme.displayFont.copyWith(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: theme.fgSecondary,
                        letterSpacing: 0.12,
                      ),
                    ),
                    Text(
                      '${filteredTokens.length} ${loc.translate('tokens.active')}',
                      style: theme.monoFont.copyWith(
                        fontSize: 11,
                        color: theme.fgTertiary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              ...List.generate(filteredTokens.length, (index) {
                final token = filteredTokens[index];
                return TokenCard(
                  token: token,
                  onTap: () {
                    Navigator.pushNamed(
                      context,
                      '/token-detail',
                      arguments: token.id,
                    );
                  },
                );
              }),
            ],
          ),
        ),
      ],
    );
  }
}
