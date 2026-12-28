class ReportCard {
  const ReportCard({
    required this.id,
    required this.studentName,
    required this.className,
    required this.term,
    required this.average,
    required this.grade,
    required this.position,
    required this.conductRating,
    required this.attendancePercent,
    required this.status,
  });

  final String id;
  final String studentName;
  final String className;
  final String term;
  final double average;
  final String grade;
  final int position;
  final String conductRating;
  final double attendancePercent;
  final String status;

  factory ReportCard.fromJson(Map<String, dynamic> json) => ReportCard(
        id: json['id'] as String? ?? '',
        studentName: json['studentName'] as String? ?? '',
        className: json['className'] as String? ?? '',
        term: json['term'] as String? ?? '',
        average: (json['average'] as num?)?.toDouble() ?? 0,
        grade: json['grade'] as String? ?? '',
        position: (json['position'] as num?)?.toInt() ?? 0,
        conductRating: json['conductRating'] as String? ?? '',
        attendancePercent: (json['attendancePercent'] as num?)?.toDouble() ?? 0,
        status: json['status'] as String? ?? 'DRAFT',
      );
}
