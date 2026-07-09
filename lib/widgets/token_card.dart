import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/token.dart';
import '../providers/providers.dart';
import '../utils/otp_util.dart';
import '../l10n/app_localizations.dart';
import 'painters/card_corner_painter.dart';
import 'painters/card_ring_painter.dart';

/// 令牌卡片组件（展示 OTP 代码 + 倒计时）
class TokenCard extends ConsumerStatefulWidget {
  final Token token;
  final VoidCallback? onTap;

  const TokenCard({
    super.key,
    required this.token,
    this.onTap,
  });

  @override
  ConsumerState<TokenCard> createState() => _TokenCardState();
}

class _TokenCardState extends ConsumerState<TokenCard> {
  late String _code;
  late int _remaining;
  late Timer _timer;

  @override
  void initState() {
    super.initState();
    _code = OtpUtil.generateTOTP(widget.token.secret);
    _remaining = OtpUtil.getRemainingSeconds();
    _startTimer();
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      final newRemaining = OtpUtil.getRemainingSeconds();
      if (newRemaining > _remaining) {
        setState(() {
          _code = OtpUtil.generateTOTP(widget.token.secret);
          _remaining = newRemaining;
        });
      } else {
        setState(() => _remaining = newRemaining);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = ref.watch(themeProvider).theme;
    final isWarning = _remaining <= 10;
    final isError = _remaining <= 5;

    final ringColor = isError
        ? theme.error
        : isWarning
            ? theme.warning
            : theme.success;

    final codeColor = isError
        ? theme.error
        : isWarning
            ? theme.warning
            : theme.primary;

    final borderColor = isError
        ? theme.error.withValues(alpha: 0.25)
        : theme.borderDefault;

    const strokeWidth = 2.0;
    const radius = 15.0;
    final progress = _remaining / 30;

    return GestureDetector(
      onTap: widget.onTap,
      child: Container(
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        decoration: BoxDecoration(
          color: theme.bgSurface,
          border: Border.all(color: borderColor, width: 1),
          borderRadius: BorderRadius.circular(theme.radiusLg),
          boxShadow: [
            if (isError)
              BoxShadow(
                color: theme.error.withValues(alpha: 0.2),
                blurRadius: 20,
              )
            else
              BoxShadow(
                color: theme.primary.withValues(alpha: 0.08),
                blurRadius: 20,
              ),
          ],
        ),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              top: -1, left: -1,
              child: _buildCorner(theme, isError, 'tl'),
            ),
            Positioned(
              top: -1, right: -1,
              child: _buildCorner(theme, isError, 'tr'),
            ),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  // 图标
                  Container(
                    width: 36, height: 36,
                    decoration: BoxDecoration(
                      color: isError ? theme.errorBg : theme.primaryBg,
                      borderRadius: BorderRadius.circular(theme.radiusMd),
                      border: Border.all(
                        color: isError
                            ? theme.error.withValues(alpha: 0.25)
                            : theme.borderDefault,
                        width: 1,
                      ),
                    ),
                    child: Icon(
                      widget.token.icon, size: 18,
                      color: isError ? theme.error : theme.primary,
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
                                widget.token.name,
                                overflow: TextOverflow.ellipsis,
                                style: theme.displayFont.copyWith(
                                  fontSize: 14, fontWeight: FontWeight.w600,
                                  color: theme.fgPrimary, letterSpacing: 0.05,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            _buildXpBadge(theme),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            Text(
                              OtpUtil.formatCode(_code),
                              style: theme.monoFont.copyWith(
                                fontSize: 20, fontWeight: FontWeight.w700,
                                color: codeColor, letterSpacing: 0.1,
                                shadows: [
                                  Shadow(
                                    color: codeColor.withValues(alpha: 0.3),
                                    blurRadius: 12,
                                  ),
                                ],
                              ),
                            ),
                            const Spacer(),
                            _buildCountdown(theme, ringColor, strokeWidth, radius, progress),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildXpBadge(AppThemeData theme) {
    final loc = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: theme.accentBg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        '+${widget.token.xp} ${loc.translate('tokens.xpReward')}',
        style: theme.monoFont.copyWith(
          fontSize: 10, fontWeight: FontWeight.w600,
          color: theme.accent,
        ),
      ),
    );
  }

  Widget _buildCountdown(
      AppThemeData theme, Color ringColor,
      double strokeWidth, double radius, double progress) {
    return SizedBox(
      width: 32, height: 32,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: const Size(32, 32),
            painter: CardRingPainter(
              strokeWidth: strokeWidth, radius: radius,
              progress: progress, ringColor: ringColor,
              bgColor: theme.borderDefault,
            ),
          ),
          Text(
            '$_remaining',
            style: theme.monoFont.copyWith(
              fontSize: 10, fontWeight: FontWeight.w500, color: ringColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCorner(AppThemeData theme, bool isError, String position) {
    final color = isError ? theme.error : theme.primary;
    return SizedBox(
      width: theme.radiusLg, height: theme.radiusLg,
      child: CustomPaint(
        painter: CardCornerPainter(color, position, 1.0),
      ),
    );
  }
}
