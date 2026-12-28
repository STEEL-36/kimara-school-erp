import 'package:school_erp_server/src/auth/password_policy.dart';
import 'package:test/test.dart';

void main() {
  test('accepts strong password', () {
    final result = PasswordPolicy.validate('DemoPass1');
    expect(result.valid, isTrue);
  });

  test('rejects weak password', () {
    final result = PasswordPolicy.validate('short');
    expect(result.valid, isFalse);
    expect(result.errors, isNotEmpty);
  });
}
