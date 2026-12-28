class MarkEntry {
  const MarkEntry({
    required this.studentId,
    required this.studentName,
    this.score,
    required this.maxScore,
  });

  final String studentId;
  final String studentName;
  final double? score;
  final double maxScore;

  Map<String, dynamic> toJson() => {
        'studentId': studentId,
        'studentName': studentName,
        'score': score,
        'maxScore': maxScore,
      };

  factory MarkEntry.fromJson(Map<String, dynamic> json) => MarkEntry(
        studentId: json['studentId'] as String? ?? '',
        studentName: json['studentName'] as String? ?? '',
        score: (json['score'] as num?)?.toDouble(),
        maxScore: (json['maxScore'] as num?)?.toDouble() ?? 100,
      );
}

class MarkSheetQuery {
  const MarkSheetQuery({
    this.status,
    this.academicYear,
    this.term,
    this.className,
    this.streamName,
    this.subject,
    this.teacherName,
    this.studentId,
  });

  final String? status;
  final String? academicYear;
  final String? term;
  final String? className;
  final String? streamName;
  final String? subject;
  final String? teacherName;
  final String? studentId;
}

abstract final class MarkSheetStatus {
  static const draft = 'DRAFT';
  static const submitted = 'SUBMITTED';
  static const hodPending = 'HOD_PENDING';
  static const hodApproved = 'HOD_APPROVED';
  static const amPending = 'AM_PENDING';
  static const approved = 'APPROVED';
  static const published = 'PUBLISHED';
  static const rejected = 'REJECTED';
  static const returned = 'RETURNED';
  static const locked = 'LOCKED';
}

class MarkSheet {
  const MarkSheet({
    required this.id,
    required this.examName,
    required this.academicYear,
    required this.term,
    required this.className,
    required this.subject,
    required this.teacherName,
    required this.status,
    this.streamName = '',
    this.assessmentId = '',
    this.examinationId = '',
    this.teacherUserId = '',
    this.entries = const [],
    this.rejectionReason,
    this.approvedBy,
    this.approvedAt,
    this.submittedAt,
    this.submittedBy,
    this.validationErrors = const [],
  });

  final String id;
  final String examName;
  final String academicYear;
  final String term;
  final String className;
  final String streamName;
  final String subject;
  final String teacherName;
  final String teacherUserId;
  final String assessmentId;
  final String examinationId;
  final String status;
  final List<MarkEntry> entries;
  final String? rejectionReason;
  final String? approvedBy;
  final String? approvedAt;
  final String? submittedAt;
  final String? submittedBy;
  final List<String> validationErrors;

  Map<String, dynamic> toJson() => {
        'id': id,
        'examName': examName,
        'academicYear': academicYear,
        'term': term,
        'className': className,
        'streamName': streamName,
        'subject': subject,
        'teacherName': teacherName,
        'teacherUserId': teacherUserId,
        'assessmentId': assessmentId,
        'examinationId': examinationId,
        'status': status,
        'entries': entries.map((e) => e.toJson()).toList(),
        'rejectionReason': rejectionReason,
        'approvedBy': approvedBy,
        'approvedAt': approvedAt,
        'submittedAt': submittedAt,
        'submittedBy': submittedBy,
        'validationErrors': validationErrors,
      };

  factory MarkSheet.fromJson(Map<String, dynamic> json) => MarkSheet(
        id: json['id'] as String? ?? '',
        examName: json['examName'] as String? ?? '',
        academicYear: json['academicYear'] as String? ?? '',
        term: json['term'] as String? ?? '',
        className: json['className'] as String? ?? '',
        streamName: json['streamName'] as String? ?? '',
        subject: json['subject'] as String? ?? '',
        teacherName: json['teacherName'] as String? ?? '',
        teacherUserId: json['teacherUserId'] as String? ?? '',
        assessmentId: json['assessmentId'] as String? ?? '',
        examinationId: json['examinationId'] as String? ?? '',
        status: json['status'] as String? ?? MarkSheetStatus.submitted,
        entries: (json['entries'] as List<dynamic>? ?? [])
            .map((e) => MarkEntry.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList(),
        rejectionReason: json['rejectionReason'] as String?,
        approvedBy: json['approvedBy'] as String?,
        approvedAt: json['approvedAt'] as String?,
        submittedAt: json['submittedAt'] as String?,
        submittedBy: json['submittedBy'] as String?,
        validationErrors: (json['validationErrors'] as List<dynamic>? ?? []).cast<String>(),
      );

  MarkSheet copyWith({
    String? status,
    String? rejectionReason,
    String? approvedBy,
    String? approvedAt,
    List<MarkEntry>? entries,
    List<String>? validationErrors,
    String? submittedAt,
    String? submittedBy,
  }) =>
      MarkSheet(
        id: id,
        examName: examName,
        academicYear: academicYear,
        term: term,
        className: className,
        streamName: streamName,
        subject: subject,
        teacherName: teacherName,
        teacherUserId: teacherUserId,
        assessmentId: assessmentId,
        examinationId: examinationId,
        status: status ?? this.status,
        entries: entries ?? this.entries,
        rejectionReason: rejectionReason ?? this.rejectionReason,
        approvedBy: approvedBy ?? this.approvedBy,
        approvedAt: approvedAt ?? this.approvedAt,
        submittedAt: submittedAt ?? this.submittedAt,
        submittedBy: submittedBy ?? this.submittedBy,
        validationErrors: validationErrors ?? this.validationErrors,
      );

  bool matchesQuery(MarkSheetQuery query) {
    if (query.status != null && status != query.status) return false;
    if (query.academicYear != null &&
        query.academicYear!.isNotEmpty &&
        academicYear != query.academicYear) {
      return false;
    }
    if (query.term != null && query.term!.isNotEmpty && term != query.term) return false;
    if (query.className != null && query.className!.isNotEmpty && className != query.className) {
      return false;
    }
    if (query.streamName != null && query.streamName!.isNotEmpty && streamName != query.streamName) {
      return false;
    }
    if (query.subject != null && query.subject!.isNotEmpty && subject != query.subject) return false;
    if (query.teacherName != null &&
        query.teacherName!.isNotEmpty &&
        teacherName != query.teacherName) {
      return false;
    }
    if (query.studentId != null && query.studentId!.isNotEmpty) {
      final hasStudent = entries.any((e) => e.studentId == query.studentId);
      if (!hasStudent) return false;
    }
    return true;
  }
}
