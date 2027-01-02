class DisciplineCase {
  const DisciplineCase({
    required this.id,
    required this.caseNumber,
    required this.studentId,
    required this.studentName,
    required this.classLabel,
    required this.incidentDate,
    required this.incidentCategory,
    required this.incidentDescription,
    required this.reportedBy,
    required this.status,
    this.severity = 'MEDIUM',
    this.reporterUserId = '',
    this.reporterRole = '',
    this.witnesses = const [],
    this.evidenceAttachments = const [],
    this.investigationNotes = const [],
  });

  final String id;
  final String caseNumber;
  final String studentId;
  final String studentName;
  final String classLabel;
  final String incidentDate;
  final String incidentCategory;
  final String incidentDescription;
  final String reportedBy;
  final String status;
  final String severity;
  final String reporterUserId;
  final String reporterRole;
  final List<String> witnesses;
  final List<String> evidenceAttachments;
  final List<InvestigationNote> investigationNotes;

  Map<String, dynamic> toJson() => {
        'id': id,
        'caseNumber': caseNumber,
        'studentId': studentId,
        'studentName': studentName,
        'classLabel': classLabel,
        'className': classLabel,
        'incidentDate': incidentDate,
        'incidentCategory': incidentCategory,
        'incidentDescription': incidentDescription,
        'description': incidentDescription,
        'reportedBy': reportedBy,
        'status': status,
        'severity': severity,
        if (reporterUserId.isNotEmpty) 'reporterUserId': reporterUserId,
        if (reporterRole.isNotEmpty) 'reporterRole': reporterRole,
        'witnesses': witnesses,
        'evidenceAttachments': evidenceAttachments,
        'investigationNotes': investigationNotes.map((e) => e.toJson()).toList(),
      };

  DisciplineCase copyWith({String? status, List<InvestigationNote>? investigationNotes}) => DisciplineCase(
        id: id,
        caseNumber: caseNumber,
        studentId: studentId,
        studentName: studentName,
        classLabel: classLabel,
        incidentDate: incidentDate,
        incidentCategory: incidentCategory,
        incidentDescription: incidentDescription,
        reportedBy: reportedBy,
        status: status ?? this.status,
        severity: severity,
        reporterUserId: reporterUserId,
        reporterRole: reporterRole,
        witnesses: witnesses,
        evidenceAttachments: evidenceAttachments,
        investigationNotes: investigationNotes ?? this.investigationNotes,
      );

  factory DisciplineCase.fromJson(Map<String, dynamic> json) => DisciplineCase(
        id: json['id'] as String? ?? '',
        caseNumber: json['caseNumber'] as String? ?? '',
        studentId: json['studentId'] as String? ?? '',
        studentName: json['studentName'] as String? ?? '',
        classLabel: (json['classLabel'] ?? json['className']) as String? ?? '',
        incidentDate: json['incidentDate'] as String? ?? '',
        incidentCategory: (json['incidentCategory'] ?? json['category'] ?? 'MISCONDUCT') as String,
        incidentDescription: (json['incidentDescription'] ?? json['description']) as String? ?? '',
        reportedBy: json['reportedBy'] as String? ?? '',
        status: json['status'] as String? ?? 'OPEN',
        severity: json['severity'] as String? ?? 'MEDIUM',
        reporterUserId: json['reporterUserId'] as String? ?? '',
        reporterRole: json['reporterRole'] as String? ?? '',
        witnesses: (json['witnesses'] as List<dynamic>? ?? []).cast<String>(),
        evidenceAttachments: (json['evidenceAttachments'] as List<dynamic>? ?? []).cast<String>(),
        investigationNotes: (json['investigationNotes'] as List<dynamic>? ?? [])
            .map((e) => InvestigationNote.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}

class InvestigationNote {
  const InvestigationNote({
    required this.id,
    required this.noteDate,
    required this.author,
    required this.noteType,
    required this.content,
  });

  final String id;
  final String noteDate;
  final String author;
  final String noteType;
  final String content;

  Map<String, dynamic> toJson() => {
        'id': id,
        'noteDate': noteDate,
        'author': author,
        'noteType': noteType,
        'content': content,
      };

  factory InvestigationNote.fromJson(Map<String, dynamic> json) => InvestigationNote(
        id: json['id'] as String? ?? '',
        noteDate: json['noteDate'] as String? ?? '',
        author: json['author'] as String? ?? '',
        noteType: json['noteType'] as String? ?? 'NOTE',
        content: json['content'] as String? ?? '',
      );
}

class StudentWarning {
  const StudentWarning({
    required this.id,
    required this.studentId,
    required this.studentName,
    required this.classLabel,
    required this.warningType,
    required this.warningDate,
    required this.reason,
    required this.issuingOfficer,
    required this.status,
  });

  final String id;
  final String studentId;
  final String studentName;
  final String classLabel;
  final String warningType;
  final String warningDate;
  final String reason;
  final String issuingOfficer;
  final String status;

  Map<String, dynamic> toJson() => {
        'id': id,
        'studentId': studentId,
        'studentName': studentName,
        'classLabel': classLabel,
        'warningType': warningType,
        'warningDate': warningDate,
        'reason': reason,
        'issuingOfficer': issuingOfficer,
        'status': status,
      };

  factory StudentWarning.fromJson(Map<String, dynamic> json) => StudentWarning(
        id: json['id'] as String? ?? '',
        studentId: json['studentId'] as String? ?? '',
        studentName: json['studentName'] as String? ?? '',
        classLabel: json['classLabel'] as String? ?? '',
        warningType: json['warningType'] as String? ?? '',
        warningDate: json['warningDate'] as String? ?? '',
        reason: json['reason'] as String? ?? '',
        issuingOfficer: json['issuingOfficer'] as String? ?? '',
        status: json['status'] as String? ?? 'ACTIVE',
      );
}

class SuspensionRecord {
  const SuspensionRecord({
    required this.id,
    required this.studentId,
    required this.studentName,
    required this.classLabel,
    required this.suspensionType,
    required this.startDate,
    required this.endDate,
    required this.reason,
    required this.approvalAuthority,
    required this.status,
  });

  final String id;
  final String studentId;
  final String studentName;
  final String classLabel;
  final String suspensionType;
  final String startDate;
  final String endDate;
  final String reason;
  final String approvalAuthority;
  final String status;

  Map<String, dynamic> toJson() => {
        'id': id,
        'studentId': studentId,
        'studentName': studentName,
        'classLabel': classLabel,
        'suspensionType': suspensionType,
        'startDate': startDate,
        'endDate': endDate,
        'reason': reason,
        'approvalAuthority': approvalAuthority,
        'status': status,
      };

  factory SuspensionRecord.fromJson(Map<String, dynamic> json) => SuspensionRecord(
        id: json['id'] as String? ?? '',
        studentId: json['studentId'] as String? ?? '',
        studentName: json['studentName'] as String? ?? '',
        classLabel: json['classLabel'] as String? ?? '',
        suspensionType: json['suspensionType'] as String? ?? '',
        startDate: json['startDate'] as String? ?? '',
        endDate: json['endDate'] as String? ?? '',
        reason: json['reason'] as String? ?? '',
        approvalAuthority: json['approvalAuthority'] as String? ?? '',
        status: json['status'] as String? ?? 'ACTIVE',
      );
}

class ExpulsionRecommendation {
  const ExpulsionRecommendation({
    required this.id,
    required this.studentId,
    required this.studentName,
    required this.caseId,
    required this.recommendationDate,
    required this.summary,
    required this.status,
    this.decidedBy = '',
    this.decidedAt = '',
    this.decisionNotes = '',
  });

  final String id;
  final String studentId;
  final String studentName;
  final String caseId;
  final String recommendationDate;
  final String summary;
  final String status;
  final String decidedBy;
  final String decidedAt;
  final String decisionNotes;

  Map<String, dynamic> toJson() => {
        'id': id,
        'studentId': studentId,
        'studentName': studentName,
        'caseId': caseId,
        'recommendationDate': recommendationDate,
        'summary': summary,
        'status': status,
        if (decidedBy.isNotEmpty) 'decidedBy': decidedBy,
        if (decidedAt.isNotEmpty) 'decidedAt': decidedAt,
        if (decisionNotes.isNotEmpty) 'decisionNotes': decisionNotes,
      };

  factory ExpulsionRecommendation.fromJson(Map<String, dynamic> json) => ExpulsionRecommendation(
        id: json['id'] as String? ?? '',
        studentId: json['studentId'] as String? ?? '',
        studentName: json['studentName'] as String? ?? '',
        caseId: json['caseId'] as String? ?? '',
        recommendationDate: json['recommendationDate'] as String? ?? '',
        summary: (json['summary'] ?? json['reason'] ?? '') as String,
        status: json['status'] as String? ?? 'PENDING',
        decidedBy: json['decidedBy'] as String? ?? '',
        decidedAt: json['decidedAt'] as String? ?? '',
        decisionNotes: json['decisionNotes'] as String? ?? '',
      );
}

class CounselingReferral {
  const CounselingReferral({
    required this.id,
    required this.studentId,
    required this.studentName,
    required this.referralTarget,
    required this.referralDate,
    required this.reason,
    required this.followUpNotes,
    required this.outcome,
    required this.status,
  });

  final String id;
  final String studentId;
  final String studentName;
  final String referralTarget;
  final String referralDate;
  final String reason;
  final String followUpNotes;
  final String outcome;
  final String status;

  Map<String, dynamic> toJson() => {
        'id': id,
        'studentId': studentId,
        'studentName': studentName,
        'referralTarget': referralTarget,
        'referralDate': referralDate,
        'reason': reason,
        'followUpNotes': followUpNotes,
        'outcome': outcome,
        'status': status,
      };

  factory CounselingReferral.fromJson(Map<String, dynamic> json) => CounselingReferral(
        id: json['id'] as String? ?? '',
        studentId: json['studentId'] as String? ?? '',
        studentName: json['studentName'] as String? ?? '',
        referralTarget: json['referralTarget'] as String? ?? '',
        referralDate: json['referralDate'] as String? ?? '',
        reason: json['reason'] as String? ?? '',
        followUpNotes: json['followUpNotes'] as String? ?? '',
        outcome: json['outcome'] as String? ?? '',
        status: json['status'] as String? ?? 'OPEN',
      );
}

class ParentDisciplineCommunication {
  const ParentDisciplineCommunication({
    required this.id,
    required this.studentId,
    required this.studentName,
    required this.subject,
    required this.message,
    required this.channel,
    required this.sentDate,
    required this.relatedCaseId,
    this.recipient = '',
    this.deliveryStatus = 'LOGGED',
    this.deliveryId = '',
  });

  final String id;
  final String studentId;
  final String studentName;
  final String subject;
  final String message;
  final String channel;
  final String sentDate;
  final String relatedCaseId;
  final String recipient;
  final String deliveryStatus;
  final String deliveryId;

  Map<String, dynamic> toJson() => {
        'id': id,
        'studentId': studentId,
        'studentName': studentName,
        'subject': subject,
        'message': message,
        'channel': channel,
        'sentDate': sentDate,
        'relatedCaseId': relatedCaseId,
        if (recipient.isNotEmpty) 'recipient': recipient,
        'deliveryStatus': deliveryStatus,
        if (deliveryId.isNotEmpty) 'deliveryId': deliveryId,
      };

  factory ParentDisciplineCommunication.fromJson(Map<String, dynamic> json) => ParentDisciplineCommunication(
        id: json['id'] as String? ?? '',
        studentId: json['studentId'] as String? ?? '',
        studentName: json['studentName'] as String? ?? '',
        subject: json['subject'] as String? ?? '',
        message: json['message'] as String? ?? '',
        channel: json['channel'] as String? ?? 'SMS',
        sentDate: json['sentDate'] as String? ?? '',
        relatedCaseId: json['relatedCaseId'] as String? ?? '',
        recipient: json['recipient'] as String? ?? '',
        deliveryStatus: json['deliveryStatus'] as String? ?? 'LOGGED',
        deliveryId: json['deliveryId'] as String? ?? '',
      );
}

class PositiveConductRecord {
  const PositiveConductRecord({
    required this.id,
    required this.studentId,
    required this.studentName,
    required this.recordType,
    required this.description,
    required this.recordDate,
  });

  final String id;
  final String studentId;
  final String studentName;
  final String recordType;
  final String description;
  final String recordDate;

  Map<String, dynamic> toJson() => {
        'id': id,
        'studentId': studentId,
        'studentName': studentName,
        'recordType': recordType,
        'description': description,
        'recordDate': recordDate,
      };

  factory PositiveConductRecord.fromJson(Map<String, dynamic> json) => PositiveConductRecord(
        id: json['id'] as String? ?? '',
        studentId: json['studentId'] as String? ?? '',
        studentName: json['studentName'] as String? ?? '',
        recordType: json['recordType'] as String? ?? '',
        description: json['description'] as String? ?? '',
        recordDate: json['recordDate'] as String? ?? '',
      );
}

class SchoolConductRule {
  const SchoolConductRule({
    required this.id,
    required this.title,
    required this.category,
    required this.content,
    required this.audience,
  });

  final String id;
  final String title;
  final String category;
  final String content;
  final String audience;

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'category': category,
        'content': content,
        'audience': audience,
      };

  factory SchoolConductRule.fromJson(Map<String, dynamic> json) => SchoolConductRule(
        id: json['id'] as String? ?? '',
        title: json['title'] as String? ?? '',
        category: json['category'] as String? ?? '',
        content: json['content'] as String? ?? '',
        audience: json['audience'] as String? ?? 'ALL',
      );
}
