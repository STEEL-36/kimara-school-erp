/// Automation & rules engine domain models.

enum AutomationTrigger {
  studentCreated,
  studentAdmitted,
  studentPromoted,
  studentGraduated,
  feePaymentReceived,
  feeBalanceChanged,
  attendanceRecorded,
  leaveRequestApproved,
  examPublished,
  payrollProcessed,
  inventoryLowStock,
  assetDueMaintenance,
  vehicleDueService,
  staffContractExpiring,
  employeeAbsent,
  medicalIncidentCreated,
  disciplineCaseCreated,
  parentMessageReceived,
  custom;

  static AutomationTrigger fromRaw(String? v) {
    if (v == null || v.isEmpty) return AutomationTrigger.custom;
    final key = v.replaceAll(RegExp(r'[^a-zA-Z0-9]'), '').toLowerCase();
    for (final t in AutomationTrigger.values) {
      if (t.name.toLowerCase() == key) return t;
    }
    return AutomationTrigger.values.firstWhere(
      (t) => t.name.toUpperCase() == v.toUpperCase() || _wireName(t) == v.toUpperCase(),
      orElse: () => AutomationTrigger.custom,
    );
  }

  String get wire => _wireName(this);

  static String _wireName(AutomationTrigger t) => switch (t) {
        AutomationTrigger.studentCreated => 'STUDENT_CREATED',
        AutomationTrigger.studentAdmitted => 'STUDENT_ADMITTED',
        AutomationTrigger.studentPromoted => 'STUDENT_PROMOTED',
        AutomationTrigger.studentGraduated => 'STUDENT_GRADUATED',
        AutomationTrigger.feePaymentReceived => 'FEE_PAYMENT_RECEIVED',
        AutomationTrigger.feeBalanceChanged => 'FEE_BALANCE_CHANGED',
        AutomationTrigger.attendanceRecorded => 'ATTENDANCE_RECORDED',
        AutomationTrigger.leaveRequestApproved => 'LEAVE_REQUEST_APPROVED',
        AutomationTrigger.examPublished => 'EXAM_PUBLISHED',
        AutomationTrigger.payrollProcessed => 'PAYROLL_PROCESSED',
        AutomationTrigger.inventoryLowStock => 'INVENTORY_LOW_STOCK',
        AutomationTrigger.assetDueMaintenance => 'ASSET_DUE_MAINTENANCE',
        AutomationTrigger.vehicleDueService => 'VEHICLE_DUE_SERVICE',
        AutomationTrigger.staffContractExpiring => 'STAFF_CONTRACT_EXPIRING',
        AutomationTrigger.employeeAbsent => 'EMPLOYEE_ABSENT',
        AutomationTrigger.medicalIncidentCreated => 'MEDICAL_INCIDENT_CREATED',
        AutomationTrigger.disciplineCaseCreated => 'DISCIPLINE_CASE_CREATED',
        AutomationTrigger.parentMessageReceived => 'PARENT_MESSAGE_RECEIVED',
        AutomationTrigger.custom => 'CUSTOM',
      };
}

enum RuleScheduleType {
  realtime,
  daily,
  weekly,
  monthly,
  termly,
  annual;

  static RuleScheduleType fromRaw(String? v) {
    switch (v?.toUpperCase()) {
      case 'DAILY':
        return RuleScheduleType.daily;
      case 'WEEKLY':
        return RuleScheduleType.weekly;
      case 'MONTHLY':
        return RuleScheduleType.monthly;
      case 'TERMLY':
        return RuleScheduleType.termly;
      case 'ANNUAL':
        return RuleScheduleType.annual;
      default:
        return RuleScheduleType.realtime;
    }
  }

  String get wire => name.toUpperCase();
}

enum ConditionOperator {
  gt,
  gte,
  lt,
  lte,
  eq,
  neq,
  contains,
  inList;

  static ConditionOperator fromRaw(String? v) {
    switch (v?.toUpperCase()) {
      case '>':
      case 'GT':
        return ConditionOperator.gt;
      case '>=':
      case 'GTE':
        return ConditionOperator.gte;
      case '<':
      case 'LT':
        return ConditionOperator.lt;
      case '<=':
      case 'LTE':
        return ConditionOperator.lte;
      case '!=':
      case 'NEQ':
        return ConditionOperator.neq;
      case 'CONTAINS':
        return ConditionOperator.contains;
      case 'IN':
      case 'IN_LIST':
        return ConditionOperator.inList;
      default:
        return ConditionOperator.eq;
    }
  }

  String get wire => name.toUpperCase();
}

enum RuleActionType {
  sendNotification,
  sendSms,
  sendEmail,
  createWorkflow,
  generateTask,
  createReminder,
  escalateToSupervisor,
  generateReport,
  createDisciplineCase,
  blockResultAccess,
  blockStudentRegistration,
  createProcurementRequest,
  scheduleVehicleService,
  scheduleMedicalReview;

  static RuleActionType fromRaw(String? v) {
    final normalized = (v ?? '').replaceAll(RegExp(r'[^a-zA-Z0-9]'), '').toLowerCase();
    for (final a in RuleActionType.values) {
      if (a.name.toLowerCase() == normalized) return a;
    }
    return RuleActionType.sendNotification;
  }

  String get wire => switch (this) {
        RuleActionType.sendNotification => 'SEND_NOTIFICATION',
        RuleActionType.sendSms => 'SEND_SMS',
        RuleActionType.sendEmail => 'SEND_EMAIL',
        RuleActionType.createWorkflow => 'CREATE_WORKFLOW',
        RuleActionType.generateTask => 'GENERATE_TASK',
        RuleActionType.createReminder => 'CREATE_REMINDER',
        RuleActionType.escalateToSupervisor => 'ESCALATE_TO_SUPERVISOR',
        RuleActionType.generateReport => 'GENERATE_REPORT',
        RuleActionType.createDisciplineCase => 'CREATE_DISCIPLINE_CASE',
        RuleActionType.blockResultAccess => 'BLOCK_RESULT_ACCESS',
        RuleActionType.blockStudentRegistration => 'BLOCK_STUDENT_REGISTRATION',
        RuleActionType.createProcurementRequest => 'CREATE_PROCUREMENT_REQUEST',
        RuleActionType.scheduleVehicleService => 'SCHEDULE_VEHICLE_SERVICE',
        RuleActionType.scheduleMedicalReview => 'SCHEDULE_MEDICAL_REVIEW',
      };
}

class RuleCondition {
  const RuleCondition({
    required this.field,
    required this.operator,
    required this.value,
    this.valueType = 'dynamic',
  });

  final String field;
  final ConditionOperator operator;
  final dynamic value;
  final String valueType;

  factory RuleCondition.fromJson(Map<String, dynamic> json) => RuleCondition(
        field: json['field'] as String? ?? '',
        operator: ConditionOperator.fromRaw(json['operator'] as String?),
        value: json['value'],
        valueType: json['valueType'] as String? ?? 'dynamic',
      );

  Map<String, dynamic> toJson() => {
        'field': field,
        'operator': operator.wire,
        'value': value,
        'valueType': valueType,
      };
}

class RuleAction {
  const RuleAction({
    required this.type,
    this.params = const {},
    this.order = 0,
  });

  final RuleActionType type;
  final Map<String, dynamic> params;
  final int order;

  factory RuleAction.fromJson(Map<String, dynamic> json) => RuleAction(
        type: RuleActionType.fromRaw(json['type'] as String?),
        params: (json['params'] as Map?)?.cast<String, dynamic>() ?? const {},
        order: (json['order'] as num?)?.toInt() ?? 0,
      );

  Map<String, dynamic> toJson() => {
        'type': type.wire,
        'params': params,
        'order': order,
      };
}

class AutomationRule {
  const AutomationRule({
    required this.id,
    required this.schoolId,
    required this.name,
    this.description = '',
    required this.trigger,
    this.scheduleType = RuleScheduleType.realtime,
    this.conditions = const [],
    this.actions = const [],
    this.enabled = true,
    this.priority = 100,
    this.moduleScope = 'all',
    required this.createdByUserId,
    required this.createdByRole,
    required this.createdAt,
    this.updatedAt,
    this.updatedByUserId,
    this.updatedByRole,
    this.lastExecutedAt,
    this.executionCount = 0,
    this.failureCount = 0,
  });

  final String id;
  final String schoolId;
  final String name;
  final String description;
  final AutomationTrigger trigger;
  final RuleScheduleType scheduleType;
  final List<RuleCondition> conditions;
  final List<RuleAction> actions;
  final bool enabled;
  final int priority;
  final String moduleScope;
  final String createdByUserId;
  final String createdByRole;
  final String createdAt;
  final String? updatedAt;
  final String? updatedByUserId;
  final String? updatedByRole;
  final String? lastExecutedAt;
  final int executionCount;
  final int failureCount;

  AutomationRule copyWith({
    String? name,
    String? description,
    AutomationTrigger? trigger,
    RuleScheduleType? scheduleType,
    List<RuleCondition>? conditions,
    List<RuleAction>? actions,
    bool? enabled,
    int? priority,
    String? moduleScope,
    String? updatedAt,
    String? updatedByUserId,
    String? updatedByRole,
    String? lastExecutedAt,
    int? executionCount,
    int? failureCount,
  }) =>
      AutomationRule(
        id: id,
        schoolId: schoolId,
        name: name ?? this.name,
        description: description ?? this.description,
        trigger: trigger ?? this.trigger,
        scheduleType: scheduleType ?? this.scheduleType,
        conditions: conditions ?? this.conditions,
        actions: actions ?? this.actions,
        enabled: enabled ?? this.enabled,
        priority: priority ?? this.priority,
        moduleScope: moduleScope ?? this.moduleScope,
        createdByUserId: createdByUserId,
        createdByRole: createdByRole,
        createdAt: createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        updatedByUserId: updatedByUserId ?? this.updatedByUserId,
        updatedByRole: updatedByRole ?? this.updatedByRole,
        lastExecutedAt: lastExecutedAt ?? this.lastExecutedAt,
        executionCount: executionCount ?? this.executionCount,
        failureCount: failureCount ?? this.failureCount,
      );

  factory AutomationRule.fromJson(Map<String, dynamic> json) => AutomationRule(
        id: json['id'] as String? ?? '',
        schoolId: json['schoolId'] as String? ?? '',
        name: json['name'] as String? ?? '',
        description: json['description'] as String? ?? '',
        trigger: AutomationTrigger.fromRaw(json['trigger'] as String?),
        scheduleType: RuleScheduleType.fromRaw(json['scheduleType'] as String?),
        conditions: (json['conditions'] as List? ?? [])
            .map((e) => RuleCondition.fromJson((e as Map).cast<String, dynamic>()))
            .toList(),
        actions: (json['actions'] as List? ?? [])
            .map((e) => RuleAction.fromJson((e as Map).cast<String, dynamic>()))
            .toList(),
        enabled: json['enabled'] as bool? ?? true,
        priority: (json['priority'] as num?)?.toInt() ?? 100,
        moduleScope: json['moduleScope'] as String? ?? 'all',
        createdByUserId: json['createdByUserId'] as String? ?? '',
        createdByRole: json['createdByRole'] as String? ?? '',
        createdAt: json['createdAt'] as String? ?? '',
        updatedAt: json['updatedAt'] as String?,
        updatedByUserId: json['updatedByUserId'] as String?,
        updatedByRole: json['updatedByRole'] as String?,
        lastExecutedAt: json['lastExecutedAt'] as String?,
        executionCount: (json['executionCount'] as num?)?.toInt() ?? 0,
        failureCount: (json['failureCount'] as num?)?.toInt() ?? 0,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'schoolId': schoolId,
        'name': name,
        'description': description,
        'trigger': trigger.wire,
        'scheduleType': scheduleType.wire,
        'conditions': conditions.map((c) => c.toJson()).toList(),
        'actions': actions.map((a) => a.toJson()).toList(),
        'enabled': enabled,
        'priority': priority,
        'moduleScope': moduleScope,
        'createdByUserId': createdByUserId,
        'createdByRole': createdByRole,
        'createdAt': createdAt,
        if (updatedAt != null) 'updatedAt': updatedAt,
        if (updatedByUserId != null) 'updatedByUserId': updatedByUserId,
        if (updatedByRole != null) 'updatedByRole': updatedByRole,
        if (lastExecutedAt != null) 'lastExecutedAt': lastExecutedAt,
        'executionCount': executionCount,
        'failureCount': failureCount,
      };
}

class RuleExecutionLog {
  const RuleExecutionLog({
    required this.id,
    required this.schoolId,
    required this.ruleId,
    required this.ruleName,
    required this.trigger,
    required this.scheduleType,
    required this.status,
    required this.executedAt,
    this.executionResult,
    this.failureReason,
    this.context = const {},
    this.actionResults = const [],
    this.durationMs = 0,
  });

  final String id;
  final String schoolId;
  final String ruleId;
  final String ruleName;
  final String trigger;
  final String scheduleType;
  final String status;
  final String executedAt;
  final Map<String, dynamic>? executionResult;
  final String? failureReason;
  final Map<String, dynamic> context;
  final List<Map<String, dynamic>> actionResults;
  final int durationMs;

  Map<String, dynamic> toJson() => {
        'id': id,
        'schoolId': schoolId,
        'ruleId': ruleId,
        'ruleName': ruleName,
        'trigger': trigger,
        'scheduleType': scheduleType,
        'status': status,
        'executedAt': executedAt,
        if (executionResult != null) 'executionResult': executionResult,
        if (failureReason != null) 'failureReason': failureReason,
        'context': context,
        'actionResults': actionResults,
        'durationMs': durationMs,
      };
}

/// Catalog of triggers, condition fields, and actions for rule builders.
class AutomationCatalog {
  static const triggers = [
    'STUDENT_CREATED',
    'STUDENT_ADMITTED',
    'FEE_PAYMENT_RECEIVED',
    'FEE_BALANCE_CHANGED',
    'ATTENDANCE_RECORDED',
    'LEAVE_REQUEST_APPROVED',
    'EXAM_PUBLISHED',
    'PAYROLL_PROCESSED',
    'INVENTORY_LOW_STOCK',
    'STAFF_CONTRACT_EXPIRING',
    'EMPLOYEE_ABSENT',
    'CUSTOM',
  ];

  static const conditionFields = [
    'feeBalance',
    'attendancePercent',
    'studentClass',
    'examAverage',
    'inventoryQuantity',
    'reorderLevel',
    'contractDaysUntilExpiry',
    'employeeId',
    'studentId',
  ];

  static const operators = ['GT', 'GTE', 'LT', 'LTE', 'EQ', 'NEQ', 'CONTAINS', 'IN_LIST'];

  static const actionTypes = [
    'SEND_NOTIFICATION',
    'SEND_SMS',
    'SEND_EMAIL',
    'CREATE_WORKFLOW',
    'GENERATE_TASK',
    'CREATE_REMINDER',
    'ESCALATE_TO_SUPERVISOR',
    'CREATE_PROCUREMENT_REQUEST',
    'CREATE_DISCIPLINE_CASE',
    'BLOCK_RESULT_ACCESS',
  ];

  static const scheduleTypes = ['REALTIME', 'DAILY', 'WEEKLY', 'MONTHLY', 'TERMLY', 'ANNUAL'];
}
