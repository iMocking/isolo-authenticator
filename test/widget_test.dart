import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isolo_authenticator/main.dart';
import 'package:isolo_authenticator/utils/otp_util.dart';
import 'package:isolo_authenticator/models/token.dart';

void main() {
  testWidgets('App 启动不崩溃', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(
      child: IsoloAuthenticatorApp(),
    ));
    // 验证应用标题通过 MaterialApp.router 正常构建
    expect(find.byType(MaterialApp), findsOneWidget);
  });

  group('OTP 工具 -', () {
    test('formatCode 对6位数字添加空格', () {
      expect(OtpUtil.formatCode('123456'), '123 456');
    });

    test('formatCode 对8位数字添加空格', () {
      expect(OtpUtil.formatCode('12345678'), '1234 5678');
    });

    test('formatCode 对非6/8位数字直接返回', () {
      expect(OtpUtil.formatCode('12345'), '12345');
    });

    test('parseOtpAuthUri 解析标准 URI', () {
      final uri = 'otpauth://totp/Example:alice@google.com?secret=JBSWY3DPEHPK3PXP&issuer=Example';
      final data = OtpUtil.parseOtpAuthUri(uri);
      expect(data, isNotNull);
      expect(data!.secret, 'JBSWY3DPEHPK3PXP');
      expect(data.issuer, 'Example');
      expect(data.account, 'alice@google.com');
    });

    test('parseOtpAuthUri 对非 otpauth URI 返回 null', () {
      expect(OtpUtil.parseOtpAuthUri(''), isNull);
      expect(OtpUtil.parseOtpAuthUri('not-a-uri'), isNull);
    });

    test('parseOtpAuthUri 对无 secret 返回 null', () {
      expect(OtpUtil.parseOtpAuthUri('otpauth://totp/Example?issuer=Example'), isNull);
    });

    test('generateTOTP 返回6位数字', () {
      final code = OtpUtil.generateTOTP('JBSWY3DPEHPK3PXP');
      expect(code.length, 6);
      expect(int.tryParse(code), isNotNull);
    });
  });

  group('模型序列化 -', () {
    test('Token toJson / fromJson 往返一致', () {
      final now = DateTime(2024, 7, 9, 12, 30, 0);
      final token = Token(
        id: 'test-id',
        name: 'TEST-TOKEN',
        issuer: 'TestIssuer',
        icon: Icons.security,
        secret: 'JBSWY3DPEHPK3PXP',
        xp: 50,
        createdAt: now,
      );
      final json = token.toJson();
      final restored = Token.fromJson(json);
      expect(restored.id, token.id);
      expect(restored.name, token.name);
      expect(restored.issuer, token.issuer);
      expect(restored.secret, token.secret);
      expect(restored.xp, token.xp);
      expect(restored.createdAt, token.createdAt);
    });
  });
}
