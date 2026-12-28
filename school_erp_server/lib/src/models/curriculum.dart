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

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'code': code,
        'category': category,
        'subjectType': subjectType,
      };

  factory CurriculumSubject.fromJson(Map<String, dynamic> json) => CurriculumSubject(
        id: json['id'] as String? ?? '',
        name: json['name'] as String? ?? '',
        code: json['code'] as String? ?? '',
        category: json['category'] as String? ?? 'Sciences',
        subjectType: json['subjectType'] as String? ?? 'COMPULSORY',
      );
}

class SubjectAssignment {
  const SubjectAssignment({
    required this.id,
    required this.subjectId,
    required this.subjectName,
    required this.teacherName,
    required this.className,
    required this.streamName,
  });

  final String id;
  final String subjectId;
  final String subjectName;
  final String teacherName;
  final String className;
  final String streamName;

  Map<String, dynamic> toJson() => {
        'id': id,
        'subjectId': subjectId,
        'subjectName': subjectName,
        'teacherName': teacherName,
        'className': className,
        'streamName': streamName,
      };

  factory SubjectAssignment.fromJson(Map<String, dynamic> json) => SubjectAssignment(
        id: json['id'] as String? ?? '',
        subjectId: json['subjectId'] as String? ?? '',
        subjectName: json['subjectName'] as String? ?? '',
        teacherName: json['teacherName'] as String? ?? '',
        className: json['className'] as String? ?? '',
        streamName: json['streamName'] as String? ?? '',
      );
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
  final String status;
  final String? overrideReason;

  double get completionPercent => topicsTotal == 0 ? 0 : (topicsCovered / topicsTotal) * 100;

  Map<String, dynamic> toJson() => {
        'id': id,
        'teacherId': teacherId,
        'teacherName': teacherName,
        'subjectId': subjectId,
        'subjectName': subjectName,
        'className': className,
        'streamName': streamName,
        'academicYear': academicYear,
        'term': term,
        'weeklyHours': weeklyHours,
        'topicsCovered': topicsCovered,
        'topicsTotal': topicsTotal,
        'status': status,
        if (overrideReason != null) 'overrideReason': overrideReason,
        'completionPercent': completionPercent,
      };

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
        status: json['status'] as String? ?? 'ACTIVE',
        overrideReason: json['overrideReason'] as String?,
      );

  TeacherAllocation copyWith({int? topicsCovered, String? status, String? overrideReason}) => TeacherAllocation(
        id: id,
        teacherId: teacherId,
        teacherName: teacherName,
        subjectId: subjectId,
        subjectName: subjectName,
        className: className,
        streamName: streamName,
        academicYear: academicYear,
        term: term,
        weeklyHours: weeklyHours,
        topicsCovered: topicsCovered ?? this.topicsCovered,
        topicsTotal: topicsTotal,
        status: status ?? this.status,
        overrideReason: overrideReason ?? this.overrideReason,
      );
}

/// Grouped subjects for electives / combined papers (e.g. Sciences, Languages).
class SubjectGroup {
  const SubjectGroup({
    required this.id,
    required this.name,
    required this.className,
    required this.streamName,
    required this.subjectIds,
    this.academicUnit = '',
    this.description = '',
  });

  final String id;
  final String name;
  final String className;
  final String streamName;
  final List<String> subjectIds;
  final String academicUnit;
  final String description;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'className': className,
        'streamName': streamName,
        'subjectIds': subjectIds,
        'academicUnit': academicUnit,
        'description': description,
      };

  factory SubjectGroup.fromJson(Map<String, dynamic> json) => SubjectGroup(
        id: json['id'] as String? ?? '',
        name: json['name'] as String? ?? '',
        className: json['className'] as String? ?? '',
        streamName: json['streamName'] as String? ?? '',
        subjectIds: (json['subjectIds'] as List?)?.map((e) => '$e').toList() ?? const [],
        academicUnit: json['academicUnit'] as String? ?? '',
        description: json['description'] as String? ?? '',
      );
}
