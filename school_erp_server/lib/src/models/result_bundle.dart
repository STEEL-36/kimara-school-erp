class SubjectResultScore {
  const SubjectResultScore({
    required this.subject,
    required this.score,
    required this.maxScore,
    required this.grade,
  });

  final String subject;
  final double score;
  final double maxScore;
  final String grade;

  Map<String, dynamic> toJson() => {
        'subject': subject,
        'score': score,
        'maxScore': maxScore,
        'grade': grade,
      };

  factory SubjectResultScore.fromJson(Map<String, dynamic> json) => SubjectResultScore(
        subject: json['subject'] as String? ?? '',
        score: (json['score'] as num?)?.toDouble() ?? 0,
        maxScore: (json['maxScore'] as num?)?.toDouble() ?? 100,
        grade: json['grade'] as String? ?? '',
      );
}

class StudentResult {
  const StudentResult({
    required this.studentId,
    required this.studentName,
    required this.totalMarks,
    required this.average,
    required this.grade,
    required this.position,
    required this.gpa,
    required this.division,
    this.subjectScores = const [],
    this.remark,
  });

  final String studentId;
  final String studentName;
  final double totalMarks;
  final double average;
  final String grade;
  final int position;
  final double gpa;
  final String division;
  final List<SubjectResultScore> subjectScores;
  final String? remark;

  Map<String, dynamic> toJson() => {
        'studentId': studentId,
        'studentName': studentName,
        'totalMarks': totalMarks,
        'average': average,
        'grade': grade,
        'position': position,
        'gpa': gpa,
        'division': division,
        'subjectScores': subjectScores.map((s) => s.toJson()).toList(),
        'remark': remark,
      };

  factory StudentResult.fromJson(Map<String, dynamic> json) => StudentResult(
        studentId: json['studentId'] as String? ?? '',
        studentName: json['studentName'] as String? ?? '',
        totalMarks: (json['totalMarks'] as num?)?.toDouble() ?? 0,
        average: (json['average'] as num?)?.toDouble() ?? 0,
        grade: json['grade'] as String? ?? '',
        position: (json['position'] as num?)?.toInt() ?? 0,
        gpa: (json['gpa'] as num?)?.toDouble() ?? 0,
        division: json['division'] as String? ?? '',
        subjectScores: (json['subjectScores'] as List<dynamic>? ?? [])
            .map((e) => SubjectResultScore.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList(),
        remark: json['remark'] as String?,
      );

  StudentResult copyWith({
    int? position,
    List<SubjectResultScore>? subjectScores,
    String? remark,
  }) =>
      StudentResult(
        studentId: studentId,
        studentName: studentName,
        totalMarks: totalMarks,
        average: average,
        grade: grade,
        position: position ?? this.position,
        gpa: gpa,
        division: division,
        subjectScores: subjectScores ?? this.subjectScores,
        remark: remark ?? this.remark,
      );
}

class ResultBundle {
  const ResultBundle({
    required this.id,
    required this.examName,
    required this.academicYear,
    required this.term,
    required this.className,
    required this.generatedAt,
    required this.results,
    this.streamName = '',
    this.reportType = 'TERM',
  });

  final String id;
  final String examName;
  final String academicYear;
  final String term;
  final String className;
  final String streamName;
  final String reportType;
  final String generatedAt;
  final List<StudentResult> results;

  Map<String, dynamic> toJson() => {
        'id': id,
        'examName': examName,
        'academicYear': academicYear,
        'term': term,
        'className': className,
        'streamName': streamName,
        'reportType': reportType,
        'generatedAt': generatedAt,
        'results': results.map((r) => r.toJson()).toList(),
      };

  factory ResultBundle.fromJson(Map<String, dynamic> json) => ResultBundle(
        id: json['id'] as String? ?? '',
        examName: json['examName'] as String? ?? '',
        academicYear: json['academicYear'] as String? ?? '',
        term: json['term'] as String? ?? '',
        className: json['className'] as String? ?? '',
        streamName: json['streamName'] as String? ?? '',
        reportType: json['reportType'] as String? ?? 'TERM',
        generatedAt: json['generatedAt'] as String? ?? '',
        results: (json['results'] as List<dynamic>? ?? [])
            .map((e) => StudentResult.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList(),
      );
}
