import 'package:school_erp_server/src/database/mysql_database.dart';

abstract class SecurityAuditRepository {
  Future<void> record({
    required String userId,
    required String? schoolId,
    required String action,
    required String resourceType,
    String? resourceId,
    String? actorRole,
    String? ipAddress,
    String? detail,
    Map<String, dynamic>? metadata,
    bool success = true,
  });

  Future<List<Map<String, dynamic>>> list({
    String? schoolId,
    String? userId,
    int limit = 100,
  });
}

class InMemorySecurityAuditRepository implements SecurityAuditRepository {
  static final shared = InMemorySecurityAuditRepository._();
  InMemorySecurityAuditRepository._();

  final _entries = <Map<String, dynamic>>[];

  @override
  Future<void> record({
    required String userId,
    required String? schoolId,
    required String action,
    required String resourceType,
    String? resourceId,
    String? actorRole,
    String? ipAddress,
    String? detail,
    Map<String, dynamic>? metadata,
    bool success = true,
  }) async {
    _entries.insert(0, {
      'id': 'sec-${DateTime.now().microsecondsSinceEpoch}',
      'userId': userId,
      'schoolId': schoolId,
      'action': action,
      'resourceType': resourceType,
      if (resourceId != null) 'resourceId': resourceId,
      if (actorRole != null) 'actorRole': actorRole,
      if (ipAddress != null) 'ipAddress': ipAddress,
      if (detail != null) 'detail': detail,
      'metadata': metadata ?? {},
      'success': success,
      'timestamp': DateTime.now().toUtc().toIso8601String(),
    });
    if (_entries.length > 5000) _entries.removeRange(5000, _entries.length);
  }

  @override
  Future<List<Map<String, dynamic>>> list({
    String? schoolId,
    String? userId,
    int limit = 100,
  }) async {
    return _entries
        .where((e) {
          if (schoolId != null && e['schoolId'] != schoolId) return false;
          if (userId != null && e['userId'] != userId) return false;
          return true;
        })
        .take(limit)
        .toList();
  }
}

class MysqlSecurityAuditRepository implements SecurityAuditRepository {
  MysqlSecurityAuditRepository(this._db);
  final MysqlDatabase _db;

  @override
  Future<void> record({
    required String userId,
    required String? schoolId,
    required String action,
    required String resourceType,
    String? resourceId,
    String? actorRole,
    String? ipAddress,
    String? detail,
    Map<String, dynamic>? metadata,
    bool success = true,
  }) async {
    final conn = await _db.connection();
    await conn.execute(
      '''
      INSERT INTO security_audit_log
        (user_id, school_id, action, resource_type, resource_id, actor_role, ip_address, detail, metadata_json, success)
      VALUES
        (:userId, :schoolId, :action, :resourceType, :resourceId, :actorRole, :ipAddress, :detail, :metadata, :success)
      ''',
      {
        'userId': userId,
        'schoolId': schoolId,
        'action': action,
        'resourceType': resourceType,
        'resourceId': resourceId,
        'actorRole': actorRole,
        'ipAddress': ipAddress,
        'detail': detail ?? '',
        'metadata': metadata == null ? null : _encodeJson(metadata),
        'success': success ? 1 : 0,
      },
    );
  }

  @override
  Future<List<Map<String, dynamic>>> list({
    String? schoolId,
    String? userId,
    int limit = 100,
  }) async {
    final conn = await _db.connection();
    final clauses = <String>[];
    final params = <String, dynamic>{'limit': limit.toString()};
    if (schoolId != null) {
      clauses.add('school_id = :schoolId');
      params['schoolId'] = schoolId;
    }
    if (userId != null) {
      clauses.add('user_id = :userId');
      params['userId'] = userId;
    }
    final where = clauses.isEmpty ? '' : 'WHERE ${clauses.join(' AND ')}';
    final result = await conn.execute(
      'SELECT * FROM security_audit_log $where ORDER BY created_at DESC LIMIT :limit',
      params,
    );
    return result.rows.map((r) => r.assoc()).toList();
  }

  String _encodeJson(Map<String, dynamic> map) => map.toString();
}
