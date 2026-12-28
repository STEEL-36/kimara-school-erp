import 'package:school_erp_server/src/auth/password_hasher.dart';
import 'package:test/test.dart';

void main() {
  test('verify demo legacy hash when legacy formats allowed', () {
    PasswordHasher.allowLegacyFormats = true;
    addTearDown(() => PasswordHasher.allowLegacyFormats = false);
    expect(PasswordHasher.verify('demo', 'demo_hash'), isTrue);
    expect(PasswordHasher.verify('wrong', 'demo_hash'), isFalse);
  });

  test('hash and verify bcrypt', () {
    final hash = PasswordHasher.hash('SecurePass123!');
    expect(PasswordHasher.verify('SecurePass123!', hash), isTrue);
    expect(PasswordHasher.verify('wrong', hash), isFalse);
  });
}
