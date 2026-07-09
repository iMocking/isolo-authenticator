import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/providers.dart';
import '../utils/otp_util.dart';
import '../models/enums.dart';
import '../l10n/app_localizations.dart';
import 'painters/detail_corner_painter.dart';
import 'painters/large_ring_painter.dart';
import 'painters/hex_button_clipper.dart';

/// 大号 OTP 代码显示 + 倒计时 + 操作按钮组合组件
class OtpDisplay extends ConsumerStatefulWidget {
  final String tokenId;
  final String secret;

  const OtpDisplay({
    super.key,
    required this.tokenId,
    required this.secret,
  });

  @override
  ConsumerState<OtpDisplay> createState() => _OtpDisplayState();
}

class _OtpDisplayState extends ConsumerState<OtpDisplay> {
  late String _code;
  late int _remaining;
  late Timer _timer;
  bool _copied = false;

  @override
  void initState() {
    super.initState();
    _code = OtpUtil.generateTOTP(widget.secret);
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
          _code = OtpUtil.generateTOTP(widget.secret);
          _remaining = newRemaining;
        });
      } else {
        setState(() => _remaining = newRemaining);
      }
    });
  }

  Future<void> _copyCode() async {
    if (_code.isEmpty) return;
    await Clipboard.setData(ClipboardData(text: _code));
    setState(() => _copied = true);
    ref.read(appStateProvider).logVerification(widget.tokenId, VerificationStatus.success);
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) setState(() => _copied = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = ref.watch(themeProvider).theme;
    final loc = AppLocalizations.of(context);
    final codeParts = OtpUtil.formatCode(_code).split(' ');
    const strokeWidth = 3.0;
    const radius = 52.0;
    final progress = _remaining / 30;

    return Column(children: [
      // OTP 代码
      Container(
        margin: const EdgeInsets.symmetric(horizontal: 32),
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
        child: Stack(children: [
          for (final pos in ['tl', 'tr', 'bl', 'br'])
            Positioned(
              top: pos.startsWith('t') ? 0 : null,
              bottom: pos.startsWith('b') ? 0 : null,
              left: pos.endsWith('l') ? 0 : null,
              right: pos.endsWith('r') ? 0 : null,
              child: SizedBox(width: 20, height: 20,
                child: CustomPaint(painter: DetailCornerPainter(theme.primary, pos, 2.0))),
            ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
            child: Column(children: [
              Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                Text(codeParts.isNotEmpty ? codeParts[0] : '---',
                  style: theme.monoFont.copyWith(fontSize: 48, fontWeight: FontWeight.w700,
                    color: theme.primary, letterSpacing: 0.18,
                    shadows: [
                      Shadow(color: theme.primary.withValues(alpha: 0.4), blurRadius: 24),
                      Shadow(color: theme.primary.withValues(alpha: 0.15), blurRadius: 60),
                    ])),
                const SizedBox(width: 12),
                Text(codeParts.length > 1 ? codeParts[1] : '---',
                  style: theme.monoFont.copyWith(fontSize: 48, fontWeight: FontWeight.w700,
                    color: theme.primary, letterSpacing: 0.18,
                    shadows: [
                      Shadow(color: theme.primary.withValues(alpha: 0.4), blurRadius: 24),
                      Shadow(color: theme.primary.withValues(alpha: 0.15), blurRadius: 60),
                    ])),
              ]),
              const SizedBox(height: 8),
              Text(loc.translate('detail.verificationCode'),
                style: theme.monoFont.copyWith(fontSize: 10, color: theme.fgTertiary, letterSpacing: 0.15)),
            ]),
          ),
        ]),
      ),
      const SizedBox(height: 24),

      // 倒计时圆环
      Center(child: SizedBox(width: 120, height: 120,
        child: Stack(alignment: Alignment.center, children: [
          CustomPaint(size: const Size(120, 120),
            painter: LargeRingPainter(
              strokeWidth: strokeWidth, radius: radius,
              progress: progress, ringColor: theme.primary,
              bgColor: theme.borderDefault)),
          Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Text('$_remaining', style: theme.displayFont.copyWith(
              fontSize: 32, fontWeight: FontWeight.w700, color: theme.primary, height: 1)),
            const SizedBox(height: 4),
            Text(loc.translate('detail.seconds'), style: theme.displayFont.copyWith(
              fontSize: 10, color: theme.fgTertiary, letterSpacing: 0.2)),
          ]),
        ]),
      )),
      const SizedBox(height: 32),

      // 操作按钮
      Padding(padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(children: [
          SizedBox(width: 280, height: 48,
            child: ClipPath(clipper: const HexButtonClipper(8),
              child: Material(color: theme.primary,
                child: InkWell(onTap: _copyCode,
                  child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Icon(Icons.copy, size: 18, color: theme.primaryForeground),
                    const SizedBox(width: 8),
                    Text(_copied ? loc.translate('detail.copied') : loc.translate('detail.copy'),
                      style: theme.displayFont.copyWith(fontSize: 15, fontWeight: FontWeight.w700,
                        color: theme.primaryForeground, letterSpacing: 0.12)),
                  ]),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(width: 280, height: 44,
            child: ClipPath(clipper: const HexButtonClipper(6),
              child: OutlinedButton(onPressed: () {},
                style: OutlinedButton.styleFrom(
                  side: BorderSide(color: theme.primaryBorder, width: 1),
                  shape: const RoundedRectangleBorder()),
                child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Icon(Icons.edit, size: 16, color: theme.primary),
                  const SizedBox(width: 8),
                  Text(loc.translate('detail.manualEntry'),
                    style: theme.displayFont.copyWith(fontSize: 13, fontWeight: FontWeight.w500,
                      color: theme.primary, letterSpacing: 0.12)),
                ]),
              ),
            ),
          ),
        ]),
      ),
    ]);
  }
}
