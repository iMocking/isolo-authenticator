import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/token.dart';
import '../theme/app_theme.dart';
import '../utils/otp_util.dart';
import '../l10n/app_localizations.dart';

class TokenCard extends StatefulWidget {
  final Token token;
  final VoidCallback? onTap;

  const TokenCard({
    super.key,
    required this.token,
    this.onTap,
  });

  @override
  State<TokenCard> createState() => _TokenCardState();
}

class _TokenCardState extends State<TokenCard> {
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
        setState(() {
          _remaining = newRemaining;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Provider.of<AppThemeProvider>(context).theme;
    final loc = AppLocalizations.of(context);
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
        ? theme.error.withValues(alpha: theme.borderDefault.opacity)
        : theme.borderDefault;

    const double strokeWidth = 2;
    const double radius = 15;
    const double circumference = 2 * 3.141592653589793 * radius;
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
                spreadRadius: 0,
              )
            else
              BoxShadow(
                color: theme.primary.withValues(alpha: 0.08),
                blurRadius: 20,
                spreadRadius: 0,
              ),
          ],
        ),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              top: -1,
              left: -1,
              child: _buildCorner(theme, isError, 'tl'),
            ),
            Positioned(
              top: -1,
              right: -1,
              child: _buildCorner(theme, isError, 'tr'),
            ),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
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
                      widget.token.icon,
                      size: 18,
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
                                color: theme.accentBg,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                '+${widget.token.xp} ${loc.translate('tokens.xpReward')}',
                                style: theme.monoFont.copyWith(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                  color: theme.accent,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            Text(
                              OtpUtil.formatCode(_code),
                              style: theme.monoFont.copyWith(
                                fontSize: 20,
                                fontWeight: FontWeight.w700,
                                color: codeColor,
                                letterSpacing: 0.1,
                                shadows: [
                                  Shadow(
                                    color: codeColor.withValues(alpha: 0.3),
                                    blurRadius: 12,
                                  ),
                                ],
                              ),
                            ),
                            const Spacer(),
                            SizedBox(
                              width: 32,
                              height: 32,
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  CustomPaint(
                                    size: const Size(32, 32),
                                    painter: _RingPainter(
                                      strokeWidth: strokeWidth,
                                      radius: radius,
                                      progress: progress,
                                      ringColor: ringColor,
                                      bgColor: theme.borderDefault,
                                    ),
                                  ),
                                  Text(
                                    '$_remaining',
                                    style: theme.monoFont.copyWith(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w500,
                                      color: ringColor,
                                    ),
                                  ),
                                ],
                              ),
                            ),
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

  Widget _buildCorner(AppThemeData theme, bool isError, String position) {
    final color = isError ? theme.error : theme.primary;
    final size = theme.radiusLg;
    const lineWidth = 1.0;

    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _CornerPainter(color, position, lineWidth),
      ),
    );
  }
}

class _CornerPainter extends CustomPainter {
  final Color color;
  final String position;
  final double lineWidth;

  _CornerPainter(this.color, this.position, this.lineWidth);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = lineWidth
      ..style = PaintingStyle.stroke;

    switch (position) {
      case 'tl':
        canvas.drawLine(Offset.zero, Offset(size.width, 0), paint);
        canvas.drawLine(Offset.zero, Offset(0, size.height), paint);
        break;
      case 'tr':
        canvas.drawLine(Offset(size.width, 0), Offset(0, 0), paint);
        canvas.drawLine(
            Offset(size.width, 0), Offset(size.width, size.height), paint);
        break;
      default:
        break;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _RingPainter extends CustomPainter {
  final double strokeWidth;
  final double radius;
  final double progress;
  final Color ringColor;
  final Color bgColor;

  _RingPainter({
    required this.strokeWidth,
    required this.radius,
    required this.progress,
    required this.ringColor,
    required this.bgColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);

    final bgPaint = Paint()
      ..color = bgColor
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;
    canvas.drawCircle(center, radius, bgPaint);

    final ringPaint = Paint()
      ..color = ringColor
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final sweepAngle = 2 * 3.141592653589793 * progress;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -3.141592653589793 / 2,
      sweepAngle,
      false,
      ringPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _RingPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.ringColor != ringColor;
  }
}
