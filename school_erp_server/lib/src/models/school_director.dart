class ExecutiveApproval {
  const ExecutiveApproval({
    required this.id,
    required this.category,
    required this.title,
    required this.description,
    required this.requestedBy,
    required this.requestDate,
    required this.priority,
    required this.status,
    required this.amountTzs,
    this.requiresDualApproval = false,
    this.directorDecision,
    this.boardDecision,
    this.schoolId = 'sch-1',
  });

  final String id;
  final String category;
  final String title;
  final String description;
  final String requestedBy;
  final String requestDate;
  final String priority;
  final String status;
  final int amountTzs;
  final bool requiresDualApproval;
  final String? directorDecision;
  final String? boardDecision;
  final String schoolId;

  ExecutiveApproval copyWith({
    String? status,
    String? directorDecision,
    String? boardDecision,
  }) =>
      ExecutiveApproval(
        id: id,
        category: category,
        title: title,
        description: description,
        requestedBy: requestedBy,
        requestDate: requestDate,
        priority: priority,
        status: status ?? this.status,
        amountTzs: amountTzs,
        requiresDualApproval: requiresDualApproval,
        directorDecision: directorDecision ?? this.directorDecision,
        boardDecision: boardDecision ?? this.boardDecision,
        schoolId: schoolId,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'category': category,
        'title': title,
        'description': description,
        'requestedBy': requestedBy,
        'requestDate': requestDate,
        'priority': priority,
        'status': status,
        'amountTzs': amountTzs,
        'requiresDualApproval': requiresDualApproval,
        'directorDecision': directorDecision,
        'boardDecision': boardDecision,
        'schoolId': schoolId,
      };

  factory ExecutiveApproval.fromJson(Map<String, dynamic> json) => ExecutiveApproval(
        id: json['id'] as String? ?? '',
        category: json['category'] as String? ?? '',
        title: json['title'] as String? ?? '',
        description: json['description'] as String? ?? '',
        requestedBy: json['requestedBy'] as String? ?? '',
        requestDate: json['requestDate'] as String? ?? '',
        priority: json['priority'] as String? ?? 'MEDIUM',
        status: json['status'] as String? ?? 'PENDING',
        amountTzs: json['amountTzs'] as int? ?? 0,
        requiresDualApproval: json['requiresDualApproval'] as bool? ?? false,
        directorDecision: json['directorDecision'] as String?,
        boardDecision: json['boardDecision'] as String?,
        schoolId: json['schoolId'] as String? ?? 'sch-1',
      );
}

class StrategicGoal {
  const StrategicGoal({
    required this.id,
    required this.goalTitle,
    required this.category,
    required this.targetValue,
    required this.currentValue,
    required this.unit,
    required this.deadline,
    required this.status,
    this.schoolId = 'sch-1',
  });

  final String id;
  final String goalTitle;
  final String category;
  final String targetValue;
  final String currentValue;
  final String unit;
  final String deadline;
  final String status;
  final String schoolId;

  Map<String, dynamic> toJson() => {
        'id': id,
        'goalTitle': goalTitle,
        'category': category,
        'targetValue': targetValue,
        'currentValue': currentValue,
        'unit': unit,
        'deadline': deadline,
        'status': status,
        'schoolId': schoolId,
      };

  factory StrategicGoal.fromJson(Map<String, dynamic> json) => StrategicGoal(
        id: json['id'] as String? ?? '',
        goalTitle: json['goalTitle'] as String? ?? '',
        category: json['category'] as String? ?? '',
        targetValue: json['targetValue'] as String? ?? '',
        currentValue: json['currentValue'] as String? ?? '',
        unit: json['unit'] as String? ?? '',
        deadline: json['deadline'] as String? ?? '',
        status: json['status'] as String? ?? 'ON_TRACK',
        schoolId: json['schoolId'] as String? ?? 'sch-1',
      );
}

class RiskItem {
  const RiskItem({
    required this.id,
    required this.riskCategory,
    required this.title,
    required this.severity,
    required this.status,
    required this.owner,
    this.schoolId = 'sch-1',
  });

  final String id;
  final String riskCategory;
  final String title;
  final String severity;
  final String status;
  final String owner;
  final String schoolId;

  Map<String, dynamic> toJson() => {
        'id': id,
        'riskCategory': riskCategory,
        'title': title,
        'severity': severity,
        'status': status,
        'owner': owner,
        'schoolId': schoolId,
      };

  factory RiskItem.fromJson(Map<String, dynamic> json) => RiskItem(
        id: json['id'] as String? ?? '',
        riskCategory: json['riskCategory'] as String? ?? '',
        title: json['title'] as String? ?? '',
        severity: json['severity'] as String? ?? 'MEDIUM',
        status: json['status'] as String? ?? 'OPEN',
        owner: json['owner'] as String? ?? '',
        schoolId: json['schoolId'] as String? ?? 'sch-1',
      );
}

class ComplianceRecord {
  const ComplianceRecord({
    required this.id,
    required this.regulationType,
    required this.documentName,
    required this.expiryDate,
    required this.status,
    this.schoolId = 'sch-1',
  });

  final String id;
  final String regulationType;
  final String documentName;
  final String expiryDate;
  final String status;
  final String schoolId;

  Map<String, dynamic> toJson() => {
        'id': id,
        'regulationType': regulationType,
        'documentName': documentName,
        'expiryDate': expiryDate,
        'status': status,
        'schoolId': schoolId,
      };

  factory ComplianceRecord.fromJson(Map<String, dynamic> json) => ComplianceRecord(
        id: json['id'] as String? ?? '',
        regulationType: json['regulationType'] as String? ?? '',
        documentName: json['documentName'] as String? ?? '',
        expiryDate: json['expiryDate'] as String? ?? '',
        status: json['status'] as String? ?? 'VALID',
        schoolId: json['schoolId'] as String? ?? 'sch-1',
      );
}

class AuditLogEntry {
  const AuditLogEntry({
    required this.id,
    required this.actorName,
    required this.action,
    required this.module,
    required this.timestamp,
    required this.severity,
    this.schoolId = 'sch-1',
  });

  final String id;
  final String actorName;
  final String action;
  final String module;
  final String timestamp;
  final String severity;
  final String schoolId;

  Map<String, dynamic> toJson() => {
        'id': id,
        'actorName': actorName,
        'action': action,
        'module': module,
        'timestamp': timestamp,
        'severity': severity,
        'schoolId': schoolId,
      };

  factory AuditLogEntry.fromJson(Map<String, dynamic> json) => AuditLogEntry(
        id: json['id'] as String? ?? '',
        actorName: json['actorName'] as String? ?? '',
        action: json['action'] as String? ?? '',
        module: json['module'] as String? ?? '',
        timestamp: json['timestamp'] as String? ?? '',
        severity: json['severity'] as String? ?? 'INFO',
        schoolId: json['schoolId'] as String? ?? 'sch-1',
      );
}
