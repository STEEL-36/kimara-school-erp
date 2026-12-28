class PromotionCandidate {
  const PromotionCandidate({
    required this.id,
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
  final String studentName;
  final String currentClass;
  final String proposedClass;
  final double averageScore;
  final double attendancePercent;
  final double subjectPassRate;
  final String recommendation;
  final String status;

  factory PromotionCandidate.fromJson(Map<String, dynamic> json) => PromotionCandidate(
        id: json['id'] as String? ?? '',
        studentName: json['studentName'] as String? ?? '',
        currentClass: json['currentClass'] as String? ?? '',
        proposedClass: json['proposedClass'] as String? ?? '',
        averageScore: (json['averageScore'] as num?)?.toDouble() ?? 0,
        attendancePercent: (json['attendancePercent'] as num?)?.toDouble() ?? 0,
        subjectPassRate: (json['subjectPassRate'] as num?)?.toDouble() ?? 0,
        recommendation: json['recommendation'] as String? ?? 'PROMOTE',
        status: json['status'] as String? ?? 'AM_PENDING',
      );
}
