import 'package:school_erp_server/src/database/mysql_database.dart';
import 'package:school_erp_server/src/workflows/workflow_engine.dart';
import 'package:school_erp_server/src/workflows/workflow_stage.dart';

abstract class WorkflowStateRepository {
  Future<Map<String, dynamic>> createRequest({
    required String requestId,
    required WorkflowType workflowType,
    required String studentId,
    required String requesterUserId,
    required WorkflowStage initialStage,
    String? schoolId,
  });

  Future<bool> exists(String requestId);

  Future<WorkflowStage?> currentStage({
    required String requestId,
    required WorkflowType workflowType,
  });

  Future<void> saveStage({
    required String requestId,
    required WorkflowType workflowType,
    required WorkflowStage stage,
    required String status,
  });

  Future<List<Map<String, dynamic>>> listRequests({
    String? stage,
    String? schoolId,
  });

  Future<List<Map<String, dynamic>>> listOpenForSchool(String schoolId);

  Future<Map<String, dynamic>?> getRequestById(String requestId);
}

class InMemoryWorkflowStateRepository implements WorkflowStateRepository {
  final Map<String, WorkflowStage> _currentStage = {};
  final Map<String, Map<String, dynamic>> _requests = {};

  @override
  Future<Map<String, dynamic>> createRequest({
    required String requestId,
    required WorkflowType workflowType,
    required String studentId,
    required String requesterUserId,
    required WorkflowStage initialStage,
    String? schoolId,
  }) async {
    _currentStage[requestId] = initialStage;
    final request = {
      'requestId': requestId,
      'workflowType': workflowType.name,
      'currentStage': initialStage.name,
      'status': 'PENDING',
      'studentId': studentId,
      'requesterUserId': requesterUserId,
      if (schoolId != null) 'schoolId': schoolId,
      'createdAt': DateTime.now().toIso8601String(),
      'updatedAt': DateTime.now().toIso8601String(),
    };
    _requests[requestId] = request;
    return request;
  }

  @override
  Future<bool> exists(String requestId) async => _currentStage.containsKey(requestId);

  @override
  Future<WorkflowStage?> currentStage({
    required String requestId,
    required WorkflowType workflowType,
  }) async {
    return _currentStage[requestId];
  }

  @override
  Future<void> saveStage({
    required String requestId,
    required WorkflowType workflowType,
    required WorkflowStage stage,
    required String status,
  }) async {
    _currentStage[requestId] = stage;
    final existing = _requests[requestId];
    if (existing != null) {
      existing['currentStage'] = stage.name;
      existing['status'] = status;
    }
  }

  @override
  Future<List<Map<String, dynamic>>> listRequests({String? stage, String? schoolId}) async {
    var items = _requests.values.toList();
    if (schoolId != null && schoolId.isNotEmpty) {
      items = items.where((r) => r['schoolId'] == schoolId).toList();
    }
    if (stage != null && stage.isNotEmpty) {
      items = items.where((r) => r['currentStage'] == stage).toList();
    }
    return items;
  }

  @override
  Future<List<Map<String, dynamic>>> listOpenForSchool(String schoolId) async {
    return _requests.values.where((r) {
      if (r['schoolId'] != schoolId) return false;
      final status = (r['status'] as String?) ?? 'PENDING';
      return status == 'PENDING' || status == 'IN_REVIEW';
    }).toList();
  }

  @override
  Future<Map<String, dynamic>?> getRequestById(String requestId) async {
    return _requests[requestId];
  }
}

class MysqlWorkflowStateRepository implements WorkflowStateRepository {
  MysqlWorkflowStateRepository(this._db);
  final MysqlDatabase _db;

  @override
  Future<Map<String, dynamic>> createRequest({
    required String requestId,
    required WorkflowType workflowType,
    required String studentId,
    required String requesterUserId,
    required WorkflowStage initialStage,
    String? schoolId,
  }) async {
    final conn = await _db.connection();
    await conn.execute(
      '''
      INSERT INTO workflow_requests
      (id, request_type, student_id, requester_user_id, current_stage, status, created_at, updated_at)
      VALUES (:id, :type, :studentId, :requesterUserId, :stage, 'PENDING', NOW(), NOW())
      ''',
      {
        'id': requestId,
        'type': _toRequestType(workflowType),
        'studentId': studentId,
        'requesterUserId': requesterUserId,
        'stage': initialStage.name,
      },
    );
    return {
      'requestId': requestId,
      'workflowType': workflowType.name,
      'currentStage': initialStage.name,
      'status': 'PENDING',
      'studentId': studentId,
      'requesterUserId': requesterUserId,
      if (schoolId != null) 'schoolId': schoolId,
    };
  }

  @override
  Future<bool> exists(String requestId) async {
    final conn = await _db.connection();
    final existing = await conn.execute(
      'SELECT id FROM workflow_requests WHERE id = :id LIMIT 1',
      {'id': requestId},
    );
    return existing.rows.isNotEmpty;
  }

  @override
  Future<WorkflowStage?> currentStage({
    required String requestId,
    required WorkflowType workflowType,
  }) async {
    final conn = await _db.connection();
    final existing = await conn.execute(
      'SELECT current_stage FROM workflow_requests WHERE id = :id LIMIT 1',
      {'id': requestId},
    );
    if (existing.rows.isNotEmpty) {
      final stageRaw = existing.rows.first.assoc()['current_stage'] ?? WorkflowStage.parentRequest.name;
      return WorkflowStage.values.firstWhere(
        (s) => s.name == stageRaw,
        orElse: () => WorkflowStage.parentRequest,
      );
    }
    return null;
  }

  @override
  Future<void> saveStage({
    required String requestId,
    required WorkflowType workflowType,
    required WorkflowStage stage,
    required String status,
  }) async {
    final conn = await _db.connection();
    await conn.execute(
      '''
      UPDATE workflow_requests
      SET current_stage = :stage, status = :status, updated_at = NOW()
      WHERE id = :id
      ''',
      {
        'id': requestId,
        'stage': stage.name,
        'status': status,
      },
    );
  }

  @override
  Future<List<Map<String, dynamic>>> listRequests({String? stage, String? schoolId}) async {
    final conn = await _db.connection();
    final hasStage = stage != null && stage.isNotEmpty;
    final hasSchool = schoolId != null && schoolId.isNotEmpty;
    final result = await conn.execute(
      '''
      SELECT w.id, w.request_type, w.student_id, w.requester_user_id, w.current_stage, w.status,
             w.created_at, w.updated_at, COALESCE(w.school_id, s.school_id) AS school_id
      FROM workflow_requests w
      LEFT JOIN students s ON s.id = w.student_id
      WHERE (:hasStage = 0 OR w.current_stage = :stage)
        AND (:hasSchool = 0 OR COALESCE(w.school_id, s.school_id) = :schoolId)
      ORDER BY w.updated_at DESC
      ''',
      {
        'hasStage': hasStage ? 1 : 0,
        'stage': stage ?? '',
        'hasSchool': hasSchool ? 1 : 0,
        'schoolId': schoolId ?? '',
      },
    );
    return result.rows
        .map(
          (r) => {
            'requestId': r.assoc()['id'] ?? '',
            'requestType': r.assoc()['request_type'] ?? '',
            'studentId': r.assoc()['student_id'] ?? '',
            'requesterUserId': r.assoc()['requester_user_id'] ?? '',
            'currentStage': r.assoc()['current_stage'] ?? '',
            'status': r.assoc()['status'] ?? '',
            'createdAt': r.assoc()['created_at'] ?? '',
            'updatedAt': r.assoc()['updated_at'] ?? '',
            'schoolId': r.assoc()['school_id'] ?? '',
          },
        )
        .toList();
  }

  @override
  Future<List<Map<String, dynamic>>> listOpenForSchool(String schoolId) async {
    final conn = await _db.connection();
    final result = await conn.execute(
      '''
      SELECT w.id, w.request_type, w.student_id, w.requester_user_id, w.current_stage, w.status, w.created_at, w.updated_at
      FROM workflow_requests w
      INNER JOIN students s ON s.id = w.student_id
      WHERE s.school_id = :schoolId AND w.status = 'PENDING'
      ORDER BY w.updated_at DESC
      ''',
      {'schoolId': schoolId},
    );
    return result.rows
        .map(
          (r) => {
            'requestId': r.assoc()['id'] ?? '',
            'requestType': r.assoc()['request_type'] ?? '',
            'studentId': r.assoc()['student_id'] ?? '',
            'requesterUserId': r.assoc()['requester_user_id'] ?? '',
            'currentStage': r.assoc()['current_stage'] ?? '',
            'status': r.assoc()['status'] ?? '',
            'createdAt': r.assoc()['created_at'] ?? '',
            'updatedAt': r.assoc()['updated_at'] ?? '',
            'schoolId': schoolId,
          },
        )
        .toList();
  }

  @override
  Future<Map<String, dynamic>?> getRequestById(String requestId) async {
    final conn = await _db.connection();
    final result = await conn.execute(
      '''
      SELECT w.id, w.request_type, w.student_id, w.requester_user_id, w.current_stage, w.status,
             w.created_at, w.updated_at, COALESCE(w.school_id, s.school_id) AS school_id
      FROM workflow_requests w
      LEFT JOIN students s ON s.id = w.student_id
      WHERE w.id = :id
      LIMIT 1
      ''',
      {'id': requestId},
    );
    if (result.rows.isEmpty) return null;
    final r = result.rows.first.assoc();
    return {
      'requestId': r['id'] ?? '',
      'requestType': r['request_type'] ?? '',
      'studentId': r['student_id'] ?? '',
      'requesterUserId': r['requester_user_id'] ?? '',
      'currentStage': r['current_stage'] ?? '',
      'status': r['status'] ?? '',
      'createdAt': r['created_at'] ?? '',
      'updatedAt': r['updated_at'] ?? '',
      'schoolId': r['school_id'] ?? '',
    };
  }

  String _toRequestType(WorkflowType type) {
    return switch (type) {
      WorkflowType.boarding => 'BOARDING',
      WorkflowType.medical => 'MEDICAL',
      WorkflowType.dayScholar => 'DAY_SCHOLAR',
      WorkflowType.leaveBoarding => 'LEAVE_BOARDING',
      WorkflowType.leaveBoardingMedical => 'LEAVE_BOARDING_MEDICAL',
      WorkflowType.leaveDayScholar => 'LEAVE_DAY_SCHOLAR',
      WorkflowType.leaveDayScholarMedical => 'LEAVE_DAY_SCHOLAR_MEDICAL',
      WorkflowType.staffLeave => 'STAFF_LEAVE',
    };
  }
}
