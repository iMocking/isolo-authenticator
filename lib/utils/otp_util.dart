import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:crypto/crypto.dart';

/// 解析 otpauth:// URI 后的结果
class OtpAuthData {
  final String secret;
  final String issuer;
  final String account;
  final String algorithm;
  final int digits;
  final int period;

  const OtpAuthData({
    required this.secret,
    required this.issuer,
    required this.account,
    this.algorithm = 'SHA1',
    this.digits = 6,
    this.period = 30,
  });
}

/// OTP 工具类
///
/// 【技术专家】算法说明：
/// - 支持 SHA1 / SHA256 / SHA512 三种哈希算法
/// - 支持自定义位数（6 或 8 位）
/// - 实现符合 RFC 4226（HOTP）和 RFC 6238（TOTP）标准
class OtpUtil {
  /// Base32 解码
  static Uint8List _base32Decode(String input) {
    const base32Chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ234567';
    final clean = input.toUpperCase().replaceAll('=', '');
    final bits = StringBuffer();

    for (int i = 0; i < clean.length; i++) {
      final idx = base32Chars.indexOf(clean[i]);
      if (idx == -1) continue;
      bits.write(idx.toRadixString(2).padLeft(5, '0'));
    }

    final bytes = <int>[];
    final bitStr = bits.toString();
    for (int i = 0; i + 8 <= bitStr.length; i += 8) {
      bytes.add(int.parse(bitStr.substring(i, i + 8), radix: 2));
    }

    return Uint8List.fromList(bytes);
  }

  /// 将整数转为 8 字节大端序
  static Uint8List _counterToBytes(int counter) {
    final bytes = Uint8List(8);
    for (int i = 7; i >= 0; i--) {
      bytes[i] = counter & 0xff;
      counter >>= 8;
    }
    return bytes;
  }

  /// 根据算法名称获取 Hash 实现
  static Hash _getHash(String algorithm) {
    switch (algorithm.toUpperCase()) {
      case 'SHA256':
      case 'SHA-256':
        return sha256;
      case 'SHA512':
      case 'SHA-512':
        return sha512;
      default:
        return sha1;
    }
  }

  /// 生成 HOTP（HMAC-Based One-Time Password）
  ///
  /// [secret] Base32 编码的密钥
  /// [counter] 计数器值
  /// [digits] 输出位数（6 或 8）
  /// [algorithm] 哈希算法（SHA1 / SHA256 / SHA512）
  static String generateHOTP(
    String secret,
    int counter, {
    int digits = 6,
    String algorithm = 'SHA1',
  }) {
    if (secret.isEmpty) {
      return ''.padLeft(digits, '0');
    }

    final key = _base32Decode(secret);
    final counterBytes = _counterToBytes(counter);
    final hash = _getHash(algorithm);
    final hmac = Hmac(hash, key);
    final digest = hmac.convert(counterBytes);
    final hmacResult = digest.bytes;

    final offset = hmacResult[hmacResult.length - 1] & 0xf;
    final binary = ((hmacResult[offset] & 0x7f) << 24) |
        ((hmacResult[offset + 1] & 0xff) << 16) |
        ((hmacResult[offset + 2] & 0xff) << 8) |
        (hmacResult[offset + 3] & 0xff);

    final otp = binary % _pow10(digits);
    return otp.toString().padLeft(digits, '0');
  }

  /// 生成 TOTP（Time-Based One-Time Password）
  static String generateTOTP(
    String secret, {
    int period = 30,
    int digits = 6,
    String algorithm = 'SHA1',
  }) {
    final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    final counter = now ~/ period;
    return generateHOTP(secret, counter, digits: digits, algorithm: algorithm);
  }

  /// 获取当前周期的剩余秒数
  static int getRemainingSeconds({int period = 30}) {
    final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    return period - (now % period);
  }

  /// 格式化 OTP 代码（XXX XXX）
  static String formatCode(String code) {
    if (code.length == 6) {
      return '${code.substring(0, 3)} ${code.substring(3)}';
    }
    if (code.length == 8) {
      return '${code.substring(0, 4)} ${code.substring(4)}';
    }
    return code;
  }

  /// 解析 otpauth:// URI
  ///
  /// 支持格式：
  ///   otpauth://totp/Example:alice@google.com?secret=JBSWY3DPEHPK3PXP&issuer=Example
  ///   otpauth://hotp/Example?secret=JBSWY3DPEHPK3PXP&counter=1
  ///
  /// 【错误场景】URI 格式无效或缺少 secret 返回 null
  static OtpAuthData? parseOtpAuthUri(String uri) {
    try {
      if (!uri.startsWith('otpauth://')) return null;

      final uriObj = Uri.parse(uri);
      final type = uriObj.host.toLowerCase();
      if (type != 'totp' && type != 'hotp') return null;

      final secret = uriObj.queryParameters['secret'] ?? '';
      if (secret.isEmpty) return null;

      // 优先取查询参数中的 issuer
      String issuer = uriObj.queryParameters['issuer'] ?? '';
      String account = '';

      // 解析路径部分：/issuer:account 或 /account
      final path =
          uriObj.pathSegments.isNotEmpty ? uriObj.pathSegments.first : '';
      if (path.contains(':')) {
        final parts = path.split(':');
        if (issuer.isEmpty) issuer = parts[0];
        account = parts.sublist(1).join(':');
      } else {
        account = path;
      }

      if (issuer.isEmpty && account.isNotEmpty) {
        issuer = account;
      }

      final algorithm =
          (uriObj.queryParameters['algorithm'] ?? 'SHA1').toUpperCase();
      final digits = int.tryParse(uriObj.queryParameters['digits'] ?? '') ?? 6;
      final period = int.tryParse(uriObj.queryParameters['period'] ?? '') ?? 30;

      return OtpAuthData(
        secret: secret,
        issuer: issuer.isNotEmpty ? issuer : 'Unknown',
        account: account.isNotEmpty ? account : issuer,
        algorithm: algorithm,
        digits: digits,
        period: period,
      );
    } catch (_) {
      return null;
    }
  }

  /// 根据发行方名称返回对应的 Material Icon
  static IconData iconForIssuer(String issuer) {
    switch (issuer.toUpperCase()) {
      case 'GITHUB':
        return Icons.code;
      case 'GOOGLE':
      case 'GMAIL':
        return Icons.security;
      case 'DISCORD':
        return Icons.chat;
      case 'STEAM':
        return Icons.videogame_asset;
      case 'MICROSOFT':
      case 'AZURE':
        return Icons.cloud;
      case 'AMAZON':
      case 'AWS':
        return Icons.shopping_cart;
      case 'FACEBOOK':
      case 'META':
        return Icons.facebook;
      case 'TWITTER':
      case 'X':
        return Icons.alternate_email;
      case 'APPLE':
        return Icons.apple;
      case 'DROPBOX':
        return Icons.cloud_download;
      case 'SLACK':
        return Icons.chat_bubble;
      case 'ADOBE':
        return Icons.brush;
      case 'DOCKER':
      case 'DOCKER HUB':
        return Icons.dns;
      case 'GITLAB':
        return Icons.fork_left;
      case 'BITBUCKET':
        return Icons.source;
      case 'HEROKU':
        return Icons.developer_mode;
      case 'NETLIFY':
        return Icons.web;
      case 'VERCEL':
        return Icons.bolt;
      case 'DIGITALOCEAN':
        return Icons.water_drop;
      case 'NPM':
        return Icons.inventory_2;
      default:
        return Icons.vpn_key;
    }
  }

  /// 10 的 n 次方
  static int _pow10(int n) {
    int result = 1;
    for (int i = 0; i < n; i++) {
      result *= 10;
    }
    return result;
  }
}
