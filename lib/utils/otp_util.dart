import 'dart:typed_data';
import 'package:crypto/crypto.dart';

class OtpUtil {
  static Uint8List _base32Decode(String input) {
    const base32Chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ234567';
    String bits = '';

    for (int i = 0; i < input.toUpperCase().replaceAll('=', '').length; i++) {
      final char = input.toUpperCase()[i];
      final idx = base32Chars.indexOf(char);
      if (idx == -1) continue;
      bits += idx.toRadixString(2).padLeft(5, '0');
    }

    final bytes = <int>[];
    for (int i = 0; i + 8 <= bits.length; i += 8) {
      bytes.add(int.parse(bits.substring(i, i + 8), radix: 2));
    }

    return Uint8List.fromList(bytes);
  }

  static String generateHOTP(String secret, int counter, {int digits = 6}) {
    final key = _base32Decode(secret);

    final counterBytes = Uint8List(8);
    int c = counter;
    for (int i = 7; i >= 0; i--) {
      counterBytes[i] = c & 0xff;
      c >>= 8;
    }

    final hmac = Hmac(sha1, key);
    final digest = hmac.convert(counterBytes);
    final hash = digest.bytes;

    final offset = hash[hash.length - 1] & 0xf;
    final binary = ((hash[offset] & 0x7f) << 24) |
        ((hash[offset + 1] & 0xff) << 16) |
        ((hash[offset + 2] & 0xff) << 8) |
        (hash[offset + 3] & 0xff);

    final otp = binary % BigInt.from(10).pow(digits).toInt();
    return otp.toString().padLeft(digits, '0');
  }

  static String generateTOTP(String secret, {int period = 30, int digits = 6}) {
    final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    final counter = now ~/ period;
    return generateHOTP(secret, counter, digits: digits);
  }

  static int getRemainingSeconds({int period = 30}) {
    final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    return period - (now % period);
  }

  static String formatCode(String code) {
    if (code.length == 6) {
      return '${code.substring(0, 3)} ${code.substring(3)}';
    }
    return code;
  }
}
