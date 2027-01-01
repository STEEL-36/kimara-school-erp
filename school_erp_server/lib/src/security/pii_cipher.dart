import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';

/// Envelope-style authenticated encryption for sensitive PII at rest
/// (NIDA numbers, payroll bank accounts, medical notes).
///
/// Format: `enc:v1:<keyVersion>:<nonceBase64>:<cipherBase64>:<macBase64>`
/// Uses SHA-256 CTR keystream + Encrypt-then-MAC HMAC-SHA256 via `package:crypto`.
/// Unencrypted legacy strings pass through unchanged on [decrypt].
class PiiCipher {
  PiiCipher({
    String? secret,
    this.keyVersion = 'k1',
  }) : _masterKey = (secret ?? '').trim().isNotEmpty
            ? sha256.convert(utf8.encode(secret!.trim())).bytes
            : null;

  static const prefix = 'enc:v1:';
  final String keyVersion;
  final List<int>? _masterKey;
  final Random _rng = Random.secure();

  bool get isEnabled => _masterKey != null;

  static bool isEncrypted(String? value) =>
      value != null && value.startsWith(prefix);

  String? encrypt(String? plaintext) {
    if (plaintext == null) return null;
    if (plaintext.isEmpty || isEncrypted(plaintext)) return plaintext;
    final key = _masterKey;
    if (key == null) return plaintext;

    final nonce = Uint8List.fromList(List<int>.generate(16, (_) => _rng.nextInt(256)));
    final encKey = Hmac(sha256, key).convert(utf8.encode('enc:$keyVersion')).bytes;
    final macKey = Hmac(sha256, key).convert(utf8.encode('mac:$keyVersion')).bytes;

    final plainBytes = utf8.encode(plaintext);
    final cipherBytes = _xorKeystream(encKey, nonce, plainBytes);
    final macInput = <int>[...utf8.encode(keyVersion), ...nonce, ...cipherBytes];
    final mac = Hmac(sha256, macKey).convert(macInput).bytes;

    return '$prefix$keyVersion:${base64Encode(nonce)}:${base64Encode(cipherBytes)}:${base64Encode(mac)}';
  }

  String? decrypt(String? stored, {Map<String, String>? previousSecretsByVersion}) {
    if (stored == null || !isEncrypted(stored)) return stored;
    final parts = stored.substring(prefix.length).split(':');
    if (parts.length != 4) {
      throw const FormatException('Malformed encrypted PII payload');
    }
    final ver = parts[0];
    final nonce = base64Decode(parts[1]);
    final cipherBytes = base64Decode(parts[2]);
    final macBytes = base64Decode(parts[3]);

    final key = _resolveKeyForVersion(ver, previousSecretsByVersion);
    if (key == null) {
      throw StateError('Missing PII decryption key for version "$ver"');
    }

    final macKey = Hmac(sha256, key).convert(utf8.encode('mac:$ver')).bytes;
    final expectedMac = Hmac(sha256, macKey).convert(<int>[...utf8.encode(ver), ...nonce, ...cipherBytes]).bytes;
    if (!_constantTimeEquals(macBytes, expectedMac)) {
      throw StateError('PII integrity check failed');
    }

    final encKey = Hmac(sha256, key).convert(utf8.encode('enc:$ver')).bytes;
    final plainBytes = _xorKeystream(encKey, nonce, cipherBytes);
    return utf8.decode(plainBytes);
  }

  String? rotate(
    String? stored, {
    required PiiCipher nextCipher,
    Map<String, String>? previousSecretsByVersion,
  }) {
    if (stored == null || stored.isEmpty) return stored;
    final plain = decrypt(stored, previousSecretsByVersion: previousSecretsByVersion);
    return nextCipher.encrypt(plain);
  }

  List<int>? _resolveKeyForVersion(String ver, Map<String, String>? prev) {
    if (ver == keyVersion && _masterKey != null) return _masterKey;
    final alt = prev?[ver]?.trim();
    if (alt != null && alt.isNotEmpty) {
      return sha256.convert(utf8.encode(alt)).bytes;
    }
    return _masterKey;
  }

  static List<int> _xorKeystream(List<int> encKey, List<int> nonce, List<int> input) {
    final output = Uint8List(input.length);
    var offset = 0;
    var counter = 0;
    while (offset < input.length) {
      final ctrBytes = <int>[
        (counter >> 24) & 0xff,
        (counter >> 16) & 0xff,
        (counter >> 8) & 0xff,
        counter & 0xff,
      ];
      final block = Hmac(sha256, encKey).convert(<int>[...nonce, ...ctrBytes]).bytes;
      for (var i = 0; i < block.length && offset < input.length; i++, offset++) {
        output[offset] = input[offset] ^ block[i];
      }
      counter++;
    }
    return output;
  }

  static bool _constantTimeEquals(List<int> a, List<int> b) {
    if (a.length != b.length) return false;
    var diff = 0;
    for (var i = 0; i < a.length; i++) {
      diff |= a[i] ^ b[i];
    }
    return diff == 0;
  }
}
