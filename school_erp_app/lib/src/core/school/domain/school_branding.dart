class SchoolBranding {
  const SchoolBranding({
    required this.schoolId,
    required this.appName,
    this.logoUrl = '',
    this.faviconUrl = '',
    this.primaryColor = '#2563EB',
    this.secondaryColor = '#1E40AF',
    this.supportEmail = '',
    this.supportPhone = '',
    this.domain = '',
  });

  final String schoolId;
  final String appName;
  final String logoUrl;
  final String faviconUrl;
  final String primaryColor;
  final String secondaryColor;
  final String supportEmail;
  final String supportPhone;
  final String domain;

  String get displayAppName => appName.isNotEmpty ? appName : '';

  factory SchoolBranding.fromJson(Map<String, dynamic> json) => SchoolBranding(
        schoolId: json['schoolId'] as String? ?? '',
        appName: json['appName'] as String? ?? json['schoolName'] as String? ?? '',
        logoUrl: json['logoUrl'] as String? ?? json['logo'] as String? ?? '',
        faviconUrl: json['faviconUrl'] as String? ?? json['favicon'] as String? ?? '',
        primaryColor: json['primaryColor'] as String? ?? '#2563EB',
        secondaryColor: json['secondaryColor'] as String? ?? '#1E40AF',
        supportEmail: json['supportEmail'] as String? ?? '',
        supportPhone: json['supportPhone'] as String? ?? '',
        domain: json['domain'] as String? ?? '',
      );
}
