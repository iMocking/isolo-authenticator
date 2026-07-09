import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/providers.dart';
import '../l10n/app_localizations.dart';

/// 生物特征锁屏页面
///
/// 【CTO】架构决策：
/// 这是应用的安全入口。用户需通过生物特征验证才能进入主界面。
/// 设计对齐 Microsoft Authenticator — 每次启动 / 从后台恢复时验证身份。
///
/// 【技术专家】错误处理：
/// - 设备不支持生物识别 → 显示 PIN 码设置/输入界面
/// - 验证失败 → 显示重试按钮 + 冷却机制 + PIN 回落入口
/// - 多次失败 → 显示冷却倒计时 + PIN 回落入口
class LockScreenPage extends ConsumerStatefulWidget {
  const LockScreenPage({super.key});

  @override
  ConsumerState<LockScreenPage> createState() => _LockScreenPageState();
}

class _LockScreenPageState extends ConsumerState<LockScreenPage>
    with WidgetsBindingObserver {
  bool _initialized = false;
  bool _showPinEntry = false;
  final _pinController = TextEditingController();
  final _pinFocusNode = FocusNode();
  String? _pinError;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // 延迟一帧以确保路由已完全准备好
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _tryAuthenticate();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _pinController.dispose();
    _pinFocusNode.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState lifeState) {
    if (lifeState == AppLifecycleState.resumed && _initialized) {
      _tryAuthenticate();
    }
  }

  /// 发起生物特征认证
  Future<void> _tryAuthenticate() async {
    final authService = ref.read(authServiceProvider);
    final authNotifier = ref.read(authStateProvider);

    // 重置 PIN 界面状态
    if (mounted) {
      setState(() {
        _showPinEntry = false;
        _pinError = null;
      });
    }

    authNotifier.startAuthenticating();

    // 检查设备是否支持生物识别
    final canAuth = await authService.canCheckBiometrics();
    if (!canAuth) {
      authNotifier.stopAuthenticating();
      if (mounted) {
        setState(() {
          _initialized = true;
          _showPinEntry = true; // 无生物识别 → 显示 PIN 输入
        });
      }
      return;
    }

    final success = await authService.authenticate(
      reason: AppLocalizations.of(context).translate('lock.authReason'),
    );

    if (success) {
      authNotifier.unlock();
    } else {
      authNotifier.recordFailure();
    }

    if (mounted) {
      setState(() => _initialized = true);
    }
  }

  /// PIN 码验证
  void _submitPin() {
    final pin = _pinController.text.trim();
    final loc = AppLocalizations.of(context);
    if (pin.isEmpty) {
      setState(() => _pinError = loc.translate('lock.enterPinPrompt'));
      return;
    }

    final authNotifier = ref.read(authStateProvider);
    final valid = authNotifier.verifyPin(pin);

    if (valid) {
      // 验证成功，unlock() 已在 verifyPin 内部调用
      _pinController.clear();
    } else {
      setState(() => _pinError = loc.translate('lock.pinError'));
      _pinController.clear();
    }
  }

  /// 切换到 PIN 输入模式
  void _switchToPinEntry() {
    setState(() {
      _showPinEntry = true;
      _pinError = null;
      _pinController.clear();
    });
    // 自动弹出键盘
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _pinFocusNode.requestFocus();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = ref.watch(themeProvider).theme;
    final authState = ref.watch(authStateSnapshotProvider);
    final loc = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: theme.bgPrimary,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // 应用图标
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: theme.primary, width: 2),
                    boxShadow: [
                      BoxShadow(
                        color: theme.primary.withValues(alpha: 0.3),
                        blurRadius: 24,
                      ),
                    ],
                  ),
                  child: Icon(
                    _showPinEntry ? Icons.lock_outline : Icons.lock_outline,
                    size: 40,
                    color: theme.primary,
                  ),
                ),
                const SizedBox(height: 32),

                // 标题
                Text(
                  'iSOLO AUTHENTICATOR',
                  style: theme.displayFont.copyWith(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: theme.fgPrimary,
                    letterSpacing: 0.12,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  _showPinEntry
                      ? loc.translate('lock.pinVerification')
                      : loc.translate('lock.authRequired'),
                  style: theme.monoFont.copyWith(
                    fontSize: 13,
                    color: theme.fgTertiary,
                    letterSpacing: 0.1,
                  ),
                ),
                const SizedBox(height: 48),

                // PIN 输入模式
                if (_showPinEntry)
                  _buildPinEntry(theme, authState)
                // 生物识别正在验证
                else if (authState.isAuthenticating)
                  _buildAuthenticating(theme)
                // 未初始化
                else if (!_initialized)
                  _buildPreparing(theme)
                // 失败状态（含冷却）
                else if (authState.failCount > 0)
                  _buildErrorState(theme, authState)
                // 默认等待状态
                else
                  _buildWaitingState(theme, authState),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPinEntry(AppThemeData theme, AuthState authState) {
    final authNotifier = ref.read(authStateProvider);
    final hasPin = authState.hasPin;
    final loc = AppLocalizations.of(context);

    if (!hasPin) {
      // 设备不支持生物识别且未设置 PIN → 引导设置
      return Column(
        children: [
          Icon(Icons.pin, size: 64, color: theme.warning),
          const SizedBox(height: 16),
          Text(
            loc.translate('lock.noBiometrics'),
            style: theme.monoFont.copyWith(
              fontSize: 14, fontWeight: FontWeight.w600,
              color: theme.fgPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            loc.translate('lock.setPinPrompt'),
            style: theme.monoFont.copyWith(
              fontSize: 12, color: theme.fgTertiary,
            ),
          ),
          const SizedBox(height: 24),
          _buildPinSetupForm(theme, authNotifier),
        ],
      );
    }

    // 已有 PIN → 输入验证
    return Column(
      children: [
        Icon(Icons.pin, size: 64,
          color: theme.primary.withValues(alpha: 0.6)),
        const SizedBox(height: 16),
        Text(
          loc.translate('lock.enterPin'),
          style: theme.monoFont.copyWith(
            fontSize: 14, fontWeight: FontWeight.w600,
            color: theme.fgPrimary,
          ),
        ),
        const SizedBox(height: 24),
        _buildPinInput(theme),
        if (_pinError != null) ...[
          const SizedBox(height: 8),
          Text(_pinError!,
            style: theme.monoFont.copyWith(
              fontSize: 12, color: theme.error)),
        ],
        const SizedBox(height: 24),
        _buildPinSubmitButton(theme),
        const SizedBox(height: 12),
        TextButton(
          onPressed: _tryAuthenticate,
          child: Text('使用生物识别',
            style: theme.monoFont.copyWith(
              fontSize: 12, color: theme.primary)),
        ),
      ],
    );
  }

  Widget _buildPinSetupForm(AppThemeData theme, AuthStateNotifier authNotifier) {
    final setupController = TextEditingController();
    String? setupError;

    return StatefulBuilder(
      builder: (context, setLocalState) {
        return Column(
          children: [
            Container(
              decoration: BoxDecoration(
                color: theme.bgSurface,
                border: Border.all(color: theme.borderDefault),
                borderRadius: BorderRadius.circular(theme.radiusMd),
              ),
              child: TextField(
                controller: setupController,
                obscureText: true,
                keyboardType: TextInputType.number,
                maxLength: 8,
                textAlign: TextAlign.center,
                style: theme.monoFont.copyWith(
                  fontSize: 24, fontWeight: FontWeight.w700,
                  color: theme.fgPrimary, letterSpacing: 0.2,
                ),
                decoration: InputDecoration(
                  hintText: AppLocalizations.of(context).translate('lock.pinHint'),
                  hintStyle: theme.monoFont.copyWith(
                    fontSize: 16, color: theme.fgTertiary),
                  border: InputBorder.none,
                  counterText: '',
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 16),
                ),
              ),
            ),
            if (setupError != null) ...[
              const SizedBox(height: 8),
              Text(setupError!,
                style: theme.monoFont.copyWith(
                  fontSize: 12, color: theme.error)),
            ],
            const SizedBox(height: 20),
            OutlinedButton.icon(
              onPressed: () {
                final pin = setupController.text.trim();
                if (!PinManager.isValidPin(pin)) {
                  setLocalState(() =>
                    setupError = AppLocalizations.of(context).translate('lock.pinInvalid'));
                  return;
                }
                // 确认 PIN
                _showConfirmPinDialog(theme, pin);
              },
              icon: Icon(Icons.check, size: 18, color: theme.primary),
              label: Text(AppLocalizations.of(context).translate('lock.setPin'),
                style: theme.displayFont.copyWith(
                  fontSize: 14, fontWeight: FontWeight.w600,
                  color: theme.primary)),
              style: OutlinedButton.styleFrom(
                side: BorderSide(color: theme.primaryBorder, width: 1),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(theme.radiusMd)),
                padding: const EdgeInsets.symmetric(
                  horizontal: 32, vertical: 12),
              ),
            ),
          ],
        );
      },
    );
  }

  void _showConfirmPinDialog(AppThemeData theme, String pin) {
    final confirmController = TextEditingController();

    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        backgroundColor: theme.bgSurface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(theme.radiusLg),
          side: BorderSide(color: theme.borderDefault, width: 1),
        ),
        title: Text(AppLocalizations.of(context).translate('lock.confirmPin'),
          style: theme.displayFont.copyWith(
            fontSize: 14, fontWeight: FontWeight.w600,
            color: theme.primary)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(AppLocalizations.of(context).translate('lock.reEnterPin'),
              style: theme.monoFont.copyWith(
                fontSize: 12, color: theme.fgSecondary)),
            const SizedBox(height: 16),
            TextField(
              controller: confirmController,
              obscureText: true,
              keyboardType: TextInputType.number,
              maxLength: 8,
              textAlign: TextAlign.center,
              style: theme.monoFont.copyWith(
                fontSize: 20, fontWeight: FontWeight.w700,
                color: theme.fgPrimary, letterSpacing: 0.2),
              decoration: InputDecoration(
                hintText: '',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(theme.radiusSm),
                  borderSide: BorderSide(color: theme.borderDefault)),
                counterText: '',
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16, vertical: 12),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(AppLocalizations.of(context).translate('lock.cancel'),
              style: theme.monoFont.copyWith(
                fontSize: 12, color: theme.fgTertiary)),
          ),
          TextButton(
            onPressed: () {
              if (confirmController.text.trim() == pin) {
                ref.read(authStateProvider).setPin(pin);
                ref.read(authStateProvider).unlock();
                Navigator.of(ctx).pop();
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(AppLocalizations.of(context).translate('lock.pinMismatch'),
                    style: theme.monoFont.copyWith(
                      fontSize: 12, color: theme.error)),
                    backgroundColor: theme.bgElevated,
                    duration: const Duration(seconds: 2)));
              }
            },
            child: Text(AppLocalizations.of(context).translate('lock.confirm'),
              style: theme.monoFont.copyWith(
                fontSize: 12, color: theme.primary)),
          ),
        ],
      ),
    );
  }

  Widget _buildPinInput(AppThemeData theme) {
    final loc = AppLocalizations.of(context);
    return Container(
      width: 220,
      decoration: BoxDecoration(
        color: theme.bgSurface,
        border: Border.all(
          color: _pinError != null ? theme.error : theme.borderDefault),
        borderRadius: BorderRadius.circular(theme.radiusMd),
      ),
      child: TextField(
        controller: _pinController,
        focusNode: _pinFocusNode,
        obscureText: true,
        keyboardType: TextInputType.number,
        maxLength: 8,
        textAlign: TextAlign.center,
        style: theme.monoFont.copyWith(
          fontSize: 24, fontWeight: FontWeight.w700,
          color: theme.fgPrimary, letterSpacing: 0.2,
        ),
        decoration: InputDecoration(
          hintText: '******',
          hintStyle: theme.monoFont.copyWith(
            fontSize: 20, color: theme.fgTertiary),
          border: InputBorder.none,
          counterText: '',
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16, vertical: 16),
        ),
        onSubmitted: (_) => _submitPin(),
      ),
    );
  }

  Widget _buildPinSubmitButton(AppThemeData theme) {
    final loc = AppLocalizations.of(context);
    return OutlinedButton.icon(
      onPressed: _submitPin,
      icon: Icon(Icons.lock_open, size: 18, color: theme.primary),
      label: Text(loc.translate('lock.unlock'),
        style: theme.displayFont.copyWith(
          fontSize: 14, fontWeight: FontWeight.w600,
          color: theme.primary)),
      style: OutlinedButton.styleFrom(
        side: BorderSide(color: theme.primaryBorder, width: 1),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(theme.radiusMd)),
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
      ),
    );
  }

  Widget _buildAuthenticating(AppThemeData theme) {
    final loc = AppLocalizations.of(context);
    return Column(
      children: [
        SizedBox(
          width: 40, height: 40,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            valueColor: AlwaysStoppedAnimation(theme.primary),
          ),
        ),
        const SizedBox(height: 16),
        Text(loc.translate('lock.authenticating'),
          style: theme.monoFont.copyWith(
            fontSize: 12, color: theme.fgSecondary)),
      ],
    );
  }

  Widget _buildPreparing(AppThemeData theme) {
    return Text(AppLocalizations.of(context).translate('lock.preparing'),
      style: theme.monoFont.copyWith(
        fontSize: 12, color: theme.fgTertiary));
  }

  Widget _buildErrorState(AppThemeData theme, AuthState authState) {
    final loc = AppLocalizations.of(context);
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            border: Border.all(
              color: theme.error.withValues(alpha: 0.3), width: 1),
            borderRadius: BorderRadius.circular(theme.radiusMd),
          ),
          child: Column(
            children: [
              Icon(Icons.fingerprint, size: 48, color: theme.error),
              const SizedBox(height: 12),
              Text(
                authState.shouldCoolDown
                    ? loc.translate('lock.cooldown')
                    : loc.translate('lock.failed'),
                style: theme.monoFont.copyWith(
                  fontSize: 13, color: theme.error),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        if (!authState.shouldCoolDown)
          _buildRetryButton(theme),
        // 如果已设置 PIN → 提供 PIN 回落入口
        if ((authState.shouldCoolDown || authState.failCount > 0) &&
            authState.hasPin) ...[
          const SizedBox(height: 12),
          TextButton.icon(
            onPressed: _switchToPinEntry,
            icon: Icon(Icons.pin, size: 16, color: theme.primary),
            label: Text(loc.translate('lock.usePinUnlock'),
              style: theme.monoFont.copyWith(
                fontSize: 12, color: theme.primary)),
          ),
        ],
      ],
    );
  }

  Widget _buildWaitingState(AppThemeData theme, AuthState authState) {
    final loc = AppLocalizations.of(context);
    return Column(
      children: [
        Icon(Icons.fingerprint, size: 64,
          color: theme.primary.withValues(alpha: 0.6)),
        const SizedBox(height: 16),
        Text(loc.translate('lock.fingerprintPrompt'),
          style: theme.monoFont.copyWith(
            fontSize: 13, color: theme.fgSecondary)),
        const SizedBox(height: 24),
        _buildRetryButton(theme),
        // 有 PIN 时显示 PIN 入口
        if (authState.hasPin) ...[
          const SizedBox(height: 12),
          TextButton.icon(
            onPressed: _switchToPinEntry,
            icon: Icon(Icons.pin, size: 16, color: theme.fgTertiary),
            label: Text(loc.translate('lock.usePin'),
              style: theme.monoFont.copyWith(
                fontSize: 12, color: theme.fgTertiary)),
          ),
        ],
      ],
    );
  }

  Widget _buildRetryButton(AppThemeData theme) {
    final loc = AppLocalizations.of(context);
    return OutlinedButton.icon(
      onPressed: _tryAuthenticate,
      icon: Icon(Icons.refresh, size: 18, color: theme.primary),
      label: Text(loc.translate('lock.retry'),
        style: theme.displayFont.copyWith(
          fontSize: 14, fontWeight: FontWeight.w600,
          color: theme.primary,
        ),
      ),
      style: OutlinedButton.styleFrom(
        side: BorderSide(color: theme.primaryBorder, width: 1),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(theme.radiusMd),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      ),
    );
  }
}
