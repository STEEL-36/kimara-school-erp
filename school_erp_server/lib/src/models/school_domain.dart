class SchoolDomain {
  const SchoolDomain({
    required this.id,
    required this.schoolId,
    required this.hostname,
    this.isPrimary = false,
    this.verified = false,
    this.sslEnabled = false,
    required this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String schoolId;
  final String hostname;
  final bool isPrimary;
  final bool verified;
  final bool sslEnabled;
  final String createdAt;
  final String? updatedAt;

  Map<String, dynamic> toJson() => {
        'id': id,
        'schoolId': schoolId,
        'hostname': hostname,
        'isPrimary': isPrimary,
        'verified': verified,
        'sslEnabled': sslEnabled,
        'createdAt': createdAt,
        'updatedAt': updatedAt,
      };

  factory SchoolDomain.fromJson(Map<String, dynamic> json) => SchoolDomain(
        id: json['id'] as String? ?? '',
        schoolId: json['schoolId'] as String? ?? '',
        hostname: json['hostname'] as String? ?? '',
        isPrimary: json['isPrimary'] as bool? ?? false,
        verified: json['verified'] as bool? ?? false,
        sslEnabled: json['sslEnabled'] as bool? ?? false,
        createdAt: json['createdAt'] as String? ?? DateTime.now().toUtc().toIso8601String(),
        updatedAt: json['updatedAt'] as String?,
      );
}
