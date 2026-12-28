class StudentResult {
  const StudentResult({
    required this.studentName,
    required this.average,
    required this.grade,
    required this.position,
    required this.gpa,
    required this.division,
  });

  final String studentName;
  final double average;
  final String grade;
  final int position;
  final double gpa;
  final String division;

  factory StudentResult.fromJson(Map<String, dynamic> json) => StudentResult(
        studentName: json['studentName'] as String? ?? '',
        average: (json['average'] as num?)?.toDouble() ?? 0,
        grade: json['grade'] as String? ?? '',
        position: (json['position'] as num?)?.toInt() ?? 0,
        gpa: (json['gpa'] as num?)?.toDouble() ?? 0,
        division: json['division'] as String? ?? '',
      );
}

class ResultBundle {
  const ResultBundle({
    required this.id,
    required this.examName,
    required this.className,
    required this.term,
    required this.academicYear,
    required this.generatedAt,
    required this.results,
  });

  final String id;
  final String examName;
  final String className;
  final String term;
  final String academicYear;
  final String generatedAt;
  final List<StudentResult> results;

  factory ResultBundle.fromJson(Map<String, dynamic> json) => ResultBundle(
        id: json['id'] as String? ?? '',
        examName: json['examName'] as String? ?? '',
        className: json['className'] as String? ?? '',
        term: json['term'] as String? ?? '',
        academicYear: json['academicYear'] as String? ?? '',
        generatedAt: json['generatedAt'] as String? ?? '',
        results: (json['results'] as List<dynamic>? ?? [])
            .map((e) => StudentResult.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList(),
      );
}
