import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/providers.dart';

/// 扫描线动画覆盖层
class ScanlineOverlay extends ConsumerStatefulWidget {
  const ScanlineOverlay({super.key});

  @override
  ConsumerState<ScanlineOverlay> createState() => _ScanlineOverlayState();
}

class _ScanlineOverlayState extends ConsumerState<ScanlineOverlay>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    );
    _syncAnimationState();
  }

  @override
  void didUpdateWidget(covariant ScanlineOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncAnimationState();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _syncAnimationState() {
    final settings = ref.read(appStateProvider).settings;
    if (settings.scanAnimation) {
      _controller.repeat(reverse: false);
    } else {
      _controller.stop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = ref.watch(themeProvider).theme;

    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return CustomPaint(
            size: Size.infinite,
            painter: _ScanlinePainter(theme.primary, _controller.value),
          );
        },
      ),
    );
  }
}

class _ScanlinePainter extends CustomPainter {
  final Color color;
  final double progress;

  _ScanlinePainter(this.color, this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    final y = size.height * progress;
    final paint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Colors.transparent,
          color.withValues(alpha: 0.6),
          color.withValues(alpha: 0.8),
          color.withValues(alpha: 0.6),
          Colors.transparent,
        ],
      ).createShader(Rect.fromLTWH(0, y - 2, size.width, 4));

    canvas.drawRect(Rect.fromLTWH(0, y - 2, size.width, 4), paint);
  }

  @override
  bool shouldRepaint(covariant _ScanlinePainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
