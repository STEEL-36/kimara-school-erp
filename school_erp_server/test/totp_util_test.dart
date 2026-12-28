import 'package:school_erp_server/src/auth/totp_util.dart';
import 'package:test/test.dart';

void main() {
  test('generates and verifies TOTP for same time window', () {
    const secret = 'JBSWY3DPEHPK3PXP';
    final at = DateTime.utc(2025, 1, 1, 0, 0, 0);
    final code = generateTotpCode(secret: secret, at: at);
    expect(verifyTotpCode(secret: secret, code: code, now: at), isTrue);
  });

  test('rejects invalid code', () {
    expect(verifyTotpCode(secret: 'JBSWY3DPEHPK3PXP', code: '000001'), isFalse);
  });
}
