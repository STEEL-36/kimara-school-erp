import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';

const _base32Alphabet = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ234567';

/// Generates a base32 secret suitable for authenticator apps.
String generateTotpSecret([int length = 16]) {
  final random = Random.secure();
  return List.generate(length, (_) => _base32Alphabet[random.nextInt(_base32Alphabet.length)]).join();
}

/// Verifies a 6-digit TOTP code with ±[window] time steps (30s each).
bool verifyTotpCode({
  required String secret,
  required String code,
  int window = 1,
  DateTime? now,
}) {
  final normalized = code.replaceAll(RegExp(r'\s'), '');
  if (!RegExp(r'^\d{6}$').hasMatch(normalized)) return false;
  final instant = now ?? DateTime.now();
  for (var offset = -window; offset <= window; offset++) {
    final at = instant.add(Duration(seconds: offset * 30));
    if (generateTotpCode(secret: secret, at: at) == normalized) return true;
  }
  return false;
}

String generateTotpCode({required String secret, DateTime? at}) {
  final time = at ?? DateTime.now();
  final counter = time.millisecondsSinceEpoch ~/ 1000 ~/ 30;
  final key = _decodeBase32(secret);
  final counterBytes = ByteData(8)..setInt64(0, counter);
  final digest = Hmac(sha1, key).convert(counterBytes.buffer.asUint8List()).bytes;
  final offset = digest.last & 0x0f;
  final binary = ((digest[offset] & 0x7f) << 24) |
      ((digest[offset + 1] & 0xff) << 16) |
      ((digest[offset + 2] & 0xff) << 8) |
      (digest[offset + 3] & 0xff);
  return (binary % 1000000).toString().padLeft(6, '0');
}

Uint8List _decodeBase32(String input) {
  final cleaned = input.replaceAll(RegExp(r'[^A-Z2-7]'), '').toUpperCase();
  var buffer = 0;
  var bitsLeft = 0;
  final out = <int>[];
  for (final char in cleaned.codeUnits) {
    final val = _base32Alphabet.indexOf(String.fromCharCode(char));
    if (val < 0) continue;
    buffer = (buffer << 5) | val;
    bitsLeft += 5;
    if (bitsLeft >= 8) {
      bitsLeft -= 8;
      out.add((buffer >> bitsLeft) & 0xff);
    }
  }
  return Uint8List.fromList(out);
}

String totpProvisioningUri({
  required String secret,
  required String accountName,
  String issuer = 'SchoolERP',
}) {
  final label = Uri.encodeComponent('$issuer:$accountName');
  final params = 'secret=${Uri.encodeComponent(secret)}&issuer=${Uri.encodeComponent(issuer)}';
  return 'otpauth://totp/$label?$params';
}
