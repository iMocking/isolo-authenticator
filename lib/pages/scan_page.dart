import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../widgets/status_bar.dart';
import '../providers/providers.dart';
import '../models/token.dart';
import '../utils/otp_util.dart';
import '../utils/icon_registry.dart';
import '../l10n/app_localizations.dart';
import '../widgets/scan_viewport.dart';
import '../widgets/blinking_cursor.dart';

/// 扫码页面
///
/// 【技术专家】真机问题修复：
/// 1. 控制器创建后调用 start() 确保相机激活
/// 2. 权限被拒时显示"去设置"引导
/// 3. 最多 3 次自动重试
/// 4. Token ID 使用毫秒+微秒防止碰撞
class ScanPage extends ConsumerStatefulWidget {
  const ScanPage({super.key});

  @override
  ConsumerState<ScanPage> createState() => _ScanPageState();
}

/// 扫码工作阶段
enum _ScanPhase {
  /// 等待扫码
  scanning,

  /// 扫码成功，等待用户确认
  confirm,

  /// 正在添加令牌
  adding,
}

class _ScanPageState extends ConsumerState<ScanPage> {
  MobileScannerController? _scannerController;
  Timer? _scanTimeoutTimer;
  _ScanPhase _phase = _ScanPhase.scanning;
  OtpAuthData? _pendingAuthData;
  bool _cameraAvailable = false;
  bool _cameraAuthDenied = false;
  bool _scanTimedOut = false;
  int _cameraRetryCount = 0;
  int _viewportKey = 0;
  static const int _maxRetries = 3;
  static const int _scanTimeoutSeconds = 15;

  @override
  void initState() {
    super.initState();
    _initController();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _startScanner();
    });
  }

  @override
  void dispose() {
    _scanTimeoutTimer?.cancel();
    _scannerController?.dispose();
    super.dispose();
  }

  /// 创建控制器
  void _initController() {
    _scannerController?.dispose();
    _scannerController = MobileScannerController(
      autoStart: false,
      detectionSpeed: DetectionSpeed.noDuplicates,
    );
  }

  /// 完全重置扫码页面（切回 Tab 时调用，如同首次进入）
  void _resetFull() {
    _scanTimeoutTimer?.cancel();
    _scannerController?.stop();
    _initController();
    _viewportKey++;
    if (mounted) {
      setState(() {
        _phase = _ScanPhase.scanning;
        _pendingAuthData = null;
        _scanTimedOut = false;
        _cameraAvailable = false;
        _cameraAuthDenied = false;
        _cameraRetryCount = 0;
      });
    }
    // 等 widget 树完全重建后再启动相机
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _startScanner();
    });
  }

  /// 启动扫码（在 widget 树就绪后调用，确保权限弹窗上下文正确）
  Future<void> _startScanner() async {
    if (!mounted) return;
    try {
      await _scannerController?.start();
      if (mounted) {
        setState(() { _cameraAvailable = true; _cameraAuthDenied = false; });
        if (_phase == _ScanPhase.scanning) {
          _startScanTimeout();
        }
      }
    } catch (e) {
      debugPrint('扫码启动失败: $e');
      if (mounted) {
        final msg = e.toString().toLowerCase();
        if (msg.contains('permission') || msg.contains('access_denied')) {
          setState(() { _cameraAuthDenied = true; _cameraAvailable = false; });
        } else {
          setState(() { _cameraAvailable = false; });
        }
      }
    }
  }

  /// 启动扫码超时倒计时
  void _startScanTimeout() {
    _scanTimeoutTimer?.cancel();
    if (!mounted) return;
    setState(() => _scanTimedOut = false);
    _scanTimeoutTimer = Timer(const Duration(seconds: _scanTimeoutSeconds), () {
      if (!mounted) return;
      // 超时 → 只切换 UI 状态，不停相机
      setState(() => _scanTimedOut = true);
      _showSnackBar(AppLocalizations.of(context).translate('scan.timeoutSnack'));
    });
  }

  /// 处理扫码组件错误（含权限拒绝）— MobileScanner errorBuilder 触发
  void _onScannerError(Object error, StackTrace stack) {
    debugPrint('扫码组件错误: $error');
    if (!mounted) return;
    // errorBuilder 已显示错误 UI，无需额外 setState
  }

  Future<void> _retryCamera() async {
    if (_cameraRetryCount >= _maxRetries) return;
    setState(() { _cameraAvailable = false; _cameraAuthDenied = false; _scanTimedOut = false; });
    _cameraRetryCount++;
    _scanTimeoutTimer?.cancel();
    await _scannerController?.dispose();
    _initController();
    if (mounted) {
      setState(() {});
      await _startScanner();
    }
  }

  void _showPermissionGuide() {
    _showSnackBar(AppLocalizations.of(context).translate('scan.permissionDenied'));
  }

  void _onDetect(BarcodeCapture capture) {
    if (_phase != _ScanPhase.scanning) return;
    final barcode = capture.barcodes.firstOrNull;
    final rawValue = barcode?.rawValue;
    if (rawValue == null || rawValue.isEmpty) return;

    final authData = OtpUtil.parseOtpAuthUri(rawValue);
    if (authData == null) { _showSnackBar(AppLocalizations.of(context).translate('scan.invalidQr')); return; }

    final data = authData;
    final appState = ref.read(appStateProvider);
    final exists = appState.tokens.any((t) => t.secret == data.secret);
    if (exists) {
      _showSnackBar('${data.issuer} 已存在');
      return;
    }

    // 扫码成功 → 暂停相机，进入确认阶段
    _scanTimeoutTimer?.cancel();
    _scannerController?.stop();
    if (mounted) {
      setState(() {
        _phase = _ScanPhase.confirm;
        _pendingAuthData = data;
      });
    }
  }

  /// 确认添加令牌（由确认按钮触发）
  void _confirmAdd() {
    final data = _pendingAuthData;
    if (data == null || _phase != _ScanPhase.confirm) return;
    setState(() => _phase = _ScanPhase.adding);
    final now = DateTime.now();
    ref.read(appStateProvider).addToken(Token(
      id: '${now.millisecondsSinceEpoch}_${now.microsecondsSinceEpoch}',
      name: data.issuer.toUpperCase().replaceAll(' ', '-'),
      issuer: data.issuer,
      icon: resolveIcon(OtpUtil.iconNameForIssuer(data.issuer)),
      secret: data.secret,
      xp: 10,
      createdAt: now,
    ));
    _showSnackBar('${AppLocalizations.of(context).translate('scan.added')}${data.issuer}');
    // 重置为扫描状态
    Future.delayed(const Duration(milliseconds: 500), () {
      if (!mounted) return;
      setState(() {
        _phase = _ScanPhase.scanning;
        _pendingAuthData = null;
      });
      _startScanner();
    });
  }

  void _showSnackBar(String message) {
    if (!mounted) return;
    final theme = ref.read(themeProvider).theme;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(message, style: theme.monoFont.copyWith(fontSize: 13, color: theme.fgPrimary)),
      backgroundColor: theme.bgElevated,
      duration: const Duration(seconds: 2),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(theme.radiusMd),
        side: BorderSide(color: theme.borderDefault, width: 1),
      ),
    ));
  }

  void _showManualInputDialog() {
    final theme = ref.read(themeProvider).theme;
    final loc = AppLocalizations.of(context);
    final controller = TextEditingController();

    showDialog<void>(
      context: context, builder: (ctx) => AlertDialog(
      backgroundColor: theme.bgSurface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(theme.radiusLg),
        side: BorderSide(color: theme.borderDefault, width: 1),
      ),
      title: Text(loc.translate('scan.manualInput'),
        style: theme.displayFont.copyWith(fontSize: 14, fontWeight: FontWeight.w600, color: theme.primary)),
      content: TextField(
        controller: controller,
        style: theme.monoFont.copyWith(fontSize: 13, color: theme.fgPrimary),
        decoration: InputDecoration(
          hintText: 'otpauth://totp/...',
          hintStyle: theme.monoFont.copyWith(fontSize: 13, color: theme.fgTertiary),
          filled: true, fillColor: theme.bgPrimary,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(theme.radiusSm),
            borderSide: BorderSide(color: theme.borderDefault)),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(ctx).pop(),
          child: Text(loc.translate('detail.return'),
            style: theme.monoFont.copyWith(fontSize: 12, color: theme.fgTertiary))),
        TextButton(onPressed: () {
          Navigator.of(ctx).pop();
          final input = controller.text.trim();
          if (input.isNotEmpty) _processManualInput(input);
        }, child: Text(AppLocalizations.of(context).translate('lock.confirm'))),
      ],
    ));
  }

  void _processManualInput(String input) {
    OtpAuthData? authData = OtpUtil.parseOtpAuthUri(input);
    if (authData == null && input.length >= 16) {
      authData = OtpAuthData(secret: input.toUpperCase(), issuer: 'Manual', account: 'Custom');
    }
    if (authData == null) { _showSnackBar(AppLocalizations.of(context).translate('scan.parseError')); return; }

    final data = authData;
    final appState = ref.read(appStateProvider);
    final exists = appState.tokens.any((t) => t.secret == data.secret);
    if (exists) {
      _showSnackBar('${data.issuer} 已存在');
      return;
    }

    // 手动输入扫码成功 → 进入确认阶段
    _scanTimeoutTimer?.cancel();
    _scannerController?.stop();
    if (mounted) {
      setState(() {
        _phase = _ScanPhase.confirm;
        _pendingAuthData = data;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final appState = ref.watch(appStateProvider);
    final theme = ref.watch(themeProvider).theme;
    final loc = AppLocalizations.of(context);
    final recentScans = appState.tokens.take(3).toList();

    // 监听 Tab 可见性
    ref.listen<bool>(isScanTabActiveProvider, (prev, next) {
      if (prev == next) return;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        if (next) {
          _resetFull();
        } else {
          _scanTimeoutTimer?.cancel();
          _scannerController?.stop();
        }
      });
    });

    final isScanning = _phase == _ScanPhase.scanning && !_scanTimedOut;
    final isConfirm = _phase == _ScanPhase.confirm;

    return Column(children: [
      StatusBar(title: loc.translate('statusBar.scan'),
        status: 'scanning', statusText: loc.translate('statusBar.scanning')),
      Expanded(child: ListView(
        padding: const EdgeInsets.only(top: 24, bottom: 80),
        children: [
          ScanViewport(
            key: ValueKey('scan_viewport_$_viewportKey'),
            controller: _scannerController,
            retryCount: _cameraRetryCount,
            maxRetries: _maxRetries,
            scanLineActive: isScanning,
            onDetect: _onDetect,
            onRetry: _retryCamera,
            onPermissionGuide: _showPermissionGuide,
            onScannerError: _onScannerError,
          ),
          const SizedBox(height: 24),
          if (_scanTimedOut)
            _buildTimeoutState(theme, loc)
          else if (isConfirm)
            _buildSuccessTarget(theme, loc)
          else
            _buildAwaitingTarget(theme, loc),
          const SizedBox(height: 24),
          if (_phase == _ScanPhase.confirm)
            _buildConfirmButton(theme, loc)
          else if (_phase == _ScanPhase.adding)
            _buildAddingIndicator(theme)
          else
            _buildManualInput(theme, loc),
          const SizedBox(height: 32),
          _buildRecentScans(theme, loc, recentScans),
        ],
      )),
    ]);
  }

  Widget _buildAwaitingTarget(AppThemeData theme, AppLocalizations loc) {
    return Center(child: Row(mainAxisSize: MainAxisSize.min, children: [
      Text(loc.translate('scan.awaiting'),
        style: theme.monoFont.copyWith(fontSize: 14, fontWeight: FontWeight.w500,
          color: theme.primary, letterSpacing: 0.15)),
      const SizedBox(width: 6),
      BlinkingCursor(color: theme.primary),
    ]));
  }

  /// 扫码超时状态 — 整个警告框可点击重试
  Widget _buildTimeoutState(AppThemeData theme, AppLocalizations loc) {
    return Center(
      child: GestureDetector(
        onTap: () {
          setState(() { _scanTimedOut = false; _cameraRetryCount = 0; });
          _startScanTimeout();
        },
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: theme.warningBg,
            border: Border.all(color: theme.warning.withValues(alpha: 0.3), width: 1),
            borderRadius: BorderRadius.circular(theme.radiusMd),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.refresh, size: 32, color: theme.warning),
              const SizedBox(height: 8),
              Text('${loc.translate('scan.timeout')}（${_scanTimeoutSeconds}s）',
                style: theme.monoFont.copyWith(
                  fontSize: 13, fontWeight: FontWeight.w600,
                  color: theme.warning, letterSpacing: 0.08)),
              const SizedBox(height: 4),
              Text(loc.translate('scan.timeoutRetry'),
                style: theme.monoFont.copyWith(
                  fontSize: 11, color: theme.fgTertiary)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildManualInput(AppThemeData theme, AppLocalizations loc) {
    return Center(child: OutlinedButton.icon(
      onPressed: _showManualInputDialog,
      icon: Icon(Icons.keyboard, size: 18, color: theme.primary),
      label: Text(loc.translate('scan.manualInput'),
        style: theme.displayFont.copyWith(fontSize: 14, fontWeight: FontWeight.w600, color: theme.primary)),
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
        side: BorderSide(color: theme.borderStrong, width: 1),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(theme.radiusMd)),
      ),
    ));
  }

  /// 扫码成功提示（确认阶段显示）
  Widget _buildSuccessTarget(AppThemeData theme, AppLocalizations loc) {
    final name = _pendingAuthData?.issuer ?? '';
    return Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
      Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(Icons.check_circle, size: 18, color: theme.success),
        const SizedBox(width: 6),
        Text(loc.translate('scan.acquired'),
          style: theme.monoFont.copyWith(fontSize: 14, fontWeight: FontWeight.w500,
            color: theme.success, letterSpacing: 0.15)),
      ]),
      const SizedBox(height: 4),
      Text(name,
        style: theme.displayFont.copyWith(fontSize: 12, fontWeight: FontWeight.w600,
          color: theme.fgSecondary, letterSpacing: 0.08)),
    ]));
  }

  /// 确认添加按钮（确认阶段显示）
  Widget _buildConfirmButton(AppThemeData theme, AppLocalizations loc) {
    return Center(child: OutlinedButton.icon(
      onPressed: _confirmAdd,
      icon: Icon(Icons.add, size: 18, color: theme.success),
      label: Text('确认添加',
        style: theme.displayFont.copyWith(fontSize: 14, fontWeight: FontWeight.w600, color: theme.success)),
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
        side: BorderSide(color: theme.success.withValues(alpha: 0.5), width: 1),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(theme.radiusMd)),
      ),
    ));
  }

  /// 添加中指示（过渡状态）
  Widget _buildAddingIndicator(AppThemeData theme) {
    return Center(child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: SizedBox(width: 20, height: 20,
        child: CircularProgressIndicator(
          strokeWidth: 2,
          valueColor: AlwaysStoppedAnimation(theme.success),
        ),
      ),
    ));
  }

  Widget _buildRecentScans(AppThemeData theme, AppLocalizations loc, List<Token> scans) {
    if (scans.isEmpty) return const SizedBox.shrink();
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Padding(padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text(loc.translate('scan.recent'),
            style: theme.displayFont.copyWith(fontSize: 11, fontWeight: FontWeight.w600,
              color: theme.fgSecondary, letterSpacing: 0.12)),
          Text('${scans.length} ${loc.translate('scan.total')}',
            style: theme.monoFont.copyWith(fontSize: 11, color: theme.fgTertiary)),
        ])),
      const SizedBox(height: 12),
      ...scans.map<Widget>((Token scan) => Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: theme.bgSurface,
          border: Border.all(color: theme.borderDefault, width: 1),
          borderRadius: BorderRadius.circular(theme.radiusMd)),
        child: Row(children: [
          Container(width: 32, height: 32,
            decoration: BoxDecoration(
              color: theme.primaryBg,
              borderRadius: BorderRadius.circular(theme.radiusSm),
              border: Border.all(color: theme.borderDefault, width: 1)),
            child: Icon(scan.icon, size: 16, color: theme.primary)),
          const SizedBox(width: 12),
          Expanded(child: Text(scan.name, overflow: TextOverflow.ellipsis,
            style: theme.displayFont.copyWith(fontSize: 14, fontWeight: FontWeight.w600,
              color: theme.fgPrimary, letterSpacing: 0.05))),
          Text(loc.translate('scan.acquired'),
            style: theme.monoFont.copyWith(fontSize: 11, color: theme.success)),
          const SizedBox(width: 8),
          Container(padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(color: theme.accentBg, borderRadius: BorderRadius.circular(999)),
            child: Text('+${scan.xp} ${loc.translate('tokens.xpReward')}',
              style: theme.monoFont.copyWith(fontSize: 10, fontWeight: FontWeight.w600, color: theme.accent))),
        ]),
      )),
    ]);
  }
}

