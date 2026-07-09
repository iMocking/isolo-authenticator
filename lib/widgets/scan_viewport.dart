import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../providers/providers.dart';
import '../theme/app_theme.dart';
import '../l10n/app_localizations.dart';
import 'painters/scan_corner_painter.dart';

/// 扫描取景器组件（相机预览 + 网格 + 四角装饰 + 扫描线动画）
class ScanViewport extends ConsumerStatefulWidget {
  final MobileScannerController? controller;
  final int retryCount;
  final int maxRetries;
  final bool scanLineActive;
  final ValueChanged<BarcodeCapture> onDetect;
  final VoidCallback onRetry;
  final VoidCallback onPermissionGuide;
  final void Function(Object error, StackTrace stack)? onScannerError;

  const ScanViewport({
    super.key,
    required this.controller,
    required this.retryCount,
    required this.maxRetries,
    this.scanLineActive = true,
    required this.onDetect,
    required this.onRetry,
    required this.onPermissionGuide,
    this.onScannerError,
  });

  @override
  ConsumerState<ScanViewport> createState() => _ScanViewportState();
}

class _ScanViewportState extends ConsumerState<ScanViewport>
    with SingleTickerProviderStateMixin {
  late AnimationController _scanController;

  @override
  void initState() {
    super.initState();
    _scanController = AnimationController(
      duration: const Duration(milliseconds: 2500),
      vsync: this,
    );
    if (widget.scanLineActive) {
      _scanController.repeat(reverse: false);
    }
  }

  @override
  void dispose() {
    _scanController.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant ScanViewport oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.scanLineActive != widget.scanLineActive) {
      if (widget.scanLineActive) {
        _scanController.repeat(reverse: false);
      } else {
        _scanController.stop();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = ref.watch(themeProvider).theme;

    return Center(
      child: SizedBox(
        width: 280, height: 280,
        child: Stack(
          children: [
            // 相机预览（MobileScanner 内部处理加载/错误/就绪）
            Positioned.fill(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(theme.radiusLg),
                child: _buildCameraPreview(theme),
              ),
            ),
            // 网格装饰
            Positioned.fill(
              child: CustomPaint(
                painter: _ScanGridPainter(theme.primary),
              ),
            ),
            // 扫描线动画（固定在 280x280 的 Stack 内，ClipRect 裁剪超出部分）
            Positioned(
              top: 32, left: 0, right: 0, bottom: 32,
              child: ClipRect(
                child: AnimatedBuilder(
                  animation: _scanController,
                  builder: (context, child) {
                    final lineTop = _scanController.value * 216;
                    return Stack(
                      children: [
                        Positioned(
                          top: lineTop, left: 32, right: 32,
                          child: Container(
                            height: 2,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [Colors.transparent, theme.primary, Colors.transparent],
                              ),
                              boxShadow: [
                                BoxShadow(color: theme.primary, blurRadius: 12),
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
            // 四角装饰
            for (final pos in ['tl', 'tr', 'bl', 'br'])
              Positioned(
                top: pos.startsWith('t') ? 0 : null,
                bottom: pos.startsWith('b') ? 0 : null,
                left: pos.endsWith('l') ? 0 : null,
                right: pos.endsWith('r') ? 0 : null,
                child: SizedBox(
                  width: 32, height: 32,
                  child: CustomPaint(
                    painter: ScanCornerPainter(theme.primary, pos, 2.0),
                  ),
                ),
              ),
            // 中心瞄准点
            Positioned.fill(
              top: 32, left: 32, right: 32, bottom: 32,
              child: Center(
                child: Container(
                  width: 6, height: 6,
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

  Widget _buildCameraPreview(AppThemeData theme) {
    if (widget.controller == null) {
      return Container(
        color: theme.bgSurface,
        child: Center(
          child: Icon(Icons.camera_alt_outlined, size: 48, color: theme.fgTertiary),
        ),
      );
    }

    return MobileScanner(
      controller: widget.controller,
      onDetect: widget.onDetect,
      fit: BoxFit.cover,
      placeholderBuilder: (context) => Container(
        color: theme.bgSurface,
        child: Center(
          child: CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation(theme.primary),
          ),
        ),
      ),
      errorBuilder: (context, error) {
        // 通知父组件错误发生（权限拒绝 / 通用错误）
        WidgetsBinding.instance.addPostFrameCallback((_) {
          widget.onScannerError?.call(error, StackTrace.current);
        });
        // 返回错误提示 UI，保持布局不坍塌
        return Container(
          color: theme.bgSurface,
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.camera_alt_outlined, size: 48, color: theme.fgTertiary),
                const SizedBox(height: 8),
                Text(
                  error.errorCode == MobileScannerErrorCode.permissionDenied
                      ? '摄像头权限被拒绝'
                      : '摄像头不可用',
                  style: theme.monoFont.copyWith(fontSize: 12, color: theme.error)),
                const SizedBox(height: 4),
                Text(
                  AppLocalizations.of(context).translate('scanViewport.permissionText'),
                  style: theme.monoFont.copyWith(fontSize: 10, color: theme.fgTertiary),
                  textAlign: TextAlign.center),
                const SizedBox(height: 12),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (widget.retryCount < widget.maxRetries)
                      TextButton.icon(
                        onPressed: widget.onRetry,
                        icon: Icon(Icons.refresh, size: 14, color: theme.primary),
                        label: Text('${AppLocalizations.of(context).translate('scanViewport.retry')} (${widget.retryCount + 1}/${widget.maxRetries})',
                          style: theme.monoFont.copyWith(fontSize: 11, color: theme.primary)),
                      ),
                    const SizedBox(width: 8),
                    TextButton.icon(
                      onPressed: widget.onPermissionGuide,
                      icon: Icon(Icons.settings, size: 14, color: theme.accent),
                      label: Text(AppLocalizations.of(context).translate('scanViewport.goSettings'),
                        style: theme.monoFont.copyWith(fontSize: 11, color: theme.accent)),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// 扫描取景器网格
class _ScanGridPainter extends CustomPainter {
  final Color lineColor;
  _ScanGridPainter(this.lineColor);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = lineColor.withValues(alpha: 0.12)
      ..strokeWidth = 0.5;
    const gridSize = 28.0;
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
