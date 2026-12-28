import 'package:school_erp_server/src/repositories/workflow_state_repository.dart';
import 'package:school_erp_server/src/services/school_setup_service.dart';
import 'package:school_erp_server/src/workflows/workflow_engine.dart';
import 'package:school_erp_server/src/workflows/workflow_stage.dart';

class WorkflowTransitionService {
  WorkflowTransitionService(this._repository, {SchoolRuntimeService? runtimeService})
      : _runtimeService = runtimeService;

  final WorkflowStateRepository _repository;
  final SchoolRuntimeService? _runtimeService;

  static const defaultSchoolId = 'sch-1';

  Future<List<WorkflowStage>> _route(String? schoolId, WorkflowType workflowType) async {
    final runtime = _runtimeService;
    if (runtime != null) {
      final configured = await runtime.resolveWorkflowStages(
        schoolId: schoolId ?? defaultSchoolId,
        workflowType: workflowType,
      );
      if (configured.isNotEmpty) return configured;
    }
    return WorkflowEngine().stagesForType(workflowType);
  }

  Future<String?> _schoolIdForRequest(String requestId) async {
    final request = await _repository.getRequestById(requestId);
    final raw = request?['schoolId'] as String?;
    if (raw != null && raw.isNotEmpty) return raw;
    return defaultSchoolId;
  }

  Future<Map<String, dynamic>> createRequest({
    required String requestId,
    required WorkflowType workflowType,
    required String studentId,
    required String requesterUserId,
    String? schoolId,
  }) async {
    final route = await _route(schoolId, workflowType);
    final initial = route.first;
    return _repository.createRequest(
      requestId: requestId,
      workflowType: workflowType,
      studentId: studentId,
      requesterUserId: requesterUserId,
      initialStage: initial,
      schoolId: schoolId ?? defaultSchoolId,
    );
  }

  Future<bool> exists(String requestId) => _repository.exists(requestId);

  Future<List<Map<String, dynamic>>> listRequests({String? stage, String? schoolId}) {
    return _repository.listRequests(stage: stage, schoolId: schoolId);
  }

  Future<Map<String, dynamic>?> getRequestById(String requestId) {
    return _repository.getRequestById(requestId);
  }

  Future<WorkflowStage?> currentStage({
    required String requestId,
    required WorkflowType workflowType,
  }) {
    return _repository.currentStage(
      requestId: requestId,
      workflowType: workflowType,
    );
  }

  Future<Map<String, dynamic>> advance({
    required String requestId,
    required WorkflowType workflowType,
    required String actionType,
    String? schoolId,
  }) async {
    final resolvedSchoolId = schoolId ?? await _schoolIdForRequest(requestId);
    final route = await _route(resolvedSchoolId, workflowType);
    final existing = await currentStage(requestId: requestId, workflowType: workflowType);
    if (existing == null) {
      return {'error': 'Workflow request does not exist'};
    }
    if (existing == WorkflowStage.completed || existing == WorkflowStage.rejected) {
      return {
        'error': 'Workflow already closed',
        'currentStage': existing.name,
      };
    }

    final normalized = actionType.toUpperCase();
    if (normalized == 'REJECT') {
      await _repository.saveStage(
        requestId: requestId,
        workflowType: workflowType,
        stage: WorkflowStage.rejected,
        status: 'REJECTED',
      );
      return {'currentStage': WorkflowStage.rejected.name, 'status': 'REJECTED'};
    }

    final index = route.indexOf(existing);
    final next = (index >= 0 && index + 1 < route.length) ? route[index + 1] : WorkflowStage.completed;
    final status = next == WorkflowStage.completed ? 'APPROVED' : 'PENDING';
    await _repository.saveStage(
      requestId: requestId,
      workflowType: workflowType,
      stage: next,
      status: status,
    );
    return {
      'currentStage': next.name,
      'status': status,
    };
  }
}
