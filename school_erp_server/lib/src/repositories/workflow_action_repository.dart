import 'package:school_erp_server/src/database/mysql_database.dart';

abstract class WorkflowActionRepository {
  Future<Map<String, dynamic>> addAction({
    required String requestId,
    required String actorUserId,
    required String actorRole,
    required String actionType,
    required String notes,
  });

  Future<List<Map<String, dynamic>>> listActions({required String requestId});
}

class InMemoryWorkflowActionRepository implements WorkflowActionRepository {
  final List<Map<String, dynamic>> _actions = [];

  @override
  Future<Map<String, dynamic>> addAction({
    required String requestId,
    required String actorUserId,
    required String actorRole,
    required String actionType,
    required String notes,
  }) async {
    final action = <String, dynamic>{
      'id': 'wf-action-${_actions.length + 1}',
      'workflowRequestId': requestId,
      'actorUserId': actorUserId,
      'actorRole': actorRole,
      'actionType': actionType,
      'notes': notes,
      'createdAt': DateTime.now().toIso8601String(),
    };
    _actions.add(action);
    return action;
  }

  @override
  Future<List<Map<String, dynamic>>> listActions({required String requestId}) async {
    return _actions.where((a) => a['workflowRequestId'] == requestId).toList();
  }
}

class MysqlWorkflowActionRepository implements WorkflowActionRepository {
  MysqlWorkflowActionRepository(this._db);
  final MysqlDatabase _db;

  @override
  Future<Map<String, dynamic>> addAction({
    required String requestId,
    required String actorUserId,
    required String actorRole,
    required String actionType,
    required String notes,
  }) async {
    final conn = await _db.connection();
    await conn.execute(
      '''
      INSERT INTO workflow_actions (id, workflow_request_id, actor_user_id, actor_role, action_type, notes, created_at)
      VALUES (UUID(), :requestId, :actorUserId, :actorRole, :actionType, :notes, NOW())
      ''',
      {
        'requestId': requestId,
        'actorUserId': actorUserId,
        'actorRole': actorRole,
        'actionType': actionType,
        'notes': notes,
      },
    );
    final result = await conn.execute(
      '''
      SELECT id, workflow_request_id, actor_user_id, actor_role, action_type, notes, created_at
      FROM workflow_actions
      WHERE workflow_request_id = :requestId
      ORDER BY created_at DESC
      LIMIT 1
      ''',
      {'requestId': requestId},
    );
    final row = result.rows.first.assoc();
    return {
      'id': row['id'] ?? '',
      'workflowRequestId': row['workflow_request_id'] ?? '',
      'actorUserId': row['actor_user_id'] ?? '',
      'actorRole': row['actor_role'] ?? '',
      'actionType': row['action_type'] ?? '',
      'notes': row['notes'] ?? '',
      'createdAt': row['created_at'] ?? '',
    };
  }

  @override
  Future<List<Map<String, dynamic>>> listActions({required String requestId}) async {
    final conn = await _db.connection();
    final result = await conn.execute(
      '''
      SELECT id, workflow_request_id, actor_user_id, actor_role, action_type, notes, created_at
      FROM workflow_actions
      WHERE workflow_request_id = :requestId
      ORDER BY created_at DESC
      ''',
      {'requestId': requestId},
    );
    return result.rows
        .map(
          (r) => {
            'id': r.assoc()['id'] ?? '',
            'workflowRequestId': r.assoc()['workflow_request_id'] ?? '',
            'actorUserId': r.assoc()['actor_user_id'] ?? '',
            'actorRole': r.assoc()['actor_role'] ?? '',
            'actionType': r.assoc()['action_type'] ?? '',
            'notes': r.assoc()['notes'] ?? '',
            'createdAt': r.assoc()['created_at'] ?? '',
          },
        )
        .toList();
  }
}
