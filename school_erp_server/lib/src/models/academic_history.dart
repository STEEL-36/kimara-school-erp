/// Immutable academic snapshot stored in `academic_records` (`ACADEMIC_HISTORY`).
class SubjectScoreSnapshot {
  const SubjectScoreSnapshot({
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

  factory SubjectScoreSnapshot.fromJson(Map<String, dynamic> json) => SubjectScoreSnapshot(
        subject: json['subject'] as String? ?? '',
        score: (json['score'] as num?)?.toDouble() ?? 0,
        maxScore: (json['maxScore'] as num?)?.toDouble() ?? 100,
        grade: json['grade'] as String? ?? '',
      );
}

class StudentAcademicSnapshot {
  const StudentAcademicSnapshot({
    required this.id,
    required this.studentId,
    required this.studentName,
    required this.academicYear,
    required this.term,
    required this.className,
    required this.streamName,
    required this.average,
    required this.grade,
    required this.position,
    required this.subjects,
    required this.snapshotType,
    required this.capturedAt,
    this.remark,
    this.reportCardId,
  });

  final String id;
  final String studentId;
  final String studentName;
  final String academicYear;
  final String term;
  final String className;
  final String streamName;
  final double average;
  final String grade;
  final int position;
  final List<SubjectScoreSnapshot> subjects;
  final String snapshotType;
  final String capturedAt;
  final String? remark;
  final String? reportCardId;

  Map<String, dynamic> toJson() => {
        'id': id,
        'studentId': studentId,
        'studentName': studentName,
        'academicYear': academicYear,
        'term': term,
        'className': className,
        'streamName': streamName,
        'average': average,
        'grade': grade,
        'position': position,
        'subjects': subjects.map((s) => s.toJson()).toList(),
        'snapshotType': snapshotType,
        'capturedAt': capturedAt,
        'remark': remark,
        'reportCardId': reportCardId,
      };

  factory StudentAcademicSnapshot.fromJson(Map<String, dynamic> json) => StudentAcademicSnapshot(
        id: json['id'] as String? ?? '',
        studentId: json['studentId'] as String? ?? '',
        studentName: json['studentName'] as String? ?? '',
        academicYear: json['academicYear'] as String? ?? '',
        term: json['term'] as String? ?? '',
        className: json['className'] as String? ?? '',
        streamName: json['streamName'] as String? ?? '',
        average: (json['average'] as num?)?.toDouble() ?? 0,
        grade: json['grade'] as String? ?? '',
        position: (json['position'] as num?)?.toInt() ?? 0,
        subjects: (json['subjects'] as List<dynamic>? ?? [])
            .map((e) => SubjectScoreSnapshot.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList(),
        snapshotType: json['snapshotType'] as String? ?? 'TERM_RESULT',
        capturedAt: json['capturedAt'] as String? ?? '',
        remark: json['remark'] as String?,
        reportCardId: json['reportCardId'] as String?,
      );
}
