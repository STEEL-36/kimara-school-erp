import 'package:school_erp_server/src/models/school_branding.dart';
import 'package:school_erp_server/src/models/school_deployment.dart';
import 'package:school_erp_server/src/models/school_domain.dart';
import 'package:school_erp_server/src/models/school_theme.dart';

/// Aggregated white-label view for a school tenant.
class WhiteLabelConfiguration {
  const WhiteLabelConfiguration({
    required this.schoolId,
    this.branding,
    this.theme,
    this.deployment,
    this.domains = const [],
  });

  final String schoolId;
  final SchoolBranding? branding;
  final SchoolTheme? theme;
  final SchoolDeployment? deployment;
  final List<SchoolDomain> domains;

  String get primaryDomain =>
      domains.where((d) => d.isPrimary).map((d) => d.hostname).firstOrNull ??
      branding?.domain ??
      '';

  Map<String, dynamic> brandingStatus() => {
        'logoUploaded': branding?.hasLogo ?? false,
        'domainConfigured': (branding?.hasDomain ?? false) || domains.isNotEmpty,
        'themeConfigured': branding?.hasTheme ?? false,
        'splashConfigured': theme?.hasSplash ?? false,
        'mobileConfigured': theme?.hasMobileConfig ?? false,
      };

  Map<String, dynamic> toJson() => {
        'schoolId': schoolId,
        'branding': branding?.toJson(),
        'theme': theme?.toJson(),
        'deployment': deployment?.toJson(),
        'domains': domains.map((d) => d.toJson()).toList(),
        'primaryDomain': primaryDomain,
        'brandingStatus': brandingStatus(),
      };
}
