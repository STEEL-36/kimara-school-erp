import 'package:school_erp_server/src/database/mysql_database.dart';

class MysqlMfaRepository {
  MysqlMfaRepository(this._db);
  final MysqlDatabase _db;

  Future<Map<String, dynamic>?> getEnrollment(String userId) async {
    final conn = await _db.connection();
    final result = await conn.execute(
      'SELECT method, secret, verified FROM mfa_enrollments WHERE user_id = :userId LIMIT 1',
      {'userId': userId},
    );
    if (result.rows.isEmpty) return null;
    final d = result.rows.first.assoc();
    return {
      'method': d['method'] ?? 'totp',
      'secret': d['secret'] ?? '',
      'verified': (d['verified'] ?? '0') == '1' || d['verified'] == 1,
    };
  }

  Future<void> upsertEnrollment({
    required String userId,
    required String method,
    required String secret,
    required bool verified,
  }) async {
    final conn = await _db.connection();
    await conn.execute(
      '''
      INSERT INTO mfa_enrollments (user_id, method, secret, verified, created_at, updated_at)
      VALUES (:userId, :method, :secret, :verified, NOW(), NOW())
      ON DUPLICATE KEY UPDATE method = VALUES(method), secret = VALUES(secret),
        verified = VALUES(verified), updated_at = NOW()
      ''',
      {
        'userId': userId,
        'method': method,
        'secret': secret,
        'verified': verified ? 1 : 0,
      },
    );
  }
}
