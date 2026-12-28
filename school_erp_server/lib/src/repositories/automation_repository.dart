import 'package:school_erp_server/src/models/automation_models.dart';

abstract class AutomationRepository {
  Future<List<AutomationRule>> listRules(String schoolId, {bool? enabled, AutomationTrigger? trigger});
  Future<AutomationRule?> getRule(String id);
  Future<AutomationRule> saveRule(AutomationRule rule);
  Future<void> deleteRule(String id);

  Future<List<RuleExecutionLog>> listExecutionLogs(String schoolId, {int limit = 100, String? ruleId, String? status});
  Future<RuleExecutionLog> saveExecutionLog(RuleExecutionLog log);

  Future<List<Map<String, dynamic>>> listTasks(String schoolId, {int limit = 50});
  Future<Map<String, dynamic>> saveTask(Map<String, dynamic> task);

  Future<List<Map<String, dynamic>>> listReminders(String schoolId, {int limit = 50});
  Future<Map<String, dynamic>> saveReminder(Map<String, dynamic> reminder);

  Future<void> recordAudit({
    required String schoolId,
    required String actorUserId,
    required String actorRole,
    required String action,
    required String detail,
    Map<String, dynamic>? metadata,
  });

  Future<List<Map<String, dynamic>>> listAudit(String schoolId, {int limit = 100});
}

class InMemoryAutomationRepository implements AutomationRepository {
  static final shared = InMemoryAutomationRepository._();
  InMemoryAutomationRepository._();
  factory InMemoryAutomationRepository.test() => InMemoryAutomationRepository._();

  final _rules = <String, AutomationRule>{};
  final _logs = <String, RuleExecutionLog>{};
  final _tasks = <String, Map<String, dynamic>>{};
  final _reminders = <String, Map<String, dynamic>>{};
  final _audit = <Map<String, dynamic>>[];

  static void seedDemo([InMemoryAutomationRepository? target]) {
    final repo = target ?? shared;
    if (repo._rules.isNotEmpty) return;
    const schoolId = 'sch-1';
    final now = DateTime.now().toUtc().toIso8601String();

    repo._rules['rule-fee-high'] = AutomationRule(
      id: 'rule-fee-high',
      schoolId: schoolId,
      name: 'High fee balance alert',
      description: 'Notify parent and accountant when fee balance exceeds 500,000 TZS',
      trigger: AutomationTrigger.feeBalanceChanged,
      scheduleType: RuleScheduleType.realtime,
      conditions: [
        const RuleCondition(field: 'feeBalance', operator: ConditionOperator.gt, value: 500000),
      ],
      actions: [
        const RuleAction(
          type: RuleActionType.sendNotification,
          params: {'title': 'Outstanding fees', 'targetRoles': ['parent', 'accountsStaff'], 'priority': 'HIGH'},
        ),
      ],
      priority: 10,
      moduleScope: 'finance',
      createdByUserId: 'demo-admin',
      createdByRole: 'superAdmin',
      createdAt: now,
    );

    repo._rules['rule-attendance-low'] = AutomationRule(
      id: 'rule-attendance-low',
      schoolId: schoolId,
      name: 'Low attendance warning',
      description: 'Notify parent and class teacher when attendance drops below 70%',
      trigger: AutomationTrigger.attendanceRecorded,
      conditions: [
        const RuleCondition(field: 'attendancePercent', operator: ConditionOperator.lt, value: 70),
      ],
      actions: [
        const RuleAction(
          type: RuleActionType.sendNotification,
          params: {'title': 'Attendance concern', 'targetRoles': ['parent', 'classTeacher']},
        ),
      ],
      priority: 20,
      moduleScope: 'attendance',
      createdByUserId: 'demo-admin',
      createdByRole: 'superAdmin',
      createdAt: now,
    );

    repo._rules['rule-inventory-low'] = AutomationRule(
      id: 'rule-inventory-low',
      schoolId: schoolId,
      name: 'Low stock procurement',
      trigger: AutomationTrigger.inventoryLowStock,
      conditions: [
        const RuleCondition(field: 'inventoryQuantity', operator: ConditionOperator.lt, value: 'reorderLevel', valueType: 'fieldRef'),
      ],
      actions: [
        const RuleAction(
          type: RuleActionType.createProcurementRequest,
          params: {'title': 'Auto replenishment', 'targetRoles': ['procurementOfficer']},
        ),
      ],
      priority: 30,
      moduleScope: 'inventory',
      createdByUserId: 'demo-admin',
      createdByRole: 'superAdmin',
      createdAt: now,
    );

    repo._rules['rule-contract-expiry'] = AutomationRule(
      id: 'rule-contract-expiry',
      schoolId: schoolId,
      name: 'Contract expiry reminder',
      trigger: AutomationTrigger.staffContractExpiring,
      scheduleType: RuleScheduleType.daily,
      conditions: [
        const RuleCondition(field: 'contractDaysUntilExpiry', operator: ConditionOperator.lte, value: 30),
      ],
      actions: [
        const RuleAction(
          type: RuleActionType.sendNotification,
          params: {'title': 'Contract expiring soon', 'targetRoles': ['administration', 'headmaster']},
        ),
      ],
      priority: 40,
      moduleScope: 'hr',
      createdByUserId: 'demo-admin',
      createdByRole: 'superAdmin',
      createdAt: now,
    );
  }

  @override
  Future<List<AutomationRule>> listRules(String schoolId, {bool? enabled, AutomationTrigger? trigger}) async {
    return _rules.values
        .where((r) {
          if (r.schoolId != schoolId) return false;
          if (enabled != null && r.enabled != enabled) return false;
          if (trigger != null && r.trigger != trigger) return false;
          return true;
        })
        .toList()
      ..sort((a, b) => a.priority.compareTo(b.priority));
  }

  @override
  Future<AutomationRule?> getRule(String id) async => _rules[id];

  @override
  Future<AutomationRule> saveRule(AutomationRule rule) async {
    _rules[rule.id] = rule;
    return rule;
  }

  @override
  Future<void> deleteRule(String id) async {
    _rules.remove(id);
  }

  @override
  Future<List<RuleExecutionLog>> listExecutionLogs(String schoolId, {int limit = 100, String? ruleId, String? status}) async {
    final items = _logs.values
        .where((l) {
          if (l.schoolId != schoolId) return false;
          if (ruleId != null && l.ruleId != ruleId) return false;
          if (status != null && l.status != status) return false;
          return true;
        })
        .toList()
      ..sort((a, b) => b.executedAt.compareTo(a.executedAt));
    return items.take(limit).toList();
  }

  @override
  Future<RuleExecutionLog> saveExecutionLog(RuleExecutionLog log) async {
    _logs[log.id] = log;
    return log;
  }

  @override
  Future<List<Map<String, dynamic>>> listTasks(String schoolId, {int limit = 50}) async {
    return _tasks.values.where((t) => t['schoolId'] == schoolId).toList()
      ..sort((a, b) => '${b['createdAt']}'.compareTo('${a['createdAt']}'))
      ..take(limit);
  }

  @override
  Future<Map<String, dynamic>> saveTask(Map<String, dynamic> task) async {
    final id = task['id'] as String? ?? 'task-${DateTime.now().millisecondsSinceEpoch}';
    final stored = {...task, 'id': id};
    _tasks[id] = stored;
    return stored;
  }

  @override
  Future<List<Map<String, dynamic>>> listReminders(String schoolId, {int limit = 50}) async {
    return _reminders.values.where((r) => r['schoolId'] == schoolId).toList()
      ..sort((a, b) => '${b['dueAt']}'.compareTo('${a['dueAt']}'))
      ..take(limit);
  }

  @override
  Future<Map<String, dynamic>> saveReminder(Map<String, dynamic> reminder) async {
    final id = reminder['id'] as String? ?? 'rem-${DateTime.now().millisecondsSinceEpoch}';
    final stored = {...reminder, 'id': id};
    _reminders[id] = stored;
    return stored;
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
    _audit.insert(0, {
      'id': 'auto-aud-${_audit.length + 1}',
      'schoolId': schoolId,
      'actorUserId': actorUserId,
      'actorRole': actorRole,
      'action': action,
      'detail': detail,
      'metadata': metadata ?? {},
      'timestamp': DateTime.now().toUtc().toIso8601String(),
    });
  }

  @override
  Future<List<Map<String, dynamic>>> listAudit(String schoolId, {int limit = 100}) async {
    return _audit.where((a) => a['schoolId'] == schoolId).take(limit).toList();
  }
}
