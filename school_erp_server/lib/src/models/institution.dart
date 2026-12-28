/// Platform vs school identifiers (multi-school deployment).
abstract final class Institution {
  /// Legacy combined institution — migrated to [lowerSchoolId] / [secondarySchoolId].
  static const legacySchoolId = 'sch-1';

  static const lowerSchoolId = 'sch-chalinze-lower';
  static const secondarySchoolId = 'sch-chalinze-secondary';

  /// Default school id for tests and unauthenticated fallbacks.
  static const id = lowerSchoolId;

  // —— Platform (ERP product) — not a school ——
  static const systemName = 'KIMARA ISLAMIC CENTRE';
  static const systemShortName = 'KIMARA';

  /// Last-resort label when a school's name is missing from the database.
  static const genericSchoolFallback = 'School';

  // —— Demo seed schools (registered inside the platform) ——
  static const lowerCode = 'CHALINZE-LOWER';
  static const secondaryCode = 'CHALINZE-SEC';
  static const lowerName = 'Chalinze Modern Pre & Primary School';
  static const secondaryName = 'Chalinze Modern Secondary School';

  /// @deprecated Use [lowerSchoolId] or [secondarySchoolId].
  static const code = lowerCode;

  /// @deprecated Use [systemName] for the platform or school names from the database.
  static const name = systemName;

  static bool isLegacy(String schoolId) => schoolId == legacySchoolId;

  static String? schoolForAcademicUnit(String? unit) => switch (unit) {
        'LOWER' => lowerSchoolId,
        'SECONDARY' => secondarySchoolId,
        _ => null,
      };

  static String displayNameForSchool(String schoolId) => switch (schoolId) {
        lowerSchoolId => lowerName,
        secondarySchoolId => secondaryName,
        _ => genericSchoolFallback,
      };
}
