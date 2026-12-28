/// School doctor review for medical leave requests.
class MedicalLeaveReview {
  const MedicalLeaveReview({
    required this.id,
    required this.schoolId,
    required this.leaveRequestId,
    required this.doctorUserId,
    required this.findings,
    required this.recommendation,
    this.medicalReportUrl = '',
    this.escalate = false,
    required this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String schoolId;
  final String leaveRequestId;
  final String doctorUserId;
  final String findings;
  /// APPROVE | REJECT | ESCALATE
  final String recommendation;
  final String medicalReportUrl;
  final bool escalate;
  final String createdAt;
  final String? updatedAt;

  Map<String, dynamic> toJson() => {
        'id': id,
        'schoolId': schoolId,
        'leaveRequestId': leaveRequestId,
        'doctorUserId': doctorUserId,
        'findings': findings,
        'recommendation': recommendation,
        'medicalReportUrl': medicalReportUrl,
        'escalate': escalate,
        'createdAt': createdAt,
        'updatedAt': updatedAt,
      };

  factory MedicalLeaveReview.fromJson(Map<String, dynamic> json) => MedicalLeaveReview(
        id: json['id'] as String? ?? '',
        schoolId: json['schoolId'] as String? ?? '',
        leaveRequestId: json['leaveRequestId'] as String? ?? '',
        doctorUserId: json['doctorUserId'] as String? ?? '',
        findings: json['findings'] as String? ?? '',
        recommendation: json['recommendation'] as String? ?? 'ESCALATE',
        medicalReportUrl: json['medicalReportUrl'] as String? ?? '',
        escalate: json['escalate'] as bool? ?? false,
        createdAt: json['createdAt'] as String? ?? DateTime.now().toUtc().toIso8601String(),
        updatedAt: json['updatedAt'] as String?,
      );
}
