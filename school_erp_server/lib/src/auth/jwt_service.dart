import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:school_erp_server/src/auth/jwt_claims.dart';

/// HMAC-signed JWT (header.payload.signature). Legacy userId.exp.sig tokens are rejected.
class JwtService {
  JwtService(this.secret);
  final String secret;

  static const _header = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9'; // {"alg":"HS256","typ":"JWT"}

  String signClaims(JwtClaims claims) {
    final payloadB64 = _b64UrlEncode(utf8.encode(jsonEncode(claims.toJson())));
    final signingInput = '$_header.$payloadB64';
    final signature = _sign(signingInput);
    return '$signingInput.$signature';
  }

  /// Backward-compatible name: issues minimal token (callers should use [signClaims]).
  @Deprecated('Use signClaims with full tenant claims')
  String sign(String userId, {Duration expiresIn = const Duration(hours: 1)}) {
    final exp = DateTime.now().add(expiresIn).millisecondsSinceEpoch ~/ 1000;
    return signClaims(JwtClaims(
      userId: userId,
      roles: const [],
      institutionId: '',
      activeRole: '',
      expiresAtEpoch: exp,
    ));
  }

  JwtClaims? verifyClaims(String token) {
    final parts = token.split('.');
    if (parts.length != 3) return _tryLegacy(token);
    if (parts[0] != _header) return null;
    final payloadJson = utf8.decode(_b64UrlDecode(parts[1]));
    final map = jsonDecode(payloadJson) as Map<String, dynamic>;
    final claims = JwtClaims.fromJson(map);
    final signingInput = '${parts[0]}.${parts[1]}';
    if (_sign(signingInput) != parts[2]) return null;
    if (DateTime.now().millisecondsSinceEpoch ~/ 1000 > claims.expiresAtEpoch) return null;
    if (claims.userId.isEmpty) return null;
    return claims;
  }

  JwtVerification? verify(String token) {
    final claims = verifyClaims(token);
    if (claims == null) return null;
    return JwtVerification(userId: claims.userId, expiresAtEpoch: claims.expiresAtEpoch);
  }

  /// Legacy tokens (userId.exp.sig) are no longer accepted in production paths.
  JwtClaims? _tryLegacy(String token) {
    final parts = token.split('.');
    if (parts.length != 3) return null;
    final userId = parts[0];
    final exp = int.tryParse(parts[1]);
    if (exp == null || userId.isEmpty) return null;
    final payload = '${parts[0]}.${parts[1]}';
    if (_sign(payload) != parts[2]) return null;
    if (DateTime.now().millisecondsSinceEpoch ~/ 1000 > exp) return null;
    return null;
  }

  String _sign(String input) =>
      Hmac(sha256, utf8.encode(secret)).convert(utf8.encode(input)).toString();

  String _b64UrlEncode(List<int> bytes) =>
      base64Url.encode(bytes).replaceAll('=', '');

  List<int> _b64UrlDecode(String input) {
    var normalized = input.replaceAll('-', '+').replaceAll('_', '/');
    while (normalized.length % 4 != 0) {
      normalized += '=';
    }
    return base64Url.decode(normalized);
  }
}

class JwtVerification {
  const JwtVerification({required this.userId, required this.expiresAtEpoch});
  final String userId;
  final int expiresAtEpoch;
}
