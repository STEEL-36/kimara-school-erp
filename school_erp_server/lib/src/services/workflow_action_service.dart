import 'package:school_erp_server/src/models/erp_role.dart';
import 'package:school_erp_server/src/repositories/workflow_action_repository.dart';
import 'package:school_erp_server/src/services/rbac_service.dart';
import 'package:school_erp_server/src/services/workflow_transition_service.dart';
import 'package:school_erp_server/src/tenant/tenant_context.dart';
import 'package:school_erp_server/src/workflows/workflow_engine.dart';
import 'package:school_erp_server/src/workflows/workflow_stage.dart';

class WorkflowActionService {
  WorkflowActionService(this._rbac, this._transitionService, this._actionRepository);
  final RbacService _rbac;
  final WorkflowTransitionService _transitionService;
  final WorkflowActionRepository _actionRepository;
  static const Map<String, int> _defaultSlaProfileHours = {
    'BOARDING': 72,
    'MEDICAL': 24,
    'DAY_SCHOLAR': 48,
  };

  Future<Map<String, dynamic>> createRequest({
    required String requestId,
    required WorkflowType workflowType,
    required String studentId,
    required String requesterUserId,
    String? schoolId,
  }) async {
    final alreadyExists = await _transitionService.exists(requestId);
    if (alreadyExists) return {'error': 'Workflow request already exists'};
    return _transitionService.createRequest(
      requestId: requestId,
      workflowType: workflowType,
      studentId: studentId,
      requesterUserId: requesterUserId,
      schoolId: schoolId,
    );
  }

  Future<Map<String, dynamic>> addAction({
    required String requestId,
    required String actorUserId,
    required ErpRole actorRole,
    required String actionType,
    required WorkflowType workflowType,
    Map<String, String>? escalationMatrix,
    String? notes,
    String? schoolId,
  }) async {
    final normalized = actionType.toUpperCase();
    final finalApprove = normalized == 'FINAL_APPROVE';
    final expectedStage = await _transitionService.currentStage(
      requestId: requestId,
      workflowType: workflowType,
    );
    if (expectedStage == null) {
      return {'error': 'Workflow request does not exist'};
    }
    final isParentSubmitting = actorRole == ErpRole.parent && expectedStage == WorkflowStage.parentRequest;
    if (!finalApprove && !isParentSubmitting && !_rbac.canReviewWorkflow(actorRole)) {
      return {'error': 'Role cannot review workflow'};
    }
    if (finalApprove && !_canFinalApproveAtStage(actorRole, expectedStage)) {
      return {'error': 'Role cannot final approve at this stage'};
    }
    if (!_canRoleHandleStage(actorRole, expectedStage)) {
      return {'error': 'Role cannot act at current stage', 'currentStage': expectedStage.name};
    }
    if (!_isActionAllowedForStage(expectedStage, normalized)) {
      return {
        'error': 'Action not allowed at current stage',
        'currentStage': expectedStage.name,
        'actionType': normalized,
      };
    }

    final action = await _actionRepository.addAction(
      requestId: requestId,
      actorUserId: actorUserId,
      actorRole: actorRole.name,
      actionType: normalized,
      notes: notes ?? '',
    );
    final transition = await _transitionService.advance(
      requestId: requestId,
      workflowType: workflowType,
      actionType: normalized,
      schoolId: schoolId,
    );
    final escalationTarget = _escalationTargetForStage(
      expectedStage: expectedStage,
      escalationMatrix: escalationMatrix,
      actionType: normalized,
    );
    return {
      ...action,
      ...transition,
      if (escalationTarget != null) 'escalationTargetRole': escalationTarget,
    };
  }

  Future<List<Map<String, dynamic>>> listActions({required String requestId}) {
    return _actionRepository.listActions(requestId: requestId);
  }

  Future<List<Map<String, dynamic>>> listRequests({
    required ErpRole actorRole,
    String? stage,
    String? schoolId,
  }) async {
    final requests = await _transitionService.listRequests(stage: stage, schoolId: schoolId);
    if (actorRole == ErpRole.administration || actorRole == ErpRole.superAdmin) {
      return requests;
    }
    if (actorRole == ErpRole.parent) {
      return requests;
    }
    return requests.where((r) {
      final currentStage = r['currentStage']?.toString() ?? '';
      final parsed = WorkflowStage.values.where((s) => s.name == currentStage);
      if (parsed.isEmpty) return false;
      return _canRoleHandleStage(actorRole, parsed.first);
    }).toList();
  }

  Future<WorkflowStage?> currentStage({
    required String requestId,
    required WorkflowType workflowType,
  }) => _transitionService.currentStage(requestId: requestId, workflowType: workflowType);

  Future<Map<String, dynamic>?> getRequest(String requestId) => _transitionService.getRequestById(requestId);

  /// Ensures the workflow belongs to the tenant school (and parent is the requester when applicable).
  Future<Map<String, dynamic>?> getRequestForTenant({
    required TenantContext tenant,
    required String requestId,
  }) async {
    if (requestId.isEmpty) return null;
    final request = await getRequest(requestId);
    if (request == null) return null;
    try {
      tenant.assertResourceSchool(request['schoolId'] as String?);
    } on TenantAccessDenied {
      return null;
    }
    if (tenant.activeRole == ErpRole.parent) {
      final requester = request['requesterUserId'] as String? ?? '';
      if (requester != tenant.userId) return null;
    }
    return request;
  }

  Future<Map<String, dynamic>> timeline({
    required String requestId,
  }) async {
    final request = await _transitionService.getRequestById(requestId);
    if (request == null) return {'error': 'Workflow request does not exist'};
    final actions = await _actionRepository.listActions(requestId: requestId);
    return {
      'request': request,
      'actions': actions,
    };
  }

  Future<Map<String, dynamic>> analytics({
    required ErpRole actorRole,
  }) async {
    final requests = await listRequests(actorRole: actorRole);
    final total = requests.length;
    final approved = requests.where((r) => (r['status'] ?? '') == 'APPROVED').length;
    final rejected = requests.where((r) => (r['status'] ?? '') == 'REJECTED').length;
    final pending = requests.where((r) => (r['status'] ?? '') == 'PENDING').length;

    final stageCounts = <String, int>{};
    int actionCount = 0;
    for (final req in requests) {
      final stage = (req['currentStage'] ?? 'unknown').toString();
      stageCounts[stage] = (stageCounts[stage] ?? 0) + 1;
      final requestId = (req['requestId'] ?? '').toString();
      if (requestId.isEmpty) continue;
      final actions = await _actionRepository.listActions(requestId: requestId);
      actionCount += actions.length;
    }

    final avgActionsPerRequest = total == 0 ? 0.0 : actionCount / total;
    final rejectionRate = total == 0 ? 0.0 : rejected / total;
    final approvalRate = total == 0 ? 0.0 : approved / total;

    return {
      'totals': {
        'requests': total,
        'pending': pending,
        'approved': approved,
        'rejected': rejected,
      },
      'rates': {
        'approvalRate': approvalRate,
        'rejectionRate': rejectionRate,
      },
      'operational': {
        'avgActionsPerRequest': avgActionsPerRequest,
      },
      'stageFunnel': stageCounts.entries
          .map((e) => {'stage': e.key, 'count': e.value})
          .toList(),
    };
  }

  Future<Map<String, dynamic>> analyticsTrends({
    required ErpRole actorRole,
    int days = 7,
    int slaHours = 48,
    Map<String, int>? slaProfileHours,
  }) async {
    final profile = slaProfileHours ?? _defaultSlaProfileHours;
    final requests = await listRequests(actorRole: actorRole);
    final now = DateTime.now().toUtc();
    final cutoff = now.subtract(Duration(days: days - 1));
    final daily = <String, int>{};
    for (var i = 0; i < days; i++) {
      final day = cutoff.add(Duration(days: i));
      daily[_dayKey(day)] = 0;
    }

    int slaBreaches = 0;
    final breachByType = <String, int>{
      for (final e in profile.entries) e.key: 0,
    };
    for (final req in requests) {
      final createdAt = _parseDate(req['createdAt']?.toString());
      if (createdAt != null) {
        final key = _dayKey(createdAt.toUtc());
        if (daily.containsKey(key)) {
          daily[key] = (daily[key] ?? 0) + 1;
        }
      }
      final status = (req['status'] ?? '').toString();
      final updatedAt = _parseDate(req['updatedAt']?.toString());
      final requestType = _requestTypeOf(req);
      final typeSla = profile[requestType] ?? slaHours;
      if (status == 'PENDING' && updatedAt != null) {
        if (now.difference(updatedAt.toUtc()).inHours >= typeSla) {
          slaBreaches++;
          breachByType[requestType] = (breachByType[requestType] ?? 0) + 1;
        }
      }
    }

    return {
      'windowDays': days,
      'slaHours': slaHours,
      'slaProfileHours': profile,
      'slaBreaches': slaBreaches,
      'slaBreachesByType': breachByType,
      'dailyRequests': daily.entries
          .map((e) => {'day': e.key, 'count': e.value})
          .toList(),
    };
  }

  Future<Map<String, dynamic>> scanTimeoutEscalations({
    required ErpRole actorRole,
    required Map<String, int> stageTimeouts,
    required Map<String, String> escalationMatrix,
  }) async {
    if (!(actorRole == ErpRole.administration || actorRole == ErpRole.superAdmin)) {
      return {'error': 'Admin role required'};
    }
    final requests = await listRequests(actorRole: actorRole);
    final now = DateTime.now().toUtc();
    final escalations = <Map<String, dynamic>>[];

    for (final req in requests) {
      final status = (req['status'] ?? '').toString();
      if (status != 'PENDING') continue;
      final stage = (req['currentStage'] ?? '').toString();
      if (stage.isEmpty) continue;
      final updatedAt = _parseDate(req['updatedAt']?.toString());
      if (updatedAt == null) continue;
      final timeout = stageTimeouts[stage];
      if (timeout == null || timeout <= 0) continue;
      final ageHours = now.difference(updatedAt.toUtc()).inHours;
      if (ageHours < timeout) continue;
      final targetRole = escalationMatrix[stage];
      if (targetRole == null || targetRole.isEmpty) continue;
      escalations.add({
        'requestId': req['requestId'] ?? '',
        'currentStage': stage,
        'ageHours': ageHours,
        'timeoutHours': timeout,
        'escalationTargetRole': targetRole,
        'status': status,
      });
    }

    return {
      'count': escalations.length,
      'items': escalations,
    };
  }

  DateTime? _parseDate(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    return DateTime.tryParse(raw);
  }

  String _dayKey(DateTime dt) {
    String two(int v) => v.toString().padLeft(2, '0');
    return '${dt.year}-${two(dt.month)}-${two(dt.day)}';
  }

  String _requestTypeOf(Map<String, dynamic> req) {
    final raw = (req['requestType'] ?? req['workflowType'] ?? 'DAY_SCHOLAR').toString().toUpperCase();
    if (raw == 'BOARDING' || raw == 'MEDICAL' || raw == 'DAY_SCHOLAR') return raw;
    if (raw == 'DAYSCHOLAR') return 'DAY_SCHOLAR';
    return 'DAY_SCHOLAR';
  }

  bool _canRoleHandleStage(ErpRole role, WorkflowStage stage) {
    return switch (stage) {
      WorkflowStage.parentRequest => role == ErpRole.parent,
      WorkflowStage.teacherReview => {ErpRole.teacher, ErpRole.classTeacher}.contains(role),
      WorkflowStage.classTeacherReview => role == ErpRole.classTeacher,
      WorkflowStage.academicMasterReview => role == ErpRole.academicMaster,
      WorkflowStage.boardingGuardianReview => role == ErpRole.boardingGuardian || role == ErpRole.headBoarding,
      WorkflowStage.healthReview => {
          ErpRole.healthOfficer,
          ErpRole.schoolDoctor,
          ErpRole.schoolNurse,
        }.contains(role),
      WorkflowStage.headmasterApproval => role == ErpRole.headmaster || role == ErpRole.administration || role == ErpRole.superAdmin,
      WorkflowStage.administrationApproval => role == ErpRole.administration || role == ErpRole.superAdmin,
      WorkflowStage.securityClearance => {
          ErpRole.securityOfficer,
          ErpRole.securityGuard,
          ErpRole.headSecurity,
        }.contains(role),
      WorkflowStage.completed || WorkflowStage.rejected => false,
    };
  }

  bool _canFinalApproveAtStage(ErpRole role, WorkflowStage stage) {
    return switch (stage) {
      WorkflowStage.headmasterApproval => {
          ErpRole.headmaster,
          ErpRole.administration,
          ErpRole.superAdmin,
        }.contains(role),
      WorkflowStage.administrationApproval => role == ErpRole.administration || role == ErpRole.superAdmin,
      _ => _rbac.canFinalApprove(role),
    };
  }

  bool _isActionAllowedForStage(WorkflowStage stage, String actionType) {
    final allowed = switch (stage) {
      WorkflowStage.parentRequest => {'REVIEW'},
      WorkflowStage.teacherReview => {'REVIEW', 'RECOMMEND', 'ESCALATE', 'REJECT'},
      WorkflowStage.classTeacherReview => {'REVIEW', 'RECOMMEND', 'ESCALATE', 'REJECT'},
      WorkflowStage.academicMasterReview => {'REVIEW', 'RECOMMEND', 'ESCALATE', 'REJECT'},
      WorkflowStage.boardingGuardianReview => {'REVIEW', 'RECOMMEND', 'ESCALATE', 'REJECT'},
      WorkflowStage.healthReview => {'REVIEW', 'RECOMMEND', 'ESCALATE', 'REJECT', 'FINAL_APPROVE'},
      WorkflowStage.headmasterApproval => {'FINAL_APPROVE', 'REJECT'},
      WorkflowStage.administrationApproval => {'FINAL_APPROVE', 'REJECT'},
      WorkflowStage.securityClearance => {'REVIEW', 'REJECT'},
      WorkflowStage.completed || WorkflowStage.rejected => <String>{},
    };
    return allowed.contains(actionType);
  }

  String? _escalationTargetForStage({
    required WorkflowStage expectedStage,
    required Map<String, String>? escalationMatrix,
    required String actionType,
  }) {
    if (actionType != 'ESCALATE') return null;
    if (escalationMatrix == null) return null;
    return escalationMatrix[expectedStage.name];
  }
}
