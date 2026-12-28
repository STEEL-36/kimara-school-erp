import 'package:school_erp_server/src/automation/automation_engine.dart';
import 'package:school_erp_server/src/automation/automation_event_bus.dart';
import 'package:school_erp_server/src/models/automation_models.dart';
import 'package:school_erp_server/src/models/communication_item.dart';
import 'package:school_erp_server/src/models/erp_role.dart';
import 'package:school_erp_server/src/repositories/automation_repository.dart';
import 'package:school_erp_server/src/repositories/communication_center_repository.dart';
import 'package:school_erp_server/src/services/automation_permissions.dart';
import 'package:school_erp_server/src/services/message_delivery_service.dart';
import 'package:school_erp_server/src/services/rbac_service.dart';
import 'package:school_erp_server/src/services/workflow_action_service.dart';
import 'package:school_erp_server/src/workflows/workflow_engine.dart';

class AutomationService {
  AutomationService(
    this._repo,
    this._communication,
    this._workflow,
    RbacService rbac, {
    AutomationEngine? engine,
    AutomationPermissions? permissions,
  })  : _engine = engine ?? AutomationEngine(),
        _permissions = permissions ?? AutomationPermissions(rbac);

  final AutomationRepository _repo;
  final CommunicationCenterRepository _communication;
  final WorkflowActionService _workflow;
  final AutomationEngine _engine;
  final AutomationPermissions _permissions;
  MessageDeliveryService? _messageDelivery;

  void bindMessageDelivery(MessageDeliveryService? service) => _messageDelivery = service;

  void registerEventBus() {
    AutomationEventBus.register(
      ({required schoolId, required trigger, context = const {}}) =>
          processEvent(schoolId: schoolId, trigger: trigger, context: context),
    );
  }

  Map<String, dynamic> permissionsFor(ErpRole role) => _permissions.forRole(role);

  Future<Map<String, dynamic>> dashboard(String schoolId) async {
    final rules = await _repo.listRules(schoolId);
    final logs = await _repo.listExecutionLogs(schoolId, limit: 200);
    final active = rules.where((r) => r.enabled).length;
    final failed = logs.where((l) => l.status == 'FAILED').length;
    final recent = logs.take(20).map((l) => l.toJson()).toList();
    final success = logs.where((l) => l.status == 'SUCCESS').length;
    final total = logs.length;

    return {
      'activeRules': active,
      'totalRules': rules.length,
      'failedExecutions': failed,
      'recentExecutions': recent,
      'executionStatistics': {
        'total': total,
        'success': success,
        'failed': failed,
        'successRate': total == 0 ? 100.0 : (success / total * 100),
      },
    };
  }

  Future<Map<String, dynamic>> catalog() async => {
        'triggers': AutomationCatalog.triggers,
        'conditionFields': AutomationCatalog.conditionFields,
        'operators': AutomationCatalog.operators,
        'actionTypes': AutomationCatalog.actionTypes,
        'scheduleTypes': AutomationCatalog.scheduleTypes,
        'modules': [
          'admissions',
          'academics',
          'timetable',
          'attendance',
          'exams',
          'finance',
          'hr',
          'payroll',
          'boarding',
          'security',
          'health',
          'transport',
          'inventory',
          'procurement',
          'communication',
          'workflow',
        ],
      };

  Future<List<Map<String, dynamic>>> listRules(String schoolId, {bool? enabled}) async {
    final rules = await _repo.listRules(schoolId, enabled: enabled);
    return rules.map((r) => r.toJson()).toList();
  }

  Future<Map<String, dynamic>> getRule(String id) async {
    final rule = await _repo.getRule(id);
    if (rule == null) throw StateError('Rule not found');
    return rule.toJson();
  }

  Future<Map<String, dynamic>> createRule({
    required String schoolId,
    required Map<String, dynamic> body,
    required String actorUserId,
    required String actorRole,
  }) async {
    final rule = AutomationRule(
      id: body['id'] as String? ?? 'rule-${DateTime.now().millisecondsSinceEpoch}',
      schoolId: schoolId,
      name: body['name'] as String? ?? 'Untitled rule',
      description: body['description'] as String? ?? '',
      trigger: AutomationTrigger.fromRaw(body['trigger'] as String?),
      scheduleType: RuleScheduleType.fromRaw(body['scheduleType'] as String?),
      conditions: (body['conditions'] as List? ?? [])
          .map((e) => RuleCondition.fromJson((e as Map).cast<String, dynamic>()))
          .toList(),
      actions: (body['actions'] as List? ?? [])
          .map((e) => RuleAction.fromJson((e as Map).cast<String, dynamic>()))
          .toList(),
      enabled: body['enabled'] as bool? ?? true,
      priority: (body['priority'] as num?)?.toInt() ?? 100,
      moduleScope: body['moduleScope'] as String? ?? 'all',
      createdByUserId: actorUserId,
      createdByRole: actorRole,
      createdAt: DateTime.now().toUtc().toIso8601String(),
    );
    await _repo.saveRule(rule);
    await _repo.recordAudit(
      schoolId: schoolId,
      actorUserId: actorUserId,
      actorRole: actorRole,
      action: 'CREATE_RULE',
      detail: rule.name,
      metadata: {'ruleId': rule.id},
    );
    return rule.toJson();
  }

  Future<Map<String, dynamic>> updateRule({
    required String id,
    required Map<String, dynamic> body,
    required String actorUserId,
    required String actorRole,
    required String schoolId,
  }) async {
    final existing = await _repo.getRule(id);
    if (existing == null) throw StateError('Rule not found');

    final updated = existing.copyWith(
      name: body['name'] as String?,
      description: body['description'] as String?,
      trigger: body['trigger'] != null ? AutomationTrigger.fromRaw(body['trigger'] as String?) : null,
      scheduleType: body['scheduleType'] != null ? RuleScheduleType.fromRaw(body['scheduleType'] as String?) : null,
      conditions: body['conditions'] != null
          ? (body['conditions'] as List).map((e) => RuleCondition.fromJson((e as Map).cast<String, dynamic>())).toList()
          : null,
      actions: body['actions'] != null
          ? (body['actions'] as List).map((e) => RuleAction.fromJson((e as Map).cast<String, dynamic>())).toList()
          : null,
      enabled: body['enabled'] as bool?,
      priority: (body['priority'] as num?)?.toInt(),
      moduleScope: body['moduleScope'] as String?,
      updatedAt: DateTime.now().toUtc().toIso8601String(),
      updatedByUserId: actorUserId,
      updatedByRole: actorRole,
    );
    await _repo.saveRule(updated);
    await _repo.recordAudit(
      schoolId: schoolId,
      actorUserId: actorUserId,
      actorRole: actorRole,
      action: 'UPDATE_RULE',
      detail: updated.name,
      metadata: {'ruleId': id},
    );
    return updated.toJson();
  }

  Future<void> deleteRule(String id, {required String actorUserId, required String actorRole, required String schoolId}) async {
    final rule = await _repo.getRule(id);
    await _repo.deleteRule(id);
    await _repo.recordAudit(
      schoolId: schoolId,
      actorUserId: actorUserId,
      actorRole: actorRole,
      action: 'DELETE_RULE',
      detail: rule?.name ?? id,
      metadata: {'ruleId': id},
    );
  }

  Future<List<Map<String, dynamic>>> processEvent({
    required String schoolId,
    required AutomationTrigger trigger,
    required Map<String, dynamic> context,
  }) async {
    final rules = await _repo.listRules(schoolId, enabled: true, trigger: trigger);
    final realtime = rules.where((r) => r.scheduleType == RuleScheduleType.realtime).toList();
    final results = <Map<String, dynamic>>[];
    for (final rule in realtime) {
      results.add(await _executeRule(rule: rule, context: context, triggerSource: 'EVENT'));
    }
    return results;
  }

  Future<List<Map<String, dynamic>>> runScheduledJobs({
    required String schoolId,
    required RuleScheduleType scheduleType,
    Map<String, dynamic> context = const {},
  }) async {
    final rules = await _repo.listRules(schoolId, enabled: true);
    final scheduled = rules.where((r) => r.scheduleType == scheduleType).toList();
    final results = <Map<String, dynamic>>[];
    for (final rule in scheduled) {
      results.add(await _executeRule(
        rule: rule,
        context: {...context, 'scheduleType': scheduleType.wire},
        triggerSource: 'SCHEDULER',
      ));
    }
    return results;
  }

  Future<Map<String, dynamic>> executeRuleManually({
    required String ruleId,
    required String schoolId,
    Map<String, dynamic> context = const {},
    required String actorUserId,
    required String actorRole,
  }) async {
    final rule = await _repo.getRule(ruleId);
    if (rule == null) throw StateError('Rule not found');
    await _repo.recordAudit(
      schoolId: schoolId,
      actorUserId: actorUserId,
      actorRole: actorRole,
      action: 'MANUAL_EXECUTE',
      detail: rule.name,
      metadata: {'ruleId': ruleId},
    );
    return _executeRule(rule: rule, context: context, triggerSource: 'MANUAL');
  }

  Future<Map<String, dynamic>> _executeRule({
    required AutomationRule rule,
    required Map<String, dynamic> context,
    required String triggerSource,
  }) async {
    final sw = Stopwatch()..start();
    final logId = 'exec-${DateTime.now().millisecondsSinceEpoch}';

    try {
      if (!_engine.evaluateConditions(rule.conditions, context)) {
        final log = RuleExecutionLog(
          id: logId,
          schoolId: rule.schoolId,
          ruleId: rule.id,
          ruleName: rule.name,
          trigger: rule.trigger.wire,
          scheduleType: rule.scheduleType.wire,
          status: 'SKIPPED',
          executedAt: DateTime.now().toUtc().toIso8601String(),
          executionResult: {'reason': 'Conditions not met'},
          context: context,
          durationMs: sw.elapsedMilliseconds,
        );
        await _repo.saveExecutionLog(log);
        return log.toJson();
      }

      final actionResults = <Map<String, dynamic>>[];
      final sorted = [...rule.actions]..sort((a, b) => a.order.compareTo(b.order));
      for (final action in sorted) {
        actionResults.add(await _executeAction(rule: rule, action: action, context: context));
      }

      final updated = rule.copyWith(
        lastExecutedAt: DateTime.now().toUtc().toIso8601String(),
        executionCount: rule.executionCount + 1,
      );
      await _repo.saveRule(updated);

      final log = RuleExecutionLog(
        id: logId,
        schoolId: rule.schoolId,
        ruleId: rule.id,
        ruleName: rule.name,
        trigger: rule.trigger.wire,
        scheduleType: rule.scheduleType.wire,
        status: 'SUCCESS',
        executedAt: DateTime.now().toUtc().toIso8601String(),
        executionResult: {'triggerSource': triggerSource, 'actionsRun': actionResults.length},
        context: context,
        actionResults: actionResults,
        durationMs: sw.elapsedMilliseconds,
      );
      await _repo.saveExecutionLog(log);
      return log.toJson();
    } catch (e) {
      final updated = rule.copyWith(
        failureCount: rule.failureCount + 1,
        lastExecutedAt: DateTime.now().toUtc().toIso8601String(),
      );
      await _repo.saveRule(updated);

      final log = RuleExecutionLog(
        id: logId,
        schoolId: rule.schoolId,
        ruleId: rule.id,
        ruleName: rule.name,
        trigger: rule.trigger.wire,
        scheduleType: rule.scheduleType.wire,
        status: 'FAILED',
        executedAt: DateTime.now().toUtc().toIso8601String(),
        failureReason: '$e',
        context: context,
        durationMs: sw.elapsedMilliseconds,
      );
      await _repo.saveExecutionLog(log);
      return log.toJson();
    }
  }

  Future<Map<String, dynamic>> _executeAction({
    required AutomationRule rule,
    required RuleAction action,
    required Map<String, dynamic> context,
  }) async {
    final params = action.params;
    switch (action.type) {
      case RuleActionType.sendNotification:
        final title = params['title'] as String? ?? rule.name;
        final body = params['body'] as String? ?? rule.description;
        final roles = (params['targetRoles'] as List?)?.map((e) => '$e').toList() ?? ['administration'];
        final item = CommunicationItem(
          id: 'auto-${DateTime.now().millisecondsSinceEpoch}',
          schoolId: rule.schoolId,
          category: 'notification',
          sourceModule: 'automation',
          title: title,
          body: body,
          priority: params['priority'] as String? ?? 'MEDIUM',
          targetRoles: roles,
          resourceId: rule.id,
          resourceType: 'automation_rule',
          actionRoute: params['actionRoute'] as String? ?? '/automation',
          metadata: {'ruleId': rule.id, 'trigger': rule.trigger.wire, ...context},
        );
        await _communication.save(item);
        return {'action': action.type.wire, 'status': 'SENT', 'notificationId': item.id};

      case RuleActionType.sendSms:
        final phone = (params['phone'] ?? context['phone'] ?? '').toString().trim();
        final body = (params['body'] ?? rule.description).toString();
        if (phone.isEmpty) {
          return {'action': action.type.wire, 'status': 'SKIPPED', 'reason': 'No recipient phone'};
        }
        final delivery = _messageDelivery;
        if (delivery == null) {
          return {'action': action.type.wire, 'status': 'SKIPPED', 'reason': 'Message delivery not configured'};
        }
        final result = await delivery.send(
          schoolId: rule.schoolId,
          channel: 'SMS',
          recipient: phone,
          subject: params['subject'] as String? ?? rule.name,
          body: body,
        );
        return {
          'action': action.type.wire,
          'status': result['status'],
          'channel': 'SMS',
          'to': phone,
          if (result['id'] != null) 'messageId': result['id'],
        };

      case RuleActionType.sendEmail:
        final to = (params['email'] ?? context['email'] ?? '').toString().trim();
        final subject = (params['subject'] ?? rule.name).toString();
        final body = (params['body'] ?? rule.description).toString();
        if (to.isEmpty) {
          return {'action': action.type.wire, 'status': 'SKIPPED', 'reason': 'No recipient email'};
        }
        final delivery = _messageDelivery;
        if (delivery == null) {
          return {'action': action.type.wire, 'status': 'SKIPPED', 'reason': 'Message delivery not configured'};
        }
        final result = await delivery.send(
          schoolId: rule.schoolId,
          channel: 'EMAIL',
          recipient: to,
          subject: subject,
          body: body,
        );
        return {
          'action': action.type.wire,
          'status': result['status'],
          'channel': 'EMAIL',
          'to': to,
          if (result['id'] != null) 'messageId': result['id'],
        };

      case RuleActionType.createWorkflow:
        final requestId = 'auto-wf-${DateTime.now().millisecondsSinceEpoch}';
        await _workflow.createRequest(
          requestId: requestId,
          workflowType: WorkflowType.dayScholar,
          studentId: context['studentId'] as String? ?? 'automation',
          requesterUserId: context['actorUserId'] as String? ?? 'system',
          schoolId: rule.schoolId,
        );
        return {'action': action.type.wire, 'status': 'CREATED', 'workflowRequestId': requestId};

      case RuleActionType.generateTask:
        final task = await _repo.saveTask({
          'schoolId': rule.schoolId,
          'ruleId': rule.id,
          'title': params['title'] ?? rule.name,
          'assigneeRole': params['assigneeRole'] ?? 'administration',
          'status': 'OPEN',
          'createdAt': DateTime.now().toUtc().toIso8601String(),
          'context': context,
        });
        return {'action': action.type.wire, 'status': 'CREATED', 'taskId': task['id']};

      case RuleActionType.createReminder:
        final reminder = await _repo.saveReminder({
          'schoolId': rule.schoolId,
          'ruleId': rule.id,
          'title': params['title'] ?? rule.name,
          'dueAt': params['dueAt'] ?? DateTime.now().add(const Duration(days: 1)).toIso8601String(),
          'targetRoles': params['targetRoles'] ?? ['administration'],
        });
        return {'action': action.type.wire, 'status': 'CREATED', 'reminderId': reminder['id']};

      case RuleActionType.escalateToSupervisor:
        await _communication.save(CommunicationItem(
          id: 'auto-esc-${DateTime.now().millisecondsSinceEpoch}',
          schoolId: rule.schoolId,
          category: 'approval',
          sourceModule: 'automation',
          title: 'Escalation: ${rule.name}',
          body: params['message'] as String? ?? 'Requires supervisor attention',
          priority: 'HIGH',
          targetRoles: ['headmaster', 'academicMaster'],
          metadata: context,
        ));
        return {'action': action.type.wire, 'status': 'ESCALATED'};

      case RuleActionType.generateReport:
        return {'action': action.type.wire, 'status': 'SCHEDULED', 'reportType': params['reportType'] ?? 'summary'};

      case RuleActionType.createDisciplineCase:
        return {
          'action': action.type.wire,
          'status': 'CREATED',
          'caseId': 'disc-auto-${DateTime.now().millisecondsSinceEpoch}',
          'studentId': context['studentId'],
        };

      case RuleActionType.blockResultAccess:
        return {'action': action.type.wire, 'status': 'APPLIED', 'studentId': context['studentId'], 'block': true};

      case RuleActionType.blockStudentRegistration:
        return {'action': action.type.wire, 'status': 'APPLIED', 'studentId': context['studentId']};

      case RuleActionType.createProcurementRequest:
        final pr = await _repo.saveTask({
          'schoolId': rule.schoolId,
          'type': 'PROCUREMENT_REQUEST',
          'title': params['title'] ?? 'Procurement request from automation',
          'status': 'PENDING',
          'createdAt': DateTime.now().toUtc().toIso8601String(),
          'context': context,
        });
        return {'action': action.type.wire, 'status': 'CREATED', 'procurementRequestId': pr['id']};

      case RuleActionType.scheduleVehicleService:
        return {
          'action': action.type.wire,
          'status': 'SCHEDULED',
          'vehicleId': context['vehicleId'],
          'dueDate': params['dueDate'],
        };

      case RuleActionType.scheduleMedicalReview:
        return {
          'action': action.type.wire,
          'status': 'SCHEDULED',
          'studentId': context['studentId'],
          'dueDate': params['dueDate'],
        };
    }
  }

  Future<List<Map<String, dynamic>>> executionLogs(String schoolId, {int limit = 100, String? status}) async {
    return (await _repo.listExecutionLogs(schoolId, limit: limit, status: status)).map((l) => l.toJson()).toList();
  }

  Future<List<Map<String, dynamic>>> auditLog(String schoolId) => _repo.listAudit(schoolId);
}
