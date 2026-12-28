import 'dart:convert';

import 'package:school_erp_server/src/database/mysql_database.dart';

abstract class EscalationEventRepository {
  Future<void> record({
    required String requestId,
    required String fromStage,
    required String toRole,
    required String reason,
    required Map<String, dynamic> metadata,
  });

  Future<List<Map<String, dynamic>>> listRecent({int limit = 50});
}

class InMemoryEscalationEventRepository implements EscalationEventRepository {
  final List<Map<String, dynamic>> _events = [];

  @override
  Future<void> record({
    required String requestId,
    required String fromStage,
    required String toRole,
    required String reason,
    required Map<String, dynamic> metadata,
  }) async {
    _events.insert(0, {
      'id': 'esc-${_events.length + 1}',
      'workflowRequestId': requestId,
      'fromStage': fromStage,
      'toRole': toRole,
      'reason': reason,
      'metadata': metadata,
      'createdAt': DateTime.now().toIso8601String(),
    });
  }

  @override
  Future<List<Map<String, dynamic>>> listRecent({int limit = 50}) async {
    return _events.take(limit).toList();
  }
}

class MysqlEscalationEventRepository implements EscalationEventRepository {
  MysqlEscalationEventRepository(this._db);
  final MysqlDatabase _db;

  @override
  Future<void> record({
    required String requestId,
    required String fromStage,
    required String toRole,
    required String reason,
    required Map<String, dynamic> metadata,
  }) async {
    final conn = await _db.connection();
    await conn.execute(
      '''
      INSERT INTO escalation_events
      (id, workflow_request_id, from_stage, to_role, reason, metadata_json, created_at)
      VALUES (UUID(), :requestId, :fromStage, :toRole, :reason, :meta, NOW())
      ''',
      {
        'requestId': requestId,
        'fromStage': fromStage,
        'toRole': toRole,
        'reason': reason,
        'meta': jsonEncode(metadata),
      },
    );
  }

  @override
  Future<List<Map<String, dynamic>>> listRecent({int limit = 50}) async {
    final conn = await _db.connection();
    final result = await conn.execute(
      '''
      SELECT id, workflow_request_id, from_stage, to_role, reason, metadata_json, created_at
      FROM escalation_events
      ORDER BY created_at DESC
      LIMIT :lim
      ''',
      {'lim': limit},
    );
    return result.rows.map((r) {
      final a = r.assoc();
      return {
        'id': a['id'] ?? '',
        'workflowRequestId': a['workflow_request_id'] ?? '',
        'fromStage': a['from_stage'] ?? '',
        'toRole': a['to_role'] ?? '',
        'reason': a['reason'] ?? '',
        'metadata': _decodeJsonMap(a['metadata_json']),
        'createdAt': a['created_at'] ?? '',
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
