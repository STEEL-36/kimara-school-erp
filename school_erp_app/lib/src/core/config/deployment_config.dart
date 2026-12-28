/// Runtime deployment flags.
abstract final class DeploymentConfig {
  static const singleInstitution = false;

  // —— Platform brand (Kimara = the ERP system, not a school) ——
  static const systemName = 'KIMARA ISLAMIC CENTRE';
  static const systemShortName = 'KIMARA';
  static const systemLogoAsset = 'assets/branding/kimara_logo.png';

  /// @deprecated Use [systemName].
  static const institutionName = systemName;

  /// @deprecated Use [systemLogoAsset].
  static const defaultLogoAsset = systemLogoAsset;

  /// No default school — platform accounts are not pinned to a tenant.
  static const institutionId = '';

  static const lowerSchoolId = '';
  static const secondarySchoolId = '';
}
