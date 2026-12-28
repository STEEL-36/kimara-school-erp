/// Academic unit within a single institution (Lower vs Secondary).
enum AcademicUnitCode {
  lower('LOWER', 'Lower School'),
  secondary('SECONDARY', 'Secondary School');

  const AcademicUnitCode(this.code, this.label);
  final String code;
  final String label;

  static AcademicUnitCode? parse(String? value) {
    if (value == null || value.isEmpty) return null;
    final normalized = value.trim().toUpperCase();
    for (final u in values) {
      if (u.code == normalized) return u;
    }
    return null;
  }

  /// Maps student division (PRE, PRIMARY, SECONDARY) to academic unit.
  static AcademicUnitCode fromDivision(String? division) {
    final d = (division ?? '').trim().toUpperCase();
    if (d == 'SECONDARY') return secondary;
    return lower;
  }

  /// Maps legacy class level names.
  static AcademicUnitCode fromClassName(String className) {
    final c = className.trim().toLowerCase();
    if (c.contains('form') || RegExp(r'^form\s*[1-6]').hasMatch(c)) return secondary;
    return lower;
  }
}

/// Roles tied to one academic unit via assignment (or explicit Lower/Secondary role codes).
bool isAcademicScopedRole(String roleCode) {
  const academic = {
    'headmaster',
    'headmasterLower',
    'headmasterSecondary',
    'academicMaster',
    'academicMasterLower',
    'academicMasterSecondary',
    'academicStaff',
    'teacher',
    'teacherLower',
    'teacherSecondary',
    'classTeacher',
    'subjectTeacher',
    'disciplineOfficer',
    'schoolSecretary',
    'printingOfficer',
  };
  return academic.contains(roleCode);
}

/// Institution-wide roles — one team serves both Lower and Secondary.
bool isInstitutionSharedStaffRole(String roleCode) {
  const shared = {
    'superAdmin',
    'administration',
    'institutionDirector',
    'schoolDirector',
    'accountsStaff',
    'hrStaff',
    'headBoarding',
    'boardingGuardian',
    'headSecurity',
    'securityOfficer',
    'securityGuard',
    'schoolDoctor',
    'schoolNurse',
    'healthOfficer',
    'headChef',
    'kitchenStaff',
    'headDriver',
    'driver',
    'parent',
  };
  return shared.contains(roleCode);
}

String? academicUnitForRole(String roleCode) {
  if (roleCode.contains('Secondary') || roleCode == 'headmasterSecondary' || roleCode == 'academicMasterSecondary' || roleCode == 'teacherSecondary') {
    return AcademicUnitCode.secondary.code;
  }
  if (roleCode.contains('Lower') || roleCode == 'headmasterLower' || roleCode == 'academicMasterLower' || roleCode == 'teacherLower') {
    return AcademicUnitCode.lower.code;
  }
  if (roleCode == 'headmaster' || roleCode == 'academicMaster' || roleCode == 'teacher') {
    return null;
  }
  if (roleCode == 'classTeacher' || roleCode == 'subjectTeacher' || roleCode == 'academicStaff') {
    return null;
  }
  if (roleCode == 'disciplineOfficer' || roleCode == 'schoolSecretary' || roleCode == 'printingOfficer') {
    return null;
  }
  return null;
}
