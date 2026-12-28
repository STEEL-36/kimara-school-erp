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

  factory MarkEntry.fromJson(Map<String, dynamic> json) => MarkEntry(
        studentId: json['studentId'] as String? ?? '',
        studentName: json['studentName'] as String? ?? '',
        score: (json['score'] as num?)?.toDouble(),
        maxScore: (json['maxScore'] as num?)?.toDouble() ?? 100,
      );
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
    this.entries = const [],
    this.rejectionReason,
    this.approvedBy,
    this.approvedAt,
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
  final String status;
  final List<MarkEntry> entries;
  final String? rejectionReason;
  final String? approvedBy;
  final String? approvedAt;
  final List<String> validationErrors;

  factory MarkSheet.fromJson(Map<String, dynamic> json) => MarkSheet(
        id: json['id'] as String? ?? '',
        examName: json['examName'] as String? ?? '',
        academicYear: json['academicYear'] as String? ?? '',
        term: json['term'] as String? ?? '',
        className: json['className'] as String? ?? '',
        streamName: json['streamName'] as String? ?? '',
        subject: json['subject'] as String? ?? '',
        teacherName: json['teacherName'] as String? ?? '',
        status: json['status'] as String? ?? 'SUBMITTED',
        entries: (json['entries'] as List<dynamic>? ?? [])
            .map((e) => MarkEntry.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList(),
        rejectionReason: json['rejectionReason'] as String?,
        approvedBy: json['approvedBy'] as String?,
        approvedAt: json['approvedAt'] as String?,
        validationErrors: (json['validationErrors'] as List<dynamic>? ?? []).cast<String>(),
      );

  bool get hasValidationErrors => validationErrors.isNotEmpty;
  bool get canApprove => status == 'AM_PENDING' && !hasValidationErrors;
}

abstract final class MarkSheetStatus {
  static const hodPending = 'HOD_PENDING';
  static const hodApproved = 'HOD_APPROVED';
  static const amPending = 'AM_PENDING';
  static const approved = 'APPROVED';
  static const published = 'PUBLISHED';
  static const rejected = 'REJECTED';
  static const returned = 'RETURNED';
  static const locked = 'LOCKED';

  static const labels = {
    'SUBMITTED': 'Submitted',
    hodPending: 'Awaiting HOD approval',
    hodApproved: 'HOD approved',
    amPending: 'Awaiting AM approval',
    approved: 'Approved',
    published: 'Published',
    rejected: 'Rejected',
    returned: 'Returned for correction',
    locked: 'Locked',
  };
}
