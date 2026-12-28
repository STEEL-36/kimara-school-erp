import 'dart:convert';

import 'package:school_erp_server/src/database/mysql_database.dart';

abstract class AuditEventRepository {
  Future<void> record({
    required String actorUserId,
    required String actorRole,
    required String action,
    required String resourceType,
    String? resourceId,
    String? schoolId,
    Map<String, dynamic>? beforeData,
    Map<String, dynamic>? afterData,
    Map<String, dynamic>? metadata,
  });

  Future<List<Map<String, dynamic>>> listRecent({
    int limit = 100,
    String? schoolId,
    String? actorUserId,
    String? action,
    String? resourceType,
  });
}

class InMemoryAuditEventRepository implements AuditEventRepository {
  final List<Map<String, dynamic>> _events = [];

  @override
  Future<void> record({
    required String actorUserId,
    required String actorRole,
    required String action,
    required String resourceType,
    String? resourceId,
    String? schoolId,
    Map<String, dynamic>? beforeData,
    Map<String, dynamic>? afterData,
    Map<String, dynamic>? metadata,
  }) async {
    _events.insert(0, {
      'id': 'aud-${_events.length + 1}',
      'actorUserId': actorUserId,
      'actorRole': actorRole,
      'schoolId': schoolId,
      'action': action,
      'resourceType': resourceType,
      'resourceId': resourceId,
      'before': beforeData ?? const {},
      'after': afterData ?? const {},
      'metadata': metadata ?? const {},
      'createdAt': DateTime.now().toIso8601String(),
    });
  }

  @override
  Future<List<Map<String, dynamic>>> listRecent({
    int limit = 100,
    String? schoolId,
    String? actorUserId,
    String? action,
    String? resourceType,
  }) async {
    Iterable<Map<String, dynamic>> items = _events;
    if (schoolId != null && schoolId.isNotEmpty) {
      items = items.where((e) => e['schoolId'] == schoolId);
    }
    if (actorUserId != null && actorUserId.isNotEmpty) {
      items = items.where((e) => e['actorUserId'] == actorUserId);
    }
    if (action != null && action.isNotEmpty) {
      items = items.where((e) => e['action'] == action);
    }
    if (resourceType != null && resourceType.isNotEmpty) {
      items = items.where((e) => e['resourceType'] == resourceType);
    }
    return items.take(limit).toList();
  }
}

class MysqlAuditEventRepository implements AuditEventRepository {
  MysqlAuditEventRepository(this._db);
  final MysqlDatabase _db;

  @override
  Future<void> record({
    required String actorUserId,
    required String actorRole,
    required String action,
    required String resourceType,
    String? resourceId,
    String? schoolId,
    Map<String, dynamic>? beforeData,
    Map<String, dynamic>? afterData,
    Map<String, dynamic>? metadata,
  }) async {
    final conn = await _db.connection();
    final meta = Map<String, dynamic>.from(metadata ?? const {});
    if (schoolId != null && schoolId.isNotEmpty) {
      meta.putIfAbsent('schoolId', () => schoolId);
    }
    try {
      await conn.execute(
        '''
        INSERT INTO audit_events
        (id, actor_user_id, actor_role, school_id, action, resource_type, resource_id, before_json, after_json, metadata_json, created_at)
        VALUES (UUID(), :actorUserId, :actorRole, :schoolId, :action, :resourceType, :resourceId, :beforeJson, :afterJson, :metaJson, NOW())
        ''',
        {
          'actorUserId': actorUserId,
          'actorRole': actorRole,
          'schoolId': schoolId,
          'action': action,
          'resourceType': resourceType,
          'resourceId': resourceId,
          'beforeJson': jsonEncode(beforeData ?? const {}),
          'afterJson': jsonEncode(afterData ?? const {}),
          'metaJson': jsonEncode(meta),
        },
      );
    } on Object {
      await conn.execute(
        '''
        INSERT INTO audit_events
        (id, actor_user_id, actor_role, action, resource_type, resource_id, before_json, after_json, metadata_json, created_at)
        VALUES (UUID(), :actorUserId, :actorRole, :action, :resourceType, :resourceId, :beforeJson, :afterJson, :metaJson, NOW())
        ''',
        {
          'actorUserId': actorUserId,
          'actorRole': actorRole,
          'action': action,
          'resourceType': resourceType,
          'resourceId': resourceId,
          'beforeJson': jsonEncode(beforeData ?? const {}),
          'afterJson': jsonEncode(afterData ?? const {}),
          'metaJson': jsonEncode(meta),
        },
      );
    }
  }

  @override
  Future<List<Map<String, dynamic>>> listRecent({
    int limit = 100,
    String? schoolId,
    String? actorUserId,
    String? action,
    String? resourceType,
  }) async {
    final conn = await _db.connection();
    final clauses = <String>[];
    final params = <String, dynamic>{'lim': limit};
    if (schoolId != null && schoolId.isNotEmpty) {
      clauses.add(
        "(school_id = :schoolId OR JSON_UNQUOTE(JSON_EXTRACT(metadata_json, '\$.schoolId')) = :schoolId)",
      );
      params['schoolId'] = schoolId;
    }
    if (actorUserId != null && actorUserId.isNotEmpty) {
      clauses.add('actor_user_id = :actorUserId');
      params['actorUserId'] = actorUserId;
    }
    if (action != null && action.isNotEmpty) {
      clauses.add('action = :action');
      params['action'] = action;
    }
    if (resourceType != null && resourceType.isNotEmpty) {
      clauses.add('resource_type = :resourceType');
      params['resourceType'] = resourceType;
    }
    final where = clauses.isEmpty ? '' : 'WHERE ${clauses.join(' AND ')}';
    dynamic result;
    try {
      result = await conn.execute(
        '''
        SELECT id, actor_user_id, actor_role, school_id, action, resource_type, resource_id, before_json, after_json, metadata_json, created_at
        FROM audit_events
        $where
        ORDER BY created_at DESC
        LIMIT :lim
        ''',
        params,
      );
    } on Object {
      final jsonClauses = <String>[...clauses];
      if (schoolId != null && schoolId.isNotEmpty) {
        jsonClauses.removeWhere((c) => c.contains('school_id'));
        jsonClauses.add(
          "JSON_UNQUOTE(JSON_EXTRACT(metadata_json, '\$.schoolId')) = :schoolId",
        );
      }
      final fallbackWhere = jsonClauses.isEmpty ? '' : 'WHERE ${jsonClauses.join(' AND ')}';
      result = await conn.execute(
        '''
        SELECT id, actor_user_id, actor_role, action, resource_type, resource_id, before_json, after_json, metadata_json, created_at
        FROM audit_events
        $fallbackWhere
        ORDER BY created_at DESC
        LIMIT :lim
        ''',
        params,
      );
    }
    return result.rows.map<Map<String, dynamic>>((r) {
      final a = r.assoc();
      return {
        'id': a['id'] ?? '',
        'actorUserId': a['actor_user_id'] ?? '',
        'actorRole': a['actor_role'] ?? '',
        'schoolId': a['school_id'],
        'action': a['action'] ?? '',
        'resourceType': a['resource_type'] ?? '',
        'resourceId': a['resource_id'],
        'before': _decodeJsonMap(a['before_json']),
        'after': _decodeJsonMap(a['after_json']),
        'metadata': _decodeJsonMap(a['metadata_json']),
        'createdAt': a['created_at']?.toString() ?? '',
      };
    }).toList();
  }

  Map<String, dynamic> _decodeJsonMap(String? raw) {
    if (raw == null || raw.isEmpty) return {};
    try {
      return Map<String, dynamic>.from(jsonDecode(raw) as Map);
    } catch (_) {
      return {};
    }
  }
}
