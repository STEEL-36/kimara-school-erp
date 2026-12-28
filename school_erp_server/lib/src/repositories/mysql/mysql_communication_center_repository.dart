import 'dart:convert';

import 'package:school_erp_server/src/database/mysql_database.dart';
import 'package:school_erp_server/src/models/communication_item.dart';
import 'package:school_erp_server/src/repositories/communication_center_repository.dart';

class MysqlCommunicationCenterRepository implements CommunicationCenterRepository {
  MysqlCommunicationCenterRepository(this._db);
  final MysqlDatabase _db;

  @override
  Future<List<CommunicationItem>> listStored({String? schoolId, String? category}) async {
    final conn = await _db.connection();
    var sql = 'SELECT * FROM communication_items WHERE 1=1';
    final params = <String, dynamic>{};
    if (schoolId != null && schoolId.isNotEmpty) {
      sql += ' AND school_id = :schoolId';
      params['schoolId'] = schoolId;
    }
    if (category != null) {
      sql += ' AND category = :category';
      params['category'] = category;
    }
    sql += ' ORDER BY created_at DESC';
    final result = await conn.execute(sql, params);
    return result.rows.map((row) => _itemFromRow(row.assoc())).toList();
  }

  @override
  Future<CommunicationItem> save(CommunicationItem item) async {
    final conn = await _db.connection();
    await conn.execute(
      '''
      INSERT INTO communication_items (
        id, school_id, category, source_module, title, body, priority, status,
        action_route, action_type, resource_id, resource_type, target_roles, target_user_id, metadata, created_at
      ) VALUES (
        :id, :schoolId, :category, :source, :title, :body, :priority, :status,
        :route, :actionType, :resourceId, :resourceType, :roles, :userId, :meta, :created
      )
      ON DUPLICATE KEY UPDATE title = VALUES(title), body = VALUES(body), status = VALUES(status)
      ''',
      {
        'id': item.id,
        'schoolId': item.schoolId,
        'category': item.category,
        'source': item.sourceModule,
        'title': item.title,
        'body': item.body,
        'priority': item.priority,
        'status': item.status,
        'route': item.actionRoute,
        'actionType': item.actionType,
        'resourceId': item.resourceId,
        'resourceType': item.resourceType,
        'roles': jsonEncode(item.targetRoles),
        'userId': item.targetUserId,
        'meta': jsonEncode(item.metadata),
        'created': item.createdAt ?? DateTime.now().toUtc().toIso8601String(),
      },
    );
    return item;
  }

  @override
  Future<CommunicationItem?> getById(String id) async {
    final conn = await _db.connection();
    final result = await conn.execute('SELECT * FROM communication_items WHERE id = :id', {'id': id});
    if (result.rows.isEmpty) return null;
    return _itemFromRow(result.rows.first.assoc());
  }

  @override
  Future<void> markRead(String userId, String itemId) async {
    final conn = await _db.connection();
    await conn.execute(
      '''
      INSERT INTO communication_read_state (user_id, item_id, read_at)
      VALUES (:userId, :itemId, NOW())
      ON DUPLICATE KEY UPDATE read_at = NOW()
      ''',
      {'userId': userId, 'itemId': itemId},
    );
  }

  @override
  Future<bool> isRead(String userId, String itemId) async {
    final conn = await _db.connection();
    final result = await conn.execute(
      'SELECT 1 FROM communication_read_state WHERE user_id = :userId AND item_id = :itemId',
      {'userId': userId, 'itemId': itemId},
    );
    return result.rows.isNotEmpty;
  }

  @override
  Future<void> acknowledge(String userId, String itemId) async {
    final conn = await _db.connection();
    await conn.execute(
      '''
      INSERT INTO communication_read_state (user_id, item_id, read_at, acknowledged_at)
      VALUES (:userId, :itemId, NOW(), NOW())
      ON DUPLICATE KEY UPDATE acknowledged_at = NOW()
      ''',
      {'userId': userId, 'itemId': itemId},
    );
  }

  @override
  Future<bool> isAcknowledged(String userId, String itemId) async {
    final conn = await _db.connection();
    final result = await conn.execute(
      'SELECT acknowledged_at FROM communication_read_state WHERE user_id = :userId AND item_id = :itemId',
      {'userId': userId, 'itemId': itemId},
    );
    if (result.rows.isEmpty) return false;
    return result.rows.first.assoc()['acknowledged_at'] != null;
  }

  @override
  Future<void> recordAudit({
    required String schoolId,
    required String actorUserId,
    required String actorRole,
    required String action,
    required String detail,
    Map<String, dynamic>? metadata,
  }) async {
    final conn = await _db.connection();
    await conn.execute(
      '''
      INSERT INTO communication_center_audit (id, school_id, actor_user_id, actor_role, action, detail, metadata_json, created_at)
      VALUES (UUID(), :schoolId, :userId, :role, :action, :detail, :meta, NOW())
      ''',
      {
        'schoolId': schoolId,
        'userId': actorUserId,
        'role': actorRole,
        'action': action,
        'detail': detail,
        'meta': metadata == null ? null : jsonEncode(metadata),
      },
    );
  }

  @override
  Future<List<Map<String, dynamic>>> listAudit({String? schoolId, int limit = 100}) async {
    final conn = await _db.connection();
    final result = await conn.execute(
      '''
      SELECT * FROM communication_center_audit
      WHERE (:schoolId IS NULL OR school_id = :schoolId)
      ORDER BY created_at DESC LIMIT :limit
      ''',
      {'schoolId': schoolId, 'limit': limit},
    );
    return result.rows.map((r) => r.assoc()).toList();
  }

  CommunicationItem _itemFromRow(Map<String, dynamic> d) {
    List<String> roles = const [];
    if (d['target_roles'] != null) {
      final decoded = jsonDecode(d['target_roles'].toString());
      if (decoded is List) roles = decoded.map((e) => e.toString()).toList();
    }
    Map<String, dynamic> meta = const {};
    if (d['metadata'] != null) {
      meta = Map<String, dynamic>.from(jsonDecode(d['metadata'].toString()) as Map);
    }
    return CommunicationItem(
      id: d['id'] ?? '',
      schoolId: d['school_id'] ?? '',
      category: d['category'] ?? '',
      sourceModule: d['source_module'] ?? '',
      title: d['title'] ?? '',
      body: d['body'] ?? '',
      priority: d['priority'] ?? 'MEDIUM',
      status: d['status'] ?? 'UNREAD',
      actionRoute: d['action_route']?.toString(),
      actionType: d['action_type']?.toString(),
      resourceId: d['resource_id']?.toString(),
      resourceType: d['resource_type']?.toString(),
      targetRoles: roles,
      targetUserId: d['target_user_id']?.toString(),
      createdAt: d['created_at']?.toString(),
      metadata: meta,
    );
  }
}
