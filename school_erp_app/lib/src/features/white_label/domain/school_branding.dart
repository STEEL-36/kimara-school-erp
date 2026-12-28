class SchoolBranding {
  const SchoolBranding({
    required this.schoolId,
    required this.schoolName,
    this.shortName = '',
    this.logoUrl = '',
    this.faviconUrl = '',
    this.primaryColor = '#2563EB',
    this.secondaryColor = '#1E40AF',
    this.appName = '',
    this.appShortName = '',
    this.domain = '',
    this.emailFromName = '',
    this.emailAddress = '',
    this.smsSenderId = '',
    this.supportPhone = '',
    this.supportEmail = '',
    this.privacyPolicyUrl = '',
    this.termsUrl = '',
  });

  final String schoolId;
  final String schoolName;
  final String shortName;
  final String logoUrl;
  final String faviconUrl;
  final String primaryColor;
  final String secondaryColor;
  final String appName;
  final String appShortName;
  final String domain;
  final String emailFromName;
  final String emailAddress;
  final String smsSenderId;
  final String supportPhone;
  final String supportEmail;
  final String privacyPolicyUrl;
  final String termsUrl;

  String get displayName => appName.isNotEmpty ? appName : schoolName;

  factory SchoolBranding.fromJson(Map<String, dynamic> json) => SchoolBranding(
        schoolId: json['schoolId'] as String? ?? '',
        schoolName: json['schoolName'] as String? ?? '',
        shortName: json['shortName'] as String? ?? '',
        logoUrl: json['logoUrl'] as String? ?? json['logo'] as String? ?? '',
        faviconUrl: json['faviconUrl'] as String? ?? json['favicon'] as String? ?? '',
        primaryColor: json['primaryColor'] as String? ?? '#2563EB',
        secondaryColor: json['secondaryColor'] as String? ?? '#1E40AF',
        appName: json['appName'] as String? ?? '',
        appShortName: json['appShortName'] as String? ?? '',
        domain: json['domain'] as String? ?? '',
        emailFromName: json['emailFromName'] as String? ?? '',
        emailAddress: json['emailAddress'] as String? ?? '',
        smsSenderId: json['smsSenderId'] as String? ?? '',
        supportPhone: json['supportPhone'] as String? ?? '',
        supportEmail: json['supportEmail'] as String? ?? '',
        privacyPolicyUrl: json['privacyPolicyUrl'] as String? ?? '',
        termsUrl: json['termsUrl'] as String? ?? '',
      );

  Map<String, dynamic> toJson() => {
        'schoolName': schoolName,
        'shortName': shortName,
        'logo': logoUrl,
        'logoUrl': logoUrl,
        'favicon': faviconUrl,
        'primaryColor': primaryColor,
        'secondaryColor': secondaryColor,
        'appName': appName,
        'appShortName': appShortName,
        'domain': domain,
        'emailFromName': emailFromName,
        'emailAddress': emailAddress,
        'smsSenderId': smsSenderId,
        'supportPhone': supportPhone,
        'supportEmail': supportEmail,
        'privacyPolicyUrl': privacyPolicyUrl,
        'termsUrl': termsUrl,
      };
}

class SchoolDeploymentInfo {
  const SchoolDeploymentInfo({
    required this.deploymentType,
    this.deploymentTypeLabel = '',
    this.databaseName = '',
    this.storageProvider = '',
    this.active = true,
  });

  final String deploymentType;
  final String deploymentTypeLabel;
  final String databaseName;
  final String storageProvider;
  final bool active;

  factory SchoolDeploymentInfo.fromJson(Map<String, dynamic>? json) {
    if (json == null) {
      return const SchoolDeploymentInfo(deploymentType: 'SHARED', deploymentTypeLabel: 'Shared infrastructure');
    }
    return SchoolDeploymentInfo(
      deploymentType: json['deploymentType'] as String? ?? 'SHARED',
      deploymentTypeLabel: json['deploymentTypeLabel'] as String? ?? '',
      databaseName: json['databaseName'] as String? ?? '',
      storageProvider: json['storageProvider'] as String? ?? '',
      active: json['active'] as bool? ?? true,
    );
  }
}
