import 'package:bcrypt/bcrypt.dart';

class PasswordHasher {
  static bool allowLegacyFormats = false;

  static String hash(String plainPassword) {
    return BCrypt.hashpw(plainPassword, BCrypt.gensalt());
  }

  static bool verify(String plainPassword, String storedHash) {
    if (storedHash.isEmpty) return false;
    if (allowLegacyFormats) {
      if (storedHash == 'demo_hash') return plainPassword == 'demo';
      if (storedHash.startsWith('plain:')) {
        return plainPassword == storedHash.substring('plain:'.length);
      }
    }
    if (storedHash.startsWith(r'$2')) {
      try {
        return BCrypt.checkpw(plainPassword, storedHash);
      } catch (_) {
        return false;
      }
    }
    return false;
  }
}
