import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:school_erp_server/src/database/mysql_database.dart';

abstract class TokenRepository {
  Future<void> save({
    required String userId,
    required String refreshToken,
    required DateTime expiresAt,
  });

  Future<bool> validate(String refreshToken);
  Future<String?> userIdFor(String refreshToken);
  Future<void> revoke(String refreshToken);
}

class InMemoryTokenRepository implements TokenRepository {
  final Map<String, _RefreshSession> _refreshByHash = {};

  String _hash(String raw) => sha256.convert(utf8.encode(raw)).toString();

  @override
  Future<void> save({
    required String userId,
    required String refreshToken,
    required DateTime expiresAt,
  }) async {
    _refreshByHash[_hash(refreshToken)] = _RefreshSession(
      userId: userId,
      expiresAt: expiresAt,
      revokedAt: null,
    );
  }

  @override
  Future<bool> validate(String refreshToken) async {
    final session = _refreshByHash[_hash(refreshToken)];
    if (session == null) return false;
    if (session.revokedAt != null) return false;
    return DateTime.now().isBefore(session.expiresAt);
  }

  @override
  Future<String?> userIdFor(String refreshToken) async {
    return _refreshByHash[_hash(refreshToken)]?.userId;
  }

  @override
  Future<void> revoke(String refreshToken) async {
    final key = _hash(refreshToken);
    final session = _refreshByHash[key];
    if (session == null) return;
    _refreshByHash[key] = _RefreshSession(
      userId: session.userId,
      expiresAt: session.expiresAt,
      revokedAt: DateTime.now(),
    );
  }
}

class MysqlTokenRepository implements TokenRepository {
  MysqlTokenRepository(this._db);
  final MysqlDatabase _db;

  String _hash(String raw) => sha256.convert(utf8.encode(raw)).toString();

  @override
  Future<void> save({
    required String userId,
    required String refreshToken,
    required DateTime expiresAt,
  }) async {
    final conn = await _db.connection();
    await conn.execute(
      '''
      INSERT INTO refresh_tokens (id, user_id, token_hash, expires_at, created_at)
      VALUES (UUID(), :userId, :hash, :expiresAt, NOW())
      ''',
      {
        'userId': userId,
        'hash': _hash(refreshToken),
        'expiresAt': _toSqlDateTime(expiresAt),
      },
    );
  }

  @override
  Future<bool> validate(String refreshToken) async {
    final conn = await _db.connection();
    final result = await conn.execute(
      '''
      SELECT id
      FROM refresh_tokens
      WHERE token_hash = :hash
        AND revoked_at IS NULL
        AND expires_at > NOW()
      LIMIT 1
      ''',
      {'hash': _hash(refreshToken)},
    );
    return result.rows.isNotEmpty;
  }

  @override
  Future<String?> userIdFor(String refreshToken) async {
    final conn = await _db.connection();
    final result = await conn.execute(
      '''
      SELECT user_id
      FROM refresh_tokens
      WHERE token_hash = :hash
      LIMIT 1
      ''',
      {'hash': _hash(refreshToken)},
    );
    if (result.rows.isEmpty) return null;
    return result.rows.first.assoc()['user_id'];
  }

  @override
  Future<void> revoke(String refreshToken) async {
    final conn = await _db.connection();
    await conn.execute(
      '''
      UPDATE refresh_tokens
      SET revoked_at = NOW()
      WHERE token_hash = :hash AND revoked_at IS NULL
      ''',
      {'hash': _hash(refreshToken)},
    );
  }

  String _toSqlDateTime(DateTime dt) {
    final utc = dt.toUtc();
    String two(int v) => v.toString().padLeft(2, '0');
    return '${utc.year}-${two(utc.month)}-${two(utc.day)} ${two(utc.hour)}:${two(utc.minute)}:${two(utc.second)}';
  }
}

class _RefreshSession {
  _RefreshSession({
    required this.userId,
    required this.expiresAt,
    required this.revokedAt,
  });

  final String userId;
  final DateTime expiresAt;
  final DateTime? revokedAt;
}
