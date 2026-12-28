class PromotionCandidate {
  const PromotionCandidate({
    required this.id,
    required this.studentId,
    required this.studentName,
    required this.currentClass,
    required this.proposedClass,
    required this.averageScore,
    required this.attendancePercent,
    required this.subjectPassRate,
    required this.recommendation,
    required this.status,
  });

  final String id;
  final String studentId;
  final String studentName;
  final String currentClass;
  final String proposedClass;
  final double averageScore;
  final double attendancePercent;
  final double subjectPassRate;
  final String recommendation;
  final String status;

  Map<String, dynamic> toJson() => {
        'id': id,
        'studentId': studentId,
        'studentName': studentName,
        'currentClass': currentClass,
        'proposedClass': proposedClass,
        'averageScore': averageScore,
        'attendancePercent': attendancePercent,
        'subjectPassRate': subjectPassRate,
        'recommendation': recommendation,
        'status': status,
      };

  factory PromotionCandidate.fromJson(Map<String, dynamic> json) => PromotionCandidate(
        id: json['id'] as String? ?? '',
        studentId: json['studentId'] as String? ?? '',
        studentName: json['studentName'] as String? ?? '',
        currentClass: json['currentClass'] as String? ?? '',
        proposedClass: json['proposedClass'] as String? ?? '',
        averageScore: (json['averageScore'] as num?)?.toDouble() ?? 0,
        attendancePercent: (json['attendancePercent'] as num?)?.toDouble() ?? 0,
        subjectPassRate: (json['subjectPassRate'] as num?)?.toDouble() ?? 0,
        recommendation: json['recommendation'] as String? ?? 'PROMOTE',
        status: json['status'] as String? ?? 'AM_PENDING',
      );

  PromotionCandidate copyWith({String? status, String? recommendation}) => PromotionCandidate(
        id: id,
        studentId: studentId,
        studentName: studentName,
        currentClass: currentClass,
        proposedClass: proposedClass,
        averageScore: averageScore,
        attendancePercent: attendancePercent,
        subjectPassRate: subjectPassRate,
        recommendation: recommendation ?? this.recommendation,
        status: status ?? this.status,
      );
}

class ReportCard {
  const ReportCard({
    required this.id,
    required this.studentId,
    required this.studentName,
    required this.className,
    required this.term,
    required this.academicYear,
    required this.average,
    required this.grade,
    required this.position,
    required this.conductRating,
    required this.attendancePercent,
    required this.status,
    this.streamName = '',
    this.reportType = 'TERM',
    this.subjectPerformance = const [],
    this.teacherRemarks = '',
    this.resultBundleId = '',
    this.archivedAt,
    this.isArchive = false,
  });

  final String id;
  final String studentId;
  final String studentName;
  final String className;
  final String streamName;
  final String term;
  final String academicYear;
  final double average;
  final String grade;
  final int position;
  final String conductRating;
  final double attendancePercent;
  final String status;
  final String reportType;
  final List<Map<String, dynamic>> subjectPerformance;
  final String teacherRemarks;
  final String resultBundleId;
  final String? archivedAt;
  final bool isArchive;

  Map<String, dynamic> toJson() => {
        'id': id,
        'studentId': studentId,
        'studentName': studentName,
        'className': className,
        'streamName': streamName,
        'term': term,
        'academicYear': academicYear,
        'average': average,
        'grade': grade,
        'position': position,
        'conductRating': conductRating,
        'attendancePercent': attendancePercent,
        'status': status,
        'reportType': reportType,
        'subjectPerformance': subjectPerformance,
        'teacherRemarks': teacherRemarks,
        'resultBundleId': resultBundleId,
        'archivedAt': archivedAt,
        'isArchive': isArchive,
      };

  factory ReportCard.fromJson(Map<String, dynamic> json) => ReportCard(
        id: json['id'] as String? ?? '',
        studentId: json['studentId'] as String? ?? '',
        studentName: json['studentName'] as String? ?? '',
        className: json['className'] as String? ?? '',
        streamName: json['streamName'] as String? ?? '',
        term: json['term'] as String? ?? '',
        academicYear: json['academicYear'] as String? ?? '',
        average: (json['average'] as num?)?.toDouble() ?? 0,
        grade: json['grade'] as String? ?? '',
        position: (json['position'] as num?)?.toInt() ?? 0,
        conductRating: json['conductRating'] as String? ?? 'Good',
        attendancePercent: (json['attendancePercent'] as num?)?.toDouble() ?? 0,
        status: json['status'] as String? ?? 'DRAFT',
        reportType: json['reportType'] as String? ?? 'TERM',
        subjectPerformance: (json['subjectPerformance'] as List<dynamic>? ?? [])
            .map((e) => Map<String, dynamic>.from(e as Map))
            .toList(),
        teacherRemarks: json['teacherRemarks'] as String? ?? '',
        resultBundleId: json['resultBundleId'] as String? ?? '',
        archivedAt: json['archivedAt'] as String?,
        isArchive: json['isArchive'] as bool? ?? false,
      );

  ReportCard copyWith({
    String? status,
    String? archivedAt,
    bool? isArchive,
  }) =>
      ReportCard(
        id: id,
        studentId: studentId,
        studentName: studentName,
        className: className,
        streamName: streamName,
        term: term,
        academicYear: academicYear,
        average: average,
        grade: grade,
        position: position,
        conductRating: conductRating,
        attendancePercent: attendancePercent,
        status: status ?? this.status,
        reportType: reportType,
        subjectPerformance: subjectPerformance,
        teacherRemarks: teacherRemarks,
        resultBundleId: resultBundleId,
        archivedAt: archivedAt ?? this.archivedAt,
        isArchive: isArchive ?? this.isArchive,
      );
}

class AcademicAnnouncement {
  const AcademicAnnouncement({
    required this.id,
    required this.title,
    required this.body,
    required this.category,
    required this.channels,
    required this.status,
    required this.createdAt,
  });

  final String id;
  final String title;
  final String body;
  final String category;
  final List<String> channels;
  final String status;
  final String createdAt;

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'body': body,
        'category': category,
        'channels': channels,
        'status': status,
        'createdAt': createdAt,
      };

  factory AcademicAnnouncement.fromJson(Map<String, dynamic> json) => AcademicAnnouncement(
        id: json['id'] as String? ?? '',
        title: json['title'] as String? ?? '',
        body: json['body'] as String? ?? '',
        category: json['category'] as String? ?? 'GENERAL',
        channels: (json['channels'] as List<dynamic>? ?? []).cast<String>(),
        status: json['status'] as String? ?? 'DRAFT',
        createdAt: json['createdAt'] as String? ?? '',
      );

  AcademicAnnouncement copyWith({String? status}) => AcademicAnnouncement(
        id: id,
        title: title,
        body: body,
        category: category,
        channels: channels,
        status: status ?? this.status,
        createdAt: createdAt,
      );
}
