class CurriculumSubject {
  const CurriculumSubject({
    required this.id,
    required this.name,
    required this.code,
    required this.category,
    required this.subjectType,
  });

  final String id;
  final String name;
  final String code;
  final String category;
  final String subjectType;

  factory CurriculumSubject.fromJson(Map<String, dynamic> json) => CurriculumSubject(
        id: json['id'] as String? ?? '',
        name: json['name'] as String? ?? '',
        code: json['code'] as String? ?? '',
        category: json['category'] as String? ?? '',
        subjectType: json['subjectType'] as String? ?? 'COMPULSORY',
      );

  Map<String, dynamic> toJson() => {
        'name': name,
        'code': code,
        'category': category,
        'subjectType': subjectType,
      };
}

class SubjectAssignment {
  const SubjectAssignment({
    required this.id,
    required this.subjectName,
    required this.teacherName,
    required this.className,
    required this.streamName,
  });

  final String id;
  final String subjectName;
  final String teacherName;
  final String className;
  final String streamName;

  factory SubjectAssignment.fromJson(Map<String, dynamic> json) => SubjectAssignment(
        id: json['id'] as String? ?? '',
        subjectName: json['subjectName'] as String? ?? '',
        teacherName: json['teacherName'] as String? ?? '',
        className: json['className'] as String? ?? '',
        streamName: json['streamName'] as String? ?? '',
      );

  Map<String, dynamic> toJson() => {
        'subjectId': '',
        'subjectName': subjectName,
        'teacherName': teacherName,
        'className': className,
        'streamName': streamName,
      };
}

class TeacherAllocation {
  const TeacherAllocation({
    required this.id,
    required this.teacherName,
    required this.subjectName,
    required this.className,
    required this.streamName,
    required this.weeklyHours,
    required this.topicsCovered,
    required this.topicsTotal,
    required this.completionPercent,
    this.teacherId = '',
    this.subjectId = '',
    this.academicYear = '',
    this.term = '',
    this.status = 'ACTIVE',
    this.overrideReason,
  });

  final String id;
  final String teacherId;
  final String teacherName;
  final String subjectId;
  final String subjectName;
  final String className;
  final String streamName;
  final String academicYear;
  final String term;
  final int weeklyHours;
  final int topicsCovered;
  final int topicsTotal;
  final double completionPercent;
  final String status;
  final String? overrideReason;

  factory TeacherAllocation.fromJson(Map<String, dynamic> json) => TeacherAllocation(
        id: json['id'] as String? ?? '',
        teacherId: json['teacherId'] as String? ?? '',
        teacherName: json['teacherName'] as String? ?? '',
        subjectId: json['subjectId'] as String? ?? '',
        subjectName: json['subjectName'] as String? ?? '',
        className: json['className'] as String? ?? '',
        streamName: json['streamName'] as String? ?? '',
        academicYear: json['academicYear'] as String? ?? '',
        term: json['term'] as String? ?? '',
        weeklyHours: (json['weeklyHours'] as num?)?.toInt() ?? 0,
        topicsCovered: (json['topicsCovered'] as num?)?.toInt() ?? 0,
        topicsTotal: (json['topicsTotal'] as num?)?.toInt() ?? 0,
        completionPercent: (json['completionPercent'] as num?)?.toDouble() ?? 0,
        status: json['status'] as String? ?? 'ACTIVE',
        overrideReason: json['overrideReason'] as String?,
      );

  Map<String, dynamic> toJson() => {
        if (teacherId.isNotEmpty) 'teacherId': teacherId,
        'teacherName': teacherName,
        if (subjectId.isNotEmpty) 'subjectId': subjectId,
        'subjectName': subjectName,
        'className': className,
        'streamName': streamName,
        if (academicYear.isNotEmpty) 'academicYear': academicYear,
        if (term.isNotEmpty) 'term': term,
        'weeklyHours': weeklyHours,
        'topicsCovered': topicsCovered,
        'topicsTotal': topicsTotal,
        'status': status,
        if (overrideReason != null) 'overrideReason': overrideReason,
      };
}

abstract final class SubjectTypeLabels {
  static const labels = {
    'COMPULSORY': 'Compulsory',
    'OPTIONAL': 'Optional',
    'ELECTIVE': 'Elective',
  };
}
