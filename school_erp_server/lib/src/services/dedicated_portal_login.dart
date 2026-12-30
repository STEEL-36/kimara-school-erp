import 'package:school_erp_server/src/models/auth_user.dart';

/// One-login-per-role demo accounts and similar dedicated portal users.
/// These must not be remapped by legacy HR migrations or auto-linked to HR roster rows.
abstract final class DedicatedPortalLogin {
  static bool isDedicated(AuthUser user) {
    if (user.id.startsWith('demo-')) return true;
    final email = user.email.trim().toLowerCase();
    return email.endsWith('@demo.school.tz');
  }
}

/// Preferred active role when a user has several staff roles assigned.
abstract final class DedicatedRoleLanding {
  static const staffOrder = [
    'parent',
    'institutionDirector',
    'schoolDirector',
    'headmaster',
    'headmasterLower',
    'headmasterSecondary',
    'academicMaster',
    'academicMasterLower',
    'academicMasterSecondary',
    'classTeacher',
    'subjectTeacher',
    'headDriver',
    'driver',
    'headBoarding',
    'boardingGuardian',
    'disciplineOfficer',
    'headChef',
    'kitchenStaff',
    'schoolDoctor',
    'schoolNurse',
    'healthOfficer',
    'headSecurity',
    'securityGuard',
    'securityOfficer',
    'schoolSecretary',
    'printingOfficer',
    'chiefAccountant',
    'procurementAccountant',
    'cashier',
    'accountsStaff',
    'hrStaff',
    'academicStaff',
    'teacher',
    'teacherLower',
    'teacherSecondary',
  ];

  static String? preferredActiveRole(Iterable<String> roleCodes) {
    final roles = roleCodes.toSet();
    for (final code in staffOrder) {
      if (roles.contains(code)) return code;
    }
    return null;
  }
}
