class ClassTeacherAssignment {
  const ClassTeacherAssignment({
    required this.userId,
    required this.teacherName,
    required this.className,
    required this.streamName,
    required this.classLabel,
  });

  final String userId;
  final String teacherName;
  final String className;
  final String streamName;
  final String classLabel;

  factory ClassTeacherAssignment.fromJson(Map<String, dynamic> json) => ClassTeacherAssignment(
        userId: json['userId'] as String? ?? '',
        teacherName: json['teacherName'] as String? ?? '',
        className: json['className'] as String? ?? '',
        streamName: json['streamName'] as String? ?? '',
        classLabel: json['classLabel'] as String? ?? '',
      );
}

class ClassStudent {
  const ClassStudent({
    required this.id,
    required this.fullName,
    required this.admissionNo,
    required this.gender,
    required this.className,
    required this.streamName,
    required this.studentStatus,
    this.fatherPhone,
    this.motherPhone,
    this.guardianEmail,
  });

  final String id;
  final String fullName;
  final String admissionNo;
  final String gender;
  final String className;
  final String streamName;
  final String studentStatus;
  final String? fatherPhone;
  final String? motherPhone;
  final String? guardianEmail;

  factory ClassStudent.fromJson(Map<String, dynamic> json) => ClassStudent(
        id: json['id'] as String? ?? '',
        fullName: json['fullName'] as String? ?? '',
        admissionNo: json['admissionNo'] as String? ?? '',
        gender: json['gender'] as String? ?? '',
        className: json['className'] as String? ?? '',
        streamName: json['streamName'] as String? ?? '',
        studentStatus: json['studentStatus'] as String? ?? 'ACTIVE',
        fatherPhone: json['fatherPhone'] as String?,
        motherPhone: json['motherPhone'] as String?,
        guardianEmail: json['guardianEmail'] as String?,
      );
}

class ClassDisciplineRecord {
  const ClassDisciplineRecord({
    required this.id,
    required this.studentId,
    required this.studentName,
    required this.incidentDate,
    required this.incidentType,
    required this.description,
    required this.actionTaken,
    this.followUpNotes,
  });

  final String id;
  final String studentId;
  final String studentName;
  final String incidentDate;
  final String incidentType;
  final String description;
  final String actionTaken;
  final String? followUpNotes;

  factory ClassDisciplineRecord.fromJson(Map<String, dynamic> json) => ClassDisciplineRecord(
        id: json['id'] as String? ?? '',
        studentId: json['studentId'] as String? ?? '',
        studentName: json['studentName'] as String? ?? '',
        incidentDate: json['incidentDate'] as String? ?? '',
        incidentType: json['incidentType'] as String? ?? 'MISCONDUCT',
        description: json['description'] as String? ?? '',
        actionTaken: json['actionTaken'] as String? ?? '',
        followUpNotes: json['followUpNotes'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'studentId': studentId,
        'studentName': studentName,
        'incidentDate': incidentDate,
        'incidentType': incidentType,
        'description': description,
        'actionTaken': actionTaken,
        'followUpNotes': followUpNotes,
      };
}

class ReportCardRemark {
  const ReportCardRemark({
    required this.id,
    required this.studentId,
    required this.studentName,
    required this.term,
    required this.remark,
    required this.category,
    required this.status,
  });

  final String id;
  final String studentId;
  final String studentName;
  final String term;
  final String remark;
  final String category;
  final String status;

  factory ReportCardRemark.fromJson(Map<String, dynamic> json) => ReportCardRemark(
        id: json['id'] as String? ?? '',
        studentId: json['studentId'] as String? ?? '',
        studentName: json['studentName'] as String? ?? '',
        term: json['term'] as String? ?? '',
        remark: json['remark'] as String? ?? '',
        category: json['category'] as String? ?? 'GENERAL',
        status: json['status'] as String? ?? 'DRAFT',
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'studentId': studentId,
        'studentName': studentName,
        'term': term,
        'remark': remark,
        'category': category,
        'status': status,
      };
}

class PromotionRecommendation {
  const PromotionRecommendation({
    required this.id,
    required this.studentId,
    required this.studentName,
    required this.recommendation,
    required this.remarks,
    required this.status,
  });

  final String id;
  final String studentId;
  final String studentName;
  final String recommendation;
  final String remarks;
  final String status;

  factory PromotionRecommendation.fromJson(Map<String, dynamic> json) => PromotionRecommendation(
        id: json['id'] as String? ?? '',
        studentId: json['studentId'] as String? ?? '',
        studentName: json['studentName'] as String? ?? '',
        recommendation: json['recommendation'] as String? ?? 'PROMOTE',
        remarks: json['remarks'] as String? ?? '',
        status: json['status'] as String? ?? 'DRAFT',
      );

  Map<String, dynamic> toJson() => {
        'studentId': studentId,
        'studentName': studentName,
        'recommendation': recommendation,
        'remarks': remarks,
      };
}

class ParentNotice {
  const ParentNotice({
    required this.id,
    required this.studentName,
    required this.subject,
    required this.message,
    required this.channel,
    required this.status,
    required this.createdAt,
  });

  final String id;
  final String studentName;
  final String subject;
  final String message;
  final String channel;
  final String status;
  final String createdAt;

  factory ParentNotice.fromJson(Map<String, dynamic> json) => ParentNotice(
        id: json['id'] as String? ?? '',
        studentName: json['studentName'] as String? ?? '',
        subject: json['subject'] as String? ?? '',
        message: json['message'] as String? ?? '',
        channel: json['channel'] as String? ?? 'SMS',
        status: json['status'] as String? ?? 'DRAFT',
        createdAt: json['createdAt'] as String? ?? '',
      );

  Map<String, dynamic> toJson() => {
        'studentName': studentName,
        'subject': subject,
        'message': message,
        'channel': channel,
      };
}

class WelfareCase {
  const WelfareCase({
    required this.id,
    required this.studentId,
    required this.studentName,
    required this.issueType,
    required this.notes,
    required this.status,
  });

  final String id;
  final String studentId;
  final String studentName;
  final String issueType;
  final String notes;
  final String status;

  factory WelfareCase.fromJson(Map<String, dynamic> json) => WelfareCase(
        id: json['id'] as String? ?? '',
        studentId: json['studentId'] as String? ?? '',
        studentName: json['studentName'] as String? ?? '',
        issueType: json['issueType'] as String? ?? '',
        notes: json['notes'] as String? ?? '',
        status: json['status'] as String? ?? 'OPEN',
      );

  Map<String, dynamic> toJson() => {
        'studentId': studentId,
        'studentName': studentName,
        'issueType': issueType,
        'notes': notes,
      };
}
