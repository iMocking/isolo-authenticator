import 'dart:math';
import 'package:flutter/material.dart';

/// 机甲量子盾牌绘制器
class QuantumShieldPainter extends CustomPainter {
  final Color color;
  QuantumShieldPainter({this.color = const Color(0xFF00F0FF)});

  @override
  void paint(Canvas canvas, Size size) {
    final c = color;
    final border = Paint()
      ..style = PaintingStyle.stroke
      ..color = c
      ..strokeWidth = 1.8;
    final fill = Paint()
      ..style = PaintingStyle.fill
      ..color = c.withValues(alpha: 0.15);

    final cx = size.width / 2;
    final cy = size.height / 2;
    final r = size.width * 0.38;

    // 盾牌六边形
    final shield = Path();
    for (int i = 0; i < 6; i++) {
      final a = -pi / 2 + i * pi / 3;
      final x = cx + r * cos(a);
      final y = cy + r * sin(a);
      i == 0 ? shield.moveTo(x, y) : shield.lineTo(x, y);
    }
    shield.close();
    canvas.drawPath(shield, fill);
    canvas.drawPath(shield, border);

    // 量子能量环
    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..color = c.withValues(alpha: 0.5)
      ..strokeWidth = 1;
    canvas.drawCircle(Offset(cx, cy), r * 0.55, ring);

    // 量子核心
    canvas.drawCircle(Offset(cx, cy), r * 0.18, fill);
    canvas.drawCircle(Offset(cx, cy), r * 0.18, border);

    // 四角科技节点
    for (int i = 0; i < 4; i++) {
      final a = -pi / 2 + i * pi / 2;
      canvas.drawCircle(
        Offset(cx + r * 1.2 * cos(a), cy + r * 1.2 * sin(a)), 2, border);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}

/// 量子盾牌图标组件
class QuantumShieldIcon extends StatelessWidget {
  final double size;
  final Color? color;
  const QuantumShieldIcon({super.key, this.size = 24, this.color});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size, height: size,
      child: CustomPaint(painter: QuantumShieldPainter(color: color ?? const Color(0xFF00F0FF))),
    );
  }
}

// ============================================================
// 图标注册表（名称 → IconData）
// ============================================================

const Map<String, IconData> iconRegistry = {
  'shield_quantum': Icons.security,
  'code': Icons.code,
  'security': Icons.security,
  'chat': Icons.chat,
  'videogame_asset': Icons.videogame_asset,
  'cloud': Icons.cloud,
  'shopping_cart': Icons.shopping_cart,
  'group': Icons.group,
  'alternate_email': Icons.alternate_email,
  'phone_iphone': Icons.phone_iphone,
  'cloud_download': Icons.cloud_download,
  'chat_bubble': Icons.chat_bubble,
  'brush': Icons.brush,
  'dns': Icons.dns,
  'fork_left': Icons.fork_left,
  'source': Icons.source,
  'developer_mode': Icons.developer_mode,
  'web': Icons.web,
  'bolt': Icons.bolt,
  'water_drop': Icons.water_drop,
  'inventory_2': Icons.inventory_2,
  'vpn_key': Icons.vpn_key,
};

IconData resolveIcon(String name) => iconRegistry[name] ?? Icons.vpn_key;

String iconNameOf(IconData icon) {
  for (final e in iconRegistry.entries) {
    if (e.value.codePoint == icon.codePoint &&
        e.value.fontFamily == icon.fontFamily) return e.key;
  }
  return 'vpn_key';
}
