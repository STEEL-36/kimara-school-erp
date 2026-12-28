import 'dart:convert';

import 'package:school_erp_server/src/database/mysql_database.dart';

/// Persists boarding operational records as typed JSON rows.
class BoardingOpsSql {
  BoardingOpsSql(this._db, this._schoolId);

  final MysqlDatabase _db;
  final String _schoolId;

  Future<List<Map<String, dynamic>>> listPayloads(String recordType) async {
    final conn = await _db.connection();
    final result = await conn.execute(
      '''
      SELECT payload FROM boarding_ops_records
      WHERE school_id = :schoolId AND record_type = :type
      ORDER BY updated_at DESC
      ''',
      {'schoolId': _schoolId, 'type': recordType},
    );
    return result.rows.map((row) {
      final raw = row.assoc()['payload'];
      if (raw is Map) {
        return Map<String, dynamic>.from(raw as Map<dynamic, dynamic>);
      }
      return jsonDecode(raw?.toString() ?? '{}') as Map<String, dynamic>;
    }).toList();
  }

  Future<Map<String, dynamic>> savePayload({
    required String recordType,
    required String id,
    required Map<String, dynamic> payload,
  }) async {
    final conn = await _db.connection();
    final json = jsonEncode(payload);
    await conn.execute(
      '''
      INSERT INTO boarding_ops_records (id, school_id, record_type, payload)
      VALUES (:id, :schoolId, :type, :payload)
      ON DUPLICATE KEY UPDATE payload = VALUES(payload), updated_at = NOW()
      ''',
      {'id': id, 'schoolId': _schoolId, 'type': recordType, 'payload': json},
    );
    return payload;
  }
}
