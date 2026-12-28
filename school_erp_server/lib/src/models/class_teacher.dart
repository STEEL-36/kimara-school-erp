class ClassTeacherAssignment {
  const ClassTeacherAssignment({
    required this.userId,
    required this.teacherName,
    required this.className,
    required this.streamName,
  });

  final String userId;
  final String teacherName;
  final String className;
  final String streamName;

  Map<String, dynamic> toJson() => {
        'userId': userId,
        'teacherName': teacherName,
        'className': className,
        'streamName': streamName,
        'classLabel': '$className $streamName',
      };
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

  Map<String, dynamic> toJson() => {
        'id': id,
        'studentId': studentId,
        'studentName': studentName,
        'term': term,
        'remark': remark,
        'category': category,
        'status': status,
      };

  factory ReportCardRemark.fromJson(Map<String, dynamic> json) => ReportCardRemark(
        id: json['id'] as String? ?? '',
        studentId: json['studentId'] as String? ?? '',
        studentName: json['studentName'] as String? ?? '',
        term: json['term'] as String? ?? '',
        remark: json['remark'] as String? ?? '',
        category: json['category'] as String? ?? 'GENERAL',
        status: json['status'] as String? ?? 'DRAFT',
      );

  ReportCardRemark copyWith({String? status, String? remark}) => ReportCardRemark(
        id: id,
        studentId: studentId,
        studentName: studentName,
        term: term,
        remark: remark ?? this.remark,
        category: category,
        status: status ?? this.status,
      );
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

  Map<String, dynamic> toJson() => {
        'id': id,
        'studentId': studentId,
        'studentName': studentName,
        'recommendation': recommendation,
        'remarks': remarks,
        'status': status,
      };

  factory PromotionRecommendation.fromJson(Map<String, dynamic> json) => PromotionRecommendation(
        id: json['id'] as String? ?? '',
        studentId: json['studentId'] as String? ?? '',
        studentName: json['studentName'] as String? ?? '',
        recommendation: json['recommendation'] as String? ?? 'PROMOTE',
        remarks: json['remarks'] as String? ?? '',
        status: json['status'] as String? ?? 'DRAFT',
      );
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

  Map<String, dynamic> toJson() => {
        'id': id,
        'studentName': studentName,
        'subject': subject,
        'message': message,
        'channel': channel,
        'status': status,
        'createdAt': createdAt,
      };

  factory ParentNotice.fromJson(Map<String, dynamic> json) => ParentNotice(
        id: json['id'] as String? ?? '',
        studentName: json['studentName'] as String? ?? '',
        subject: json['subject'] as String? ?? '',
        message: json['message'] as String? ?? '',
        channel: json['channel'] as String? ?? 'SMS',
        status: json['status'] as String? ?? 'DRAFT',
        createdAt: json['createdAt'] as String? ?? '',
      );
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

  Map<String, dynamic> toJson() => {
        'id': id,
        'studentId': studentId,
        'studentName': studentName,
        'issueType': issueType,
        'notes': notes,
        'status': status,
      };

  factory WelfareCase.fromJson(Map<String, dynamic> json) => WelfareCase(
        id: json['id'] as String? ?? '',
        studentId: json['studentId'] as String? ?? '',
        studentName: json['studentName'] as String? ?? '',
        issueType: json['issueType'] as String? ?? '',
        notes: json['notes'] as String? ?? '',
        status: json['status'] as String? ?? 'OPEN',
      );
}

class ClassAttendanceRecord {
  const ClassAttendanceRecord({
    required this.studentId,
    required this.studentName,
    required this.date,
    required this.status,
  });

  final String studentId;
  final String studentName;
  final String date;
  final String status;

  Map<String, dynamic> toJson() => {
        'studentId': studentId,
        'studentName': studentName,
        'date': date,
        'status': status,
      };
}
