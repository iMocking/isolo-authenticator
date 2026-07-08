import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../widgets/status_bar.dart';
import '../theme/app_theme.dart';
import '../providers/app_state.dart';
import '../l10n/app_localizations.dart';

class ScanPage extends StatefulWidget {
  const ScanPage({super.key});

  @override
  State<ScanPage> createState() => _ScanPageState();
}

class _ScanPageState extends State<ScanPage> with SingleTickerProviderStateMixin {
  late AnimationController _scanController;

  @override
  void initState() {
    super.initState();
    _scanController = AnimationController(
      duration: const Duration(milliseconds: 2500),
      vsync: this,
    )..repeat(reverse: false);
  }

  @override
  void dispose() {
    _scanController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);
    final theme = Provider.of<AppThemeProvider>(context).theme;
    final loc = AppLocalizations.of(context);
    final recentScans = appState.tokens.take(3).toList();

    return Column(
      children: [
        StatusBar(
          title: loc.translate('statusBar.scan'),
          status: 'scanning',
          statusText: loc.translate('statusBar.scanning'),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.only(top: 24, bottom: 80),
            children: [
              _buildScanViewport(theme),
              const SizedBox(height: 24),
              _buildAwaitingTarget(theme, loc),
              const SizedBox(height: 24),
              _buildManualInput(theme, loc),
              const SizedBox(height: 32),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      loc.translate('scan.recent'),
                      style: theme.displayFont.copyWith(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: theme.fgSecondary,
                        letterSpacing: 0.12,
                      ),
                    ),
                    Text(
                      '${recentScans.length} ${loc.translate('scan.total')}',
                      style: theme.monoFont.copyWith(
                        fontSize: 11,
                        color: theme.fgTertiary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  children: List.generate(recentScans.length, (index) {
                    final scan = recentScans[index];
                    return Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: theme.bgSurface,
                        border:
                            Border.all(color: theme.borderDefault, width: 1),
                        borderRadius: BorderRadius.circular(theme.radiusMd),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              color: theme.primaryBg,
                              borderRadius:
                                  BorderRadius.circular(theme.radiusSm),
                              border: Border.all(
                                  color: theme.borderDefault, width: 1),
                            ),
                            child: Icon(
                              scan.icon,
                              size: 16,
                              color: theme.primary,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              scan.name,
                              overflow: TextOverflow.ellipsis,
                              style: theme.displayFont.copyWith(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: theme.fgPrimary,
                                letterSpacing: 0.05,
                              ),
                            ),
                          ),
                          Text(
                            loc.translate('scan.acquired'),
                            style: theme.monoFont.copyWith(
                              fontSize: 11,
                              color: theme.success,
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
                              '+${scan.xp} ${loc.translate('tokens.xpReward')}',
                              style: theme.monoFont.copyWith(
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                color: theme.accent,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildScanViewport(AppThemeData theme) {
    return Center(
      child: SizedBox(
        width: 280,
        height: 280,
        child: Stack(
          children: [
            Positioned.fill(
              child: Container(
                color: theme.bgSurface.withValues(alpha: 0.5),
              ),
            ),
            Positioned.fill(
              child: CustomPaint(
                painter: _ScanGridPainter(
                  theme.primary.withValues(alpha: 0.06),
                ),
              ),
            ),
            Positioned(
              top: 32,
              left: 0,
              right: 0,
              bottom: 32,
              child: ClipRect(
                child: AnimatedBuilder(
                  animation: _scanController,
                  builder: (context, child) {
                    return Stack(
                      children: [
                        Positioned(
                          top: _scanController.value * 216,
                          left: 32,
                          right: 32,
                          height: 2,
                          child: Container(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  Colors.transparent,
                                  theme.primary,
                                  Colors.transparent,
                                ],
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: theme.primary,
                                  blurRadius: 12,
                                  spreadRadius: 0,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
            Positioned(
              top: 0,
              left: 0,
              child: _buildViewportCorner(theme, 'tl'),
            ),
            Positioned(
              top: 0,
              right: 0,
              child: _buildViewportCorner(theme, 'tr'),
            ),
            Positioned(
              bottom: 0,
              left: 0,
              child: _buildViewportCorner(theme, 'bl'),
            ),
            Positioned(
              bottom: 0,
              right: 0,
              child: _buildViewportCorner(theme, 'br'),
            ),
            Positioned.fill(
              top: 32,
              left: 32,
              right: 32,
              bottom: 32,
              child: Center(
                child: Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: theme.primary.withValues(alpha: 0.6),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildViewportCorner(AppThemeData theme, String position) {
    const size = 32.0;
    const lineWidth = 2.0;
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _CornerPainter(theme.primary, position, lineWidth),
      ),
    );
  }

  Widget _buildAwaitingTarget(AppThemeData theme, AppLocalizations loc) {
    return Center(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            loc.translate('scan.awaiting'),
            style: theme.monoFont.copyWith(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: theme.primary,
              letterSpacing: 0.15,
            ),
          ),
          const SizedBox(width: 6),
          _BlinkingCursor(color: theme.primary),
        ],
      ),
    );
  }

  Widget _buildManualInput(AppThemeData theme, AppLocalizations loc) {
    return Center(
      child: OutlinedButton.icon(
        onPressed: () {},
        icon: Icon(Icons.keyboard, size: 18, color: theme.primary),
        label: Text(
          loc.translate('scan.manualInput'),
          style: theme.displayFont.copyWith(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: theme.primary,
            letterSpacing: 0.12,
          ),
        ),
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
          side: BorderSide(color: theme.borderStrong, width: 1),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(theme.radiusMd),
          ),
        ),
      ),
    );
  }
}

class _ScanGridPainter extends CustomPainter {
  final Color lineColor;

  _ScanGridPainter(this.lineColor);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = lineColor
      ..strokeWidth = 0.5;

    const double gridSize = 28;

    for (double x = 0; x < size.width; x += gridSize) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }

    for (double y = 0; y < size.height; y += gridSize) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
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

    final blurPaint = Paint()
      ..color = color
      ..strokeWidth = lineWidth
      ..style = PaintingStyle.stroke
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2);

    switch (position) {
      case 'tl':
        canvas.drawLine(Offset.zero, Offset(size.width, 0), blurPaint);
        canvas.drawLine(Offset.zero, Offset(size.width, 0), paint);
        canvas.drawLine(Offset.zero, Offset(0, size.height), blurPaint);
        canvas.drawLine(Offset.zero, Offset(0, size.height), paint);
        break;
      case 'tr':
        canvas.drawLine(
            Offset(size.width, 0), Offset(0, 0), blurPaint);
        canvas.drawLine(Offset(size.width, 0), Offset(0, 0), paint);
        canvas.drawLine(
            Offset(size.width, 0), Offset(size.width, size.height), blurPaint);
        canvas.drawLine(
            Offset(size.width, 0), Offset(size.width, size.height), paint);
        break;
      case 'bl':
        canvas.drawLine(
            Offset(0, size.height), Offset(size.width, size.height), blurPaint);
        canvas.drawLine(
            Offset(0, size.height), Offset(size.width, size.height), paint);
        canvas.drawLine(Offset(0, size.height), Offset(0, 0), blurPaint);
        canvas.drawLine(Offset(0, size.height), Offset(0, 0), paint);
        break;
      case 'br':
        canvas.drawLine(
            Offset(size.width, size.height), Offset(0, size.height), blurPaint);
        canvas.drawLine(
            Offset(size.width, size.height), Offset(0, size.height), paint);
        canvas.drawLine(
            Offset(size.width, size.height), Offset(size.width, 0), blurPaint);
        canvas.drawLine(
            Offset(size.width, size.height), Offset(size.width, 0), paint);
        break;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _BlinkingCursor extends StatefulWidget {
  final Color color;

  const _BlinkingCursor({required this.color});

  @override
  State<_BlinkingCursor> createState() => _BlinkingCursorState();
}

class _BlinkingCursorState extends State<_BlinkingCursor> {
  bool _visible = true;
  late Timer _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(milliseconds: 500), (_) {
      if (mounted) {
        setState(() {
          _visible = !_visible;
        });
      }
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: _visible ? 1 : 0,
      child: Container(
        width: 2,
        height: 14,
        color: widget.color,
      ),
    );
  }
}
