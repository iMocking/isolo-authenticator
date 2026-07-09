import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/providers.dart';

/// 网格背景装饰
class GridPattern extends ConsumerWidget {
  const GridPattern({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appState = ref.watch(appStateProvider);
    final theme = ref.watch(themeProvider).theme;
    final gridSize = appState.settings.gridSize;
    final gridOpacity = appState.settings.gridOpacity;

    return IgnorePointer(
      child: CustomPaint(
        size: Size.infinite,
        painter: _GridPainter(theme.primary, gridSize, gridOpacity),
      ),
    );
  }
}

class _GridPainter extends CustomPainter {
  final Color lineColor;
  final double gridSize;
  final double opacity;

  _GridPainter(this.lineColor, this.gridSize, this.opacity);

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
  bool shouldRepaint(covariant _GridPainter oldDelegate) {
    return oldDelegate.gridSize != gridSize || oldDelegate.opacity != opacity;
  }
}
