import 'package:school_erp_server/src/models/school_document_branding.dart';

/// Per-school white-label branding (database-driven).
class SchoolBranding {
  const SchoolBranding({
    required this.id,
    required this.schoolId,
    required this.schoolName,
    this.shortName = '',
    this.logoUrl = '',
    this.logoPrintBase64 = '',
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
    this.documentBranding = const SchoolDocumentBranding(),
    required this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String schoolId;
  final String schoolName;
  final String shortName;
  final String logoUrl;
  final String logoPrintBase64;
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
  final SchoolDocumentBranding documentBranding;
  final String createdAt;
  final String? updatedAt;

  bool get hasLogo => logoUrl.trim().isNotEmpty;
  bool get hasDomain => domain.trim().isNotEmpty;
  bool get hasTheme => primaryColor.trim().isNotEmpty;

  String get displayAppName => appName.trim().isNotEmpty ? appName : schoolName;

  Map<String, dynamic> toJson() => {
        'id': id,
        'schoolId': schoolId,
        'schoolName': schoolName,
        'shortName': shortName,
        'logo': logoUrl,
        'logoUrl': logoUrl,
        'logoPrintBase64': logoPrintBase64,
        'favicon': faviconUrl,
        'faviconUrl': faviconUrl,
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
        'documentBranding': documentBranding.toJson(),
        'createdAt': createdAt,
        'updatedAt': updatedAt,
        'hasLogo': hasLogo,
        'hasDomain': hasDomain,
        'hasTheme': hasTheme,
      };

  factory SchoolBranding.fromJson(Map<String, dynamic> json) => SchoolBranding(
        id: json['id'] as String? ?? '',
        schoolId: json['schoolId'] as String? ?? '',
        schoolName: json['schoolName'] as String? ?? '',
        shortName: json['shortName'] as String? ?? '',
        logoUrl: json['logoUrl'] as String? ?? json['logo'] as String? ?? '',
        logoPrintBase64: json['logoPrintBase64'] as String? ?? '',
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
        documentBranding: SchoolDocumentBranding.fromJson(
          json['documentBranding'] is Map ? Map<String, dynamic>.from(json['documentBranding'] as Map) : null,
        ),
        createdAt: json['createdAt'] as String? ?? DateTime.now().toUtc().toIso8601String(),
        updatedAt: json['updatedAt'] as String?,
      );

  SchoolBranding copyWith({
    String? schoolName,
    String? shortName,
    String? logoUrl,
    String? logoPrintBase64,
    String? faviconUrl,
    String? primaryColor,
    String? secondaryColor,
    String? appName,
    String? appShortName,
    String? domain,
    String? emailFromName,
    String? emailAddress,
    String? smsSenderId,
    String? supportPhone,
    String? supportEmail,
    String? privacyPolicyUrl,
    String? termsUrl,
    SchoolDocumentBranding? documentBranding,
    String? updatedAt,
  }) {
    return SchoolBranding(
      id: id,
      schoolId: schoolId,
      schoolName: schoolName ?? this.schoolName,
      shortName: shortName ?? this.shortName,
      logoUrl: logoUrl ?? this.logoUrl,
      logoPrintBase64: logoPrintBase64 ?? this.logoPrintBase64,
      faviconUrl: faviconUrl ?? this.faviconUrl,
      primaryColor: primaryColor ?? this.primaryColor,
      secondaryColor: secondaryColor ?? this.secondaryColor,
      appName: appName ?? this.appName,
      appShortName: appShortName ?? this.appShortName,
      domain: domain ?? this.domain,
      emailFromName: emailFromName ?? this.emailFromName,
      emailAddress: emailAddress ?? this.emailAddress,
      smsSenderId: smsSenderId ?? this.smsSenderId,
      supportPhone: supportPhone ?? this.supportPhone,
      supportEmail: supportEmail ?? this.supportEmail,
      privacyPolicyUrl: privacyPolicyUrl ?? this.privacyPolicyUrl,
      termsUrl: termsUrl ?? this.termsUrl,
      documentBranding: documentBranding ?? this.documentBranding,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
