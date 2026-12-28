class RoomInspectionReport {
  const RoomInspectionReport({
    required this.id,
    required this.guardianUserId,
    required this.hostelId,
    required this.roomNumber,
    required this.inspectionDate,
    required this.cleanliness,
    required this.bedArrangement,
    required this.propertyStorage,
    required this.safety,
    required this.findings,
    required this.recommendations,
  });

  final String id;
  final String guardianUserId;
  final String hostelId;
  final String roomNumber;
  final String inspectionDate;
  final String cleanliness;
  final String bedArrangement;
  final String propertyStorage;
  final String safety;
  final String findings;
  final String recommendations;

  Map<String, dynamic> toJson() => {
        'id': id,
        'guardianUserId': guardianUserId,
        'hostelId': hostelId,
        'roomNumber': roomNumber,
        'inspectionDate': inspectionDate,
        'cleanliness': cleanliness,
        'bedArrangement': bedArrangement,
        'propertyStorage': propertyStorage,
        'safety': safety,
        'findings': findings,
        'recommendations': recommendations,
      };

  factory RoomInspectionReport.fromJson(Map<String, dynamic> json) => RoomInspectionReport(
        id: json['id'] as String? ?? '',
        guardianUserId: json['guardianUserId'] as String? ?? '',
        hostelId: json['hostelId'] as String? ?? '',
        roomNumber: json['roomNumber'] as String? ?? '',
        inspectionDate: json['inspectionDate'] as String? ?? '',
        cleanliness: json['cleanliness'] as String? ?? '',
        bedArrangement: json['bedArrangement'] as String? ?? '',
        propertyStorage: json['propertyStorage'] as String? ?? '',
        safety: json['safety'] as String? ?? '',
        findings: json['findings'] as String? ?? '',
        recommendations: json['recommendations'] as String? ?? '',
      );
}

class WelfareNote {
  const WelfareNote({
    required this.id,
    required this.guardianUserId,
    required this.studentId,
    required this.studentName,
    required this.noteType,
    required this.description,
    required this.recordDate,
    required this.visibility,
  });

  final String id;
  final String guardianUserId;
  final String studentId;
  final String studentName;
  final String noteType;
  final String description;
  final String recordDate;
  final String visibility;

  Map<String, dynamic> toJson() => {
        'id': id,
        'guardianUserId': guardianUserId,
        'studentId': studentId,
        'studentName': studentName,
        'noteType': noteType,
        'description': description,
        'recordDate': recordDate,
        'visibility': visibility,
      };

  factory WelfareNote.fromJson(Map<String, dynamic> json) => WelfareNote(
        id: json['id'] as String? ?? '',
        guardianUserId: json['guardianUserId'] as String? ?? '',
        studentId: json['studentId'] as String? ?? '',
        studentName: json['studentName'] as String? ?? '',
        noteType: json['noteType'] as String? ?? '',
        description: json['description'] as String? ?? '',
        recordDate: json['recordDate'] as String? ?? '',
        visibility: json['visibility'] as String? ?? 'HEAD_BOARDING',
      );
}

class GuardianHealthReport {
  const GuardianHealthReport({
    required this.id,
    required this.guardianUserId,
    required this.studentId,
    required this.studentName,
    required this.symptoms,
    required this.reportDate,
    required this.actionTaken,
    required this.escalation,
  });

  final String id;
  final String guardianUserId;
  final String studentId;
  final String studentName;
  final String symptoms;
  final String reportDate;
  final String actionTaken;
  final String escalation;

  Map<String, dynamic> toJson() => {
        'id': id,
        'guardianUserId': guardianUserId,
        'studentId': studentId,
        'studentName': studentName,
        'symptoms': symptoms,
        'reportDate': reportDate,
        'actionTaken': actionTaken,
        'escalation': escalation,
      };

  factory GuardianHealthReport.fromJson(Map<String, dynamic> json) => GuardianHealthReport(
        id: json['id'] as String? ?? '',
        guardianUserId: json['guardianUserId'] as String? ?? '',
        studentId: json['studentId'] as String? ?? '',
        studentName: json['studentName'] as String? ?? '',
        symptoms: json['symptoms'] as String? ?? '',
        reportDate: json['reportDate'] as String? ?? '',
        actionTaken: json['actionTaken'] as String? ?? '',
        escalation: json['escalation'] as String? ?? 'NONE',
      );
}

class MissingStudentAlert {
  const MissingStudentAlert({
    required this.id,
    required this.guardianUserId,
    required this.studentId,
    required this.studentName,
    required this.session,
    required this.alertDate,
    required this.notifiedHead,
    required this.notifiedAdmin,
  });

  final String id;
  final String guardianUserId;
  final String studentId;
  final String studentName;
  final String session;
  final String alertDate;
  final bool notifiedHead;
  final bool notifiedAdmin;

  Map<String, dynamic> toJson() => {
        'id': id,
        'guardianUserId': guardianUserId,
        'studentId': studentId,
        'studentName': studentName,
        'session': session,
        'alertDate': alertDate,
        'notifiedHead': notifiedHead,
        'notifiedAdmin': notifiedAdmin,
      };

  factory MissingStudentAlert.fromJson(Map<String, dynamic> json) => MissingStudentAlert(
        id: json['id'] as String? ?? '',
        guardianUserId: json['guardianUserId'] as String? ?? '',
        studentId: json['studentId'] as String? ?? '',
        studentName: json['studentName'] as String? ?? '',
        session: json['session'] as String? ?? '',
        alertDate: json['alertDate'] as String? ?? '',
        notifiedHead: json['notifiedHead'] as bool? ?? true,
        notifiedAdmin: json['notifiedAdmin'] as bool? ?? true,
      );
}

class LeaveVerification {
  const LeaveVerification({
    required this.id,
    required this.leaveRequestId,
    required this.studentId,
    required this.verificationType,
    required this.verifiedAt,
    required this.verifiedBy,
  });

  final String id;
  final String leaveRequestId;
  final String studentId;
  final String verificationType;
  final String verifiedAt;
  final String verifiedBy;

  Map<String, dynamic> toJson() => {
        'id': id,
        'leaveRequestId': leaveRequestId,
        'studentId': studentId,
        'verificationType': verificationType,
        'verifiedAt': verifiedAt,
        'verifiedBy': verifiedBy,
      };

  factory LeaveVerification.fromJson(Map<String, dynamic> json) => LeaveVerification(
        id: json['id'] as String? ?? '',
        leaveRequestId: json['leaveRequestId'] as String? ?? '',
        studentId: json['studentId'] as String? ?? '',
        verificationType: json['verificationType'] as String? ?? '',
        verifiedAt: json['verifiedAt'] as String? ?? '',
        verifiedBy: json['verifiedBy'] as String? ?? '',
      );
}
