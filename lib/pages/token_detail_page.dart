import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../providers/app_state.dart';
import '../utils/otp_util.dart';
import '../models/enums.dart';
import '../l10n/app_localizations.dart';

class TokenDetailPage extends StatefulWidget {
  final String tokenId;

  const TokenDetailPage({super.key, required this.tokenId});

  @override
  State<TokenDetailPage> createState() => _TokenDetailPageState();
}

class _TokenDetailPageState extends State<TokenDetailPage> {
  late String _code;
  late int _remaining;
  late Timer _timer;
  bool _copied = false;

  @override
  void initState() {
    super.initState();
    final appState = Provider.of<AppState>(context, listen: false);
    final token = appState.getTokenById(widget.tokenId);
    _code = token != null ? OtpUtil.generateTOTP(token.secret) : '';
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
        final appState = Provider.of<AppState>(context, listen: false);
        final token = appState.getTokenById(widget.tokenId);
        setState(() {
          _code =
              token != null ? OtpUtil.generateTOTP(token.secret) : '';
          _remaining = newRemaining;
        });
      } else {
        setState(() {
          _remaining = newRemaining;
        });
      }
    });
  }

  Future<void> _copyCode() async {
    final appState = Provider.of<AppState>(context, listen: false);
    if (_code.isEmpty) return;
    await Clipboard.setData(ClipboardData(text: _code));
    setState(() {
      _copied = true;
    });
    appState.logVerification(widget.tokenId, VerificationStatus.success);
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() {
          _copied = false;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);
    final theme = Provider.of<AppThemeProvider>(context).theme;
    final loc = AppLocalizations.of(context);
    final token = appState.getTokenById(widget.tokenId);
    final logs = appState.getLogsByTokenId(widget.tokenId);

    if (token == null) {
      return Scaffold(
        backgroundColor: theme.bgPrimary,
        body: Center(child: Text(loc.translate('detail.notFound'))),
      );
    }

    const double strokeWidth = 3;
    const double radius = 52;
    const double circumference = 2 * 3.141592653589793 * radius;
    final progress = _remaining / 30;

    final codeParts = OtpUtil.formatCode(_code).split(' ');

    return Scaffold(
      backgroundColor: theme.bgPrimary,
      body: Stack(
        children: [
          Positioned.fill(
            child: Consumer<AppState>(
              builder: (context, appState, _) {
                return CustomPaint(
                  painter: _GridPatternPainter(
                    theme.primary,
                    appState.settings.gridSize,
                    appState.settings.gridOpacity,
                  ),
                );
              },
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 12, left: 4),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton.icon(
                      onPressed: () => Navigator.pop(context),
                      icon: Icon(
                        Icons.arrow_back_ios,
                        size: 16,
                        color: theme.primary,
                      ),
                      label: Text(
                        loc.translate('detail.return'),
                        style: theme.monoFont.copyWith(
                          fontSize: 13,
                          color: theme.primary,
                          letterSpacing: 0.12,
                        ),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        token.name,
                        style: theme.monoFont.copyWith(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: theme.fgPrimary,
                          letterSpacing: 0.12,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Transform.rotate(
                        angle: -0.05,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            border: Border.all(color: theme.accent, width: 1.5),
                          ),
                          child: Text(
                            loc.translate('detail.classified'),
                            style: theme.displayFont.copyWith(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: theme.accent,
                              letterSpacing: 0.15,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 40),
                _buildCodeDisplay(theme, codeParts, loc),
                const SizedBox(height: 24),
                _buildCountdown(theme, radius, strokeWidth, circumference, progress, loc),
                const SizedBox(height: 32),
                _buildActionButtons(theme, loc),
                const SizedBox(height: 32),
                _buildMissionLog(theme, logs, appState, loc),
                const SizedBox(height: 24),
                _buildXpBanner(theme, token.xp, loc),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCodeDisplay(AppThemeData theme, List<String> codeParts, AppLocalizations loc) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 32),
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
      child: Stack(
        children: [
          Positioned(
            top: 0,
            left: 0,
            child: _buildCorner(theme.primary, 'tl'),
          ),
          Positioned(
            top: 0,
            right: 0,
            child: _buildCorner(theme.primary, 'tr'),
          ),
          Positioned(
            bottom: 0,
            left: 0,
            child: _buildCorner(theme.primary, 'bl'),
          ),
          Positioned(
            bottom: 0,
            right: 0,
            child: _buildCorner(theme.primary, 'br'),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      codeParts.isNotEmpty ? codeParts[0] : '---',
                      style: theme.monoFont.copyWith(
                        fontSize: 48,
                        fontWeight: FontWeight.w700,
                        color: theme.primary,
                        letterSpacing: 0.18,
                        shadows: [
                          Shadow(
                            color: theme.primary.withValues(alpha: 0.4),
                            blurRadius: 24,
                          ),
                          Shadow(
                            color: theme.primary.withValues(alpha: 0.15),
                            blurRadius: 60,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      codeParts.length > 1 ? codeParts[1] : '---',
                      style: theme.monoFont.copyWith(
                        fontSize: 48,
                        fontWeight: FontWeight.w700,
                        color: theme.primary,
                        letterSpacing: 0.18,
                        shadows: [
                          Shadow(
                            color: theme.primary.withValues(alpha: 0.4),
                            blurRadius: 24,
                          ),
                          Shadow(
                            color: theme.primary.withValues(alpha: 0.15),
                            blurRadius: 60,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  loc.translate('detail.verificationCode'),
                  style: theme.monoFont.copyWith(
                    fontSize: 10,
                    color: theme.fgTertiary,
                    letterSpacing: 0.15,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCorner(Color color, String position) {
    const size = 20.0;
    const lineWidth = 2.0;
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _DetailCornerPainter(color, position, lineWidth),
      ),
    );
  }

  Widget _buildCountdown(AppThemeData theme, double radius,
      double strokeWidth, double circumference, double progress, AppLocalizations loc) {
    return Center(
      child: SizedBox(
        width: 120,
        height: 120,
        child: Stack(
          alignment: Alignment.center,
          children: [
            CustomPaint(
              size: const Size(120, 120),
              painter: _LargeRingPainter(
                strokeWidth: strokeWidth,
                radius: radius,
                progress: progress,
                ringColor: theme.primary,
                bgColor: theme.borderDefault,
              ),
            ),
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  '$_remaining',
                  style: theme.displayFont.copyWith(
                    fontSize: 32,
                    fontWeight: FontWeight.w700,
                    color: theme.primary,
                    height: 1,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  loc.translate('detail.seconds'),
                  style: theme.displayFont.copyWith(
                    fontSize: 10,
                    color: theme.fgTertiary,
                    letterSpacing: 0.2,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtons(AppThemeData theme, AppLocalizations loc) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          SizedBox(
            width: 280,
            height: 48,
            child: ClipPath(
              clipper: _HexButtonClipper(8),
              child: Material(
                color: theme.primary,
                child: InkWell(
                  onTap: _copyCode,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.copy,
                        size: 18,
                        color: theme.primaryForeground,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        _copied ? loc.translate('detail.copied') : loc.translate('detail.copy'),
                        style: theme.displayFont.copyWith(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: theme.primaryForeground,
                          letterSpacing: 0.12,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: 280,
            height: 44,
            child: ClipPath(
              clipper: _HexButtonClipper(6),
              child: OutlinedButton(
                onPressed: () {},
                style: OutlinedButton.styleFrom(
                  side: BorderSide(color: theme.primaryBorder, width: 1),
                  shape: const RoundedRectangleBorder(),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.edit,
                      size: 16,
                      color: theme.primary,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      loc.translate('detail.manualEntry'),
                      style: theme.displayFont.copyWith(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: theme.primary,
                        letterSpacing: 0.12,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMissionLog(
      AppThemeData theme, List logs, AppState appState, AppLocalizations loc) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.bgSecondary,
        border: Border.all(color: theme.borderDefault, width: 1),
      ),
      child: ClipPath(
        clipper: _NotchedClipper(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              loc.translate('detail.missionLog'),
              style: theme.monoFont.copyWith(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: theme.fgSecondary,
                letterSpacing: 0.12,
              ),
            ),
            const SizedBox(height: 12),
            ...List.generate(logs.take(5).length, (index) {
              final log = logs[index];
              final isSuccess = log.status == VerificationStatus.success;
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    Text(
                      isSuccess ? loc.translate('detail.verified') : loc.translate('detail.denied'),
                      style: theme.monoFont.copyWith(
                        fontSize: 11,
                        color: isSuccess ? theme.success : theme.error,
                        letterSpacing: 0.12,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '// ${appState.formatTime(log.timestamp)} //',
                      style: theme.monoFont.copyWith(
                        fontSize: 11,
                        color: theme.fgTertiary,
                        letterSpacing: 0.12,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      isSuccess ? loc.translate('detail.success') : loc.translate('detail.expired'),
                      style: theme.monoFont.copyWith(
                        fontSize: 11,
                        color: isSuccess ? theme.success : theme.error,
                        letterSpacing: 0.12,
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildXpBanner(AppThemeData theme, int xp, AppLocalizations loc) {
    return Center(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        decoration: BoxDecoration(
          color: theme.accentBg,
          border: Border.all(color: theme.accentBorder, width: 1),
          boxShadow: [
            BoxShadow(
              color: theme.accent.withValues(alpha: 0.15),
              blurRadius: 20,
              spreadRadius: 0,
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.star,
              size: 16,
              color: theme.accent,
            ),
            const SizedBox(width: 8),
            Text(
              '+$xp ${loc.translate('detail.xpEarned')}',
              style: theme.displayFont.copyWith(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: theme.accent,
                letterSpacing: 0.12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GridPatternPainter extends CustomPainter {
  final Color lineColor;
  final double gridSize;
  final double opacity;

  _GridPatternPainter(this.lineColor, this.gridSize, this.opacity);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = lineColor.withValues(alpha: opacity)
      ..strokeWidth = 0.5;

    for (double x = 0; x < size.width; x += gridSize) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }

    for (double y = 0; y < size.height; y += gridSize) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _GridPatternPainter oldDelegate) {
    return oldDelegate.gridSize != gridSize || oldDelegate.opacity != opacity;
  }
}

class _DetailCornerPainter extends CustomPainter {
  final Color color;
  final String position;
  final double lineWidth;

  _DetailCornerPainter(this.color, this.position, this.lineWidth);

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
      case 'bl':
        canvas.drawLine(Offset(0, size.height), Offset(size.width, size.height), paint);
        canvas.drawLine(Offset(0, size.height), Offset(0, 0), paint);
        break;
      case 'br':
        canvas.drawLine(Offset(size.width, size.height), Offset(0, size.height), paint);
        canvas.drawLine(
            Offset(size.width, size.height), Offset(size.width, 0), paint);
        break;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _LargeRingPainter extends CustomPainter {
  final double strokeWidth;
  final double radius;
  final double progress;
  final Color ringColor;
  final Color bgColor;

  _LargeRingPainter({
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
  bool shouldRepaint(covariant _LargeRingPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}

class _HexButtonClipper extends CustomClipper<Path> {
  final double cutSize;

  _HexButtonClipper(this.cutSize);

  @override
  Path getClip(Size size) {
    final path = Path()
      ..moveTo(cutSize, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width - cutSize, size.height)
      ..lineTo(0, size.height)
      ..close();
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

class _NotchedClipper extends CustomClipper<Path> {
  final double notchSize;

  _NotchedClipper(this.notchSize);

  @override
  Path getClip(Size size) {
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width, size.height - notchSize)
      ..lineTo(size.width - notchSize, size.height)
      ..lineTo(0, size.height)
      ..close();
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}
