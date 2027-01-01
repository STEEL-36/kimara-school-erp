import 'package:school_erp_app/src/core/auth/auth_session.dart';
import 'package:school_erp_app/src/core/auth/user_role.dart';
import 'package:school_erp_app/src/core/navigation/dedicated_role_access.dart';
import 'package:school_erp_app/src/core/navigation/sis_navigation_registry.dart';
import 'package:school_erp_app/src/shared/navigation/shell_navigation.dart';

const _roleCodeAliases = <String, UserRole>{
  'super_admin': UserRole.superAdmin,
  'superadmin': UserRole.superAdmin,
  'admin': UserRole.administration,
  'school_admin': UserRole.administration,
  'schooladmin': UserRole.administration,
  'academic_master': UserRole.academicMaster,
  'academicmaster': UserRole.academicMaster,
  'academic_staff': UserRole.academicStaff,
  'accounts_staff': UserRole.accountsStaff,
  'accounts': UserRole.accountsStaff,
  'cashier': UserRole.cashier,
  'procurement_accountant': UserRole.procurementAccountant,
  'procurementaccountant': UserRole.procurementAccountant,
  'chief_accountant': UserRole.chiefAccountant,
  'chiefaccountant': UserRole.chiefAccountant,
  'hr': UserRole.hrStaff,
  'hr_staff': UserRole.hrStaff,
  'hrStaff': UserRole.hrStaff,
  'class_teacher': UserRole.classTeacher,
  'subject_teacher': UserRole.subjectTeacher,
  'head_boarding': UserRole.headBoarding,
  'boarding_guardian': UserRole.boardingGuardian,
  'security_officer': UserRole.securityOfficer,
  'head_security': UserRole.headSecurity,
  'security_guard': UserRole.securityGuard,
  'school_doctor': UserRole.schoolDoctor,
  'school_nurse': UserRole.schoolNurse,
  'health_officer': UserRole.healthOfficer,
  'head_chef': UserRole.headChef,
  'kitchen_staff': UserRole.kitchenStaff,
  'head_driver': UserRole.headDriver,
  'discipline_officer': UserRole.disciplineOfficer,
  'school_secretary': UserRole.schoolSecretary,
  'printing_officer': UserRole.printingOfficer,
  'school_director': UserRole.schoolDirector,
  'institution_director': UserRole.institutionDirector,
  'headmaster_lower': UserRole.headmasterLower,
  'headmaster_secondary': UserRole.headmasterSecondary,
  'academic_master_lower': UserRole.academicMasterLower,
  'academic_master_secondary': UserRole.academicMasterSecondary,
  'teacher_lower': UserRole.teacherLower,
  'teacher_secondary': UserRole.teacherSecondary,
  'librarian': UserRole.librarian,
  'storekeeper': UserRole.storekeeper,
  'store_keeper': UserRole.storekeeper,
  'student': UserRole.student,
};

/// Headmaster has operational access to every school module / role workspace.
bool hasHeadmasterFullModuleAccess(Set<UserRole> roles) =>
    roles.contains(UserRole.headmaster) ||
    roles.contains(UserRole.headmasterLower) ||
    roles.contains(UserRole.headmasterSecondary);

UserRole? userRoleFromCode(String code) {
  final normalized = code.trim();
  if (normalized.isEmpty) return null;

  final alias = _roleCodeAliases[normalized.toLowerCase()];
  if (alias != null) return alias;

  for (final role in UserRole.values) {
    if (role.name == normalized) return role;
  }
  return null;
}

Set<UserRole> userRolesFromCodes(Iterable<dynamic> codes) {
  return codes.map((e) => e.toString()).map(userRoleFromCode).whereType<UserRole>().toSet();
}

/// School admin monitor — administration without executive/operational dashboard roles.
bool isSchoolAdminMonitor(Set<UserRole> roles) {
  if (!roles.contains(UserRole.administration)) return false;
  if (roles.contains(UserRole.superAdmin)) return false;

  const dashboardRoles = {
    UserRole.headmaster,
    UserRole.headmasterLower,
    UserRole.headmasterSecondary,
    UserRole.institutionDirector,
    UserRole.schoolDirector,
    UserRole.parent,
    UserRole.academicMaster,
    UserRole.academicMasterLower,
    UserRole.academicMasterSecondary,
    UserRole.classTeacher,
    UserRole.subjectTeacher,
    UserRole.teacher,
    UserRole.teacherLower,
    UserRole.teacherSecondary,
    UserRole.headDriver,
    UserRole.driver,
    UserRole.headBoarding,
    UserRole.boardingGuardian,
    UserRole.disciplineOfficer,
    UserRole.headChef,
    UserRole.kitchenStaff,
    UserRole.schoolDoctor,
    UserRole.schoolNurse,
    UserRole.healthOfficer,
    UserRole.headSecurity,
    UserRole.securityGuard,
    UserRole.securityOfficer,
    UserRole.schoolSecretary,
    UserRole.printingOfficer,
    UserRole.hrStaff,
    UserRole.accountsStaff,
    UserRole.cashier,
    UserRole.procurementAccountant,
    UserRole.chiefAccountant,
    UserRole.academicStaff,
  };

  return !roles.any(dashboardRoles.contains);
}

/// HR officers manage school staff only — not students, parents, or finance.
bool isHrOfficerOnly(Set<UserRole> roles) =>
    roles.contains(UserRole.hrStaff) &&
    !roles.contains(UserRole.accountsStaff) &&
    !roles.contains(UserRole.administration) &&
    !roles.contains(UserRole.superAdmin) &&
    !roles.contains(UserRole.headmaster);

bool isDisciplineOfficerOnly(Set<UserRole> roles) =>
    roles.contains(UserRole.disciplineOfficer) &&
    !roles.contains(UserRole.administration) &&
    !roles.contains(UserRole.superAdmin) &&
    !roles.contains(UserRole.headmaster);

bool isClassTeacherOnly(Set<UserRole> roles) =>
    roles.contains(UserRole.classTeacher) &&
    !roles.contains(UserRole.administration) &&
    !roles.contains(UserRole.superAdmin) &&
    !roles.contains(UserRole.headmaster);

bool isSubjectTeacherOnly(Set<UserRole> roles) =>
    roles.contains(UserRole.subjectTeacher) &&
    !roles.contains(UserRole.administration) &&
    !roles.contains(UserRole.superAdmin) &&
    !roles.contains(UserRole.headmaster) &&
    !roles.contains(UserRole.academicMaster) &&
    !roles.contains(UserRole.academicStaff);

List<String> extraModuleAccessForRoles(Set<UserRole> roles, List<String> modules) {
  if (isHrOfficerOnly(roles)) {
    const blocked = {'students', 'parents', 'finance'};
    return modules.where((m) => !blocked.contains(m)).toList();
  }
  if (isSubjectTeacherOnly(roles)) {
    // Subject teachers use /subject-teacher/* — not the school-wide academics/students hubs.
    const blocked = {'students', 'academics'};
    return modules.where((m) => !blocked.contains(m)).toList();
  }
  return modules;
}

/// Landing route after login — platform owners without a school context go to System Owner.
String homeRouteForSession(AuthSession session) {
  if (session.mustChangePassword) return '/change-password';

  if (!session.roles.contains(UserRole.superAdmin)) {
    final nav = shellNavigationForSession(session);
    if (nav.primary.isNotEmpty) return nav.primary.first.route;
    return '/dashboard';
  }

  final noSchoolContext = session.activeSchoolId.isEmpty && session.schoolIds.isEmpty;
  final platformOnly = !session.roles.contains(UserRole.administration);
  if (platformOnly || noSchoolContext) return '/system-owner/dashboard';
  return '/dashboard';
}

bool canAccessRoute(
  Set<UserRole> roles,
  String path, {
  List<String> extraModuleAccess = const [],
}) {
  if (path == '/change-password') return true;

  if (roles.contains(UserRole.superAdmin)) return true;

  if (hasHeadmasterFullModuleAccess(roles)) {
    if (path.startsWith('/system-owner') && !roles.contains(UserRole.superAdmin)) return false;
    if (path.startsWith('/parent') && !roles.contains(UserRole.parent)) return false;
    if (path.startsWith('/school-admin/staff-accounts') && !roles.contains(UserRole.administration)) return false;
    return true;
  }

  final modules = extraModuleAccessForRoles(roles, extraModuleAccess);
  if (_extraModuleGrantsAccess(modules, path)) return true;

  final dedicated = primaryDedicatedStaffRole(roles);
  if (dedicated != null) {
    return dedicatedRoleAllowsPath(dedicated, path);
  }

  if (_catalogAllows(roles, path)) return true;

  return _roleRouteAllows(roles, path);
}

bool _extraModuleGrantsAccess(List<String> modules, String path) {
  for (final code in modules) {
    final item = shellNavItemForExtraModule(code);
    if (item == null) continue;
    if (path == item.route || path.startsWith('${item.route}/')) return true;
  }
  return false;
}

bool _catalogAllows(Set<UserRole> roles, String path) {
  for (final entry in sisNavigationCatalog) {
    if (path != entry.route && !path.startsWith('${entry.route}/')) continue;
    if (entry.roles == null) return _isGeneralStaff(roles);
    return entry.roles!.any(roles.contains);
  }
  return false;
}

bool _isGeneralStaff(Set<UserRole> roles) {
  if (roles.contains(UserRole.administration) ||
      roles.contains(UserRole.headmaster) ||
      roles.contains(UserRole.headmasterLower) ||
      roles.contains(UserRole.headmasterSecondary) ||
      roles.contains(UserRole.institutionDirector) ||
      roles.contains(UserRole.schoolDirector) ||
      roles.contains(UserRole.academicMaster) ||
      roles.contains(UserRole.academicMasterLower) ||
      roles.contains(UserRole.academicMasterSecondary) ||
      roles.contains(UserRole.academicStaff) ||
      roles.contains(UserRole.teacher) ||
      roles.contains(UserRole.teacherLower) ||
      roles.contains(UserRole.teacherSecondary) ||
      roles.contains(UserRole.classTeacher) ||
      roles.contains(UserRole.subjectTeacher) ||
      roles.contains(UserRole.accountsStaff) ||
      roles.contains(UserRole.cashier) ||
      roles.contains(UserRole.procurementAccountant) ||
      roles.contains(UserRole.chiefAccountant) ||
      roles.contains(UserRole.schoolSecretary)) {
    return true;
  }
  return false;
}

bool _roleRouteAllows(Set<UserRole> roles, String path) {
  bool any(Iterable<UserRole> allowed) => allowed.any(roles.contains);

  if (path == '/dashboard') {
    return roles.isNotEmpty;
  }

  if (path.startsWith('/system-owner')) {
    return roles.contains(UserRole.superAdmin);
  }

  if (path.startsWith('/school-admin')) {
    return any({
      UserRole.administration,
      UserRole.superAdmin,
      UserRole.headmaster,
      UserRole.headmasterLower,
      UserRole.headmasterSecondary,
      UserRole.hrStaff,
    });
  }

  if (path.startsWith('/parent')) {
    return any({UserRole.parent});
  }

  if (path.startsWith('/class-teacher')) {
    return any({UserRole.classTeacher, UserRole.administration, UserRole.superAdmin, UserRole.headmaster});
  }

  if (path.startsWith('/subject-teacher')) {
    return any({UserRole.subjectTeacher, UserRole.teacher, UserRole.administration, UserRole.superAdmin, UserRole.academicMaster, UserRole.headmaster, UserRole.headmasterLower, UserRole.headmasterSecondary});
  }

  if (path.startsWith('/head-driver')) {
    return any({UserRole.headDriver, UserRole.administration, UserRole.superAdmin, UserRole.headmaster, UserRole.headmasterLower, UserRole.headmasterSecondary});
  }

  if (path.startsWith('/driver')) {
    return any({UserRole.driver, UserRole.headDriver, UserRole.administration, UserRole.superAdmin, UserRole.headmaster, UserRole.headmasterLower, UserRole.headmasterSecondary});
  }

  if (path.startsWith('/head-boarding')) {
    return any({UserRole.headBoarding, UserRole.administration, UserRole.superAdmin});
  }

  if (path.startsWith('/boarding-guardian')) {
    return any({UserRole.boardingGuardian, UserRole.headBoarding, UserRole.administration, UserRole.superAdmin});
  }

  if (path.startsWith('/discipline-officer')) {
    return any({UserRole.disciplineOfficer, UserRole.administration, UserRole.superAdmin, UserRole.headmaster});
  }

  if (path.startsWith('/head-chef')) {
    return any({UserRole.headChef, UserRole.kitchenStaff, UserRole.administration, UserRole.superAdmin});
  }

  if (path.startsWith('/school-doctor')) {
    return any({UserRole.schoolDoctor, UserRole.administration, UserRole.superAdmin, UserRole.headmaster});
  }

  if (path.startsWith('/school-nurse')) {
    return any({UserRole.schoolNurse, UserRole.schoolDoctor, UserRole.healthOfficer, UserRole.administration, UserRole.superAdmin});
  }

  if (path.startsWith('/head-security')) {
    return any({UserRole.headSecurity, UserRole.securityOfficer, UserRole.administration, UserRole.superAdmin});
  }

  if (path.startsWith('/security-guard')) {
    return any({UserRole.securityGuard, UserRole.headSecurity, UserRole.administration, UserRole.superAdmin});
  }

  if (path.startsWith('/school-secretary')) {
    return any({UserRole.schoolSecretary, UserRole.administration, UserRole.superAdmin, UserRole.headmaster});
  }

  if (path.startsWith('/headmaster')) {
    return any({
      UserRole.headmaster,
      UserRole.headmasterLower,
      UserRole.headmasterSecondary,
      UserRole.administration,
      UserRole.superAdmin,
    });
  }

  if (path.startsWith('/institution-director') || path.startsWith('/school-director')) {
    return any({UserRole.institutionDirector, UserRole.schoolDirector, UserRole.superAdmin});
  }

  if (path.startsWith('/printing-officer')) {
    return any({UserRole.printingOfficer, UserRole.administration, UserRole.superAdmin});
  }

  if (path.startsWith('/hr')) {
    if (isHrOfficerOnly(roles)) return true;
    return any({
      UserRole.administration,
      UserRole.superAdmin,
      UserRole.headmaster,
      UserRole.hrStaff,
      UserRole.accountsStaff,
      UserRole.chiefAccountant,
      UserRole.schoolSecretary,
      UserRole.schoolDirector,
    });
  }

  if (path.startsWith('/students')) {
    if (isHrOfficerOnly(roles)) return false;
    return any({
      UserRole.administration,
      UserRole.superAdmin,
      UserRole.headmaster,
      UserRole.schoolDirector,
      UserRole.academicMaster,
      UserRole.schoolSecretary,
    });
  }

  if (path.startsWith('/academics') || path.startsWith('/calendar')) {
    return any({
      UserRole.administration,
      UserRole.superAdmin,
      UserRole.headmaster,
      UserRole.academicMaster,
      UserRole.academicStaff,
      UserRole.teacher,
      UserRole.classTeacher,
      UserRole.subjectTeacher,
    });
  }

  if (path.startsWith('/finance')) {
    if (isHrOfficerOnly(roles)) return false;
    final isCashierOnly = roles.contains(UserRole.cashier) &&
        !roles.contains(UserRole.chiefAccountant) &&
        !roles.contains(UserRole.accountsStaff) &&
        !roles.contains(UserRole.administration) &&
        !roles.contains(UserRole.superAdmin);
    final isProcurementOnly = roles.contains(UserRole.procurementAccountant) &&
        !roles.contains(UserRole.chiefAccountant) &&
        !roles.contains(UserRole.accountsStaff) &&
        !roles.contains(UserRole.administration) &&
        !roles.contains(UserRole.superAdmin);
    if (isProcurementOnly) {
      return path == '/finance/operations' || path == '/finance';
    }
    if (isCashierOnly &&
        (path.startsWith('/finance/categories') ||
            path.startsWith('/finance/scholarships') ||
            path.startsWith('/finance/billing-runs') ||
            path.startsWith('/finance/journal') ||
            path.startsWith('/finance/chart-of-accounts'))) {
      return false;
    }
    return any({
      UserRole.administration,
      UserRole.superAdmin,
      UserRole.headmaster,
      UserRole.accountsStaff,
      UserRole.cashier,
      UserRole.procurementAccountant,
      UserRole.chiefAccountant,
      UserRole.schoolDirector,
      UserRole.parent,
    });
  }

  if (path.startsWith('/boarding')) {
    return any({UserRole.administration, UserRole.superAdmin, UserRole.headBoarding, UserRole.boardingGuardian, UserRole.headmaster});
  }

  if (path.startsWith('/health')) {
    return any({UserRole.administration, UserRole.superAdmin, UserRole.schoolDoctor, UserRole.schoolNurse, UserRole.healthOfficer, UserRole.headmaster});
  }

  if (path.startsWith('/security') || path.startsWith('/student-leave')) {
    return any({
      UserRole.administration,
      UserRole.superAdmin,
      UserRole.headSecurity,
      UserRole.securityGuard,
      UserRole.securityOfficer,
      UserRole.headmaster,
      UserRole.schoolDirector,
      UserRole.classTeacher,
      UserRole.academicMaster,
      UserRole.headBoarding,
      UserRole.boardingGuardian,
      UserRole.schoolDoctor,
      UserRole.schoolNurse,
      UserRole.healthOfficer,
    });
  }

  if (path.startsWith('/discipline')) {
    return any({UserRole.administration, UserRole.superAdmin, UserRole.disciplineOfficer, UserRole.headmaster, UserRole.classTeacher, UserRole.academicMaster});
  }

  if (path.startsWith('/transport')) {
    return any({UserRole.administration, UserRole.superAdmin, UserRole.headDriver, UserRole.driver, UserRole.headmaster});
  }

  if (path.startsWith('/kitchen')) {
    return any({UserRole.administration, UserRole.superAdmin, UserRole.headChef, UserRole.kitchenStaff, UserRole.headmaster});
  }

  if (path.startsWith('/parents')) {
    if (isHrOfficerOnly(roles)) return false;
    return any({UserRole.administration, UserRole.superAdmin, UserRole.academicMaster, UserRole.headmaster, UserRole.schoolSecretary});
  }

  if (path.startsWith('/communication-center') || path.startsWith('/notifications')) {
    return roles.isNotEmpty;
  }

  if (path.startsWith('/workflow') ||
      path.startsWith('/audit') ||
      path.startsWith('/reports') ||
      path.startsWith('/enterprise-hub')) {
    return _isGeneralStaff(roles) ||
        any({
          UserRole.hrStaff,
          UserRole.headBoarding,
          UserRole.headChef,
          UserRole.headDriver,
          UserRole.headSecurity,
          UserRole.schoolDoctor,
          UserRole.schoolNurse,
          UserRole.disciplineOfficer,
          UserRole.librarian,
          UserRole.storekeeper,
        });
  }

  if (path.startsWith('/necta-results')) {
    return _isGeneralStaff(roles) ||
        any({
          UserRole.headmaster,
          UserRole.headmasterLower,
          UserRole.headmasterSecondary,
          UserRole.academicMaster,
          UserRole.academicMasterLower,
          UserRole.academicMasterSecondary,
          UserRole.academicStaff,
          UserRole.classTeacher,
          UserRole.subjectTeacher,
          UserRole.teacher,
          UserRole.teacherLower,
          UserRole.teacherSecondary,
          UserRole.schoolDirector,
          UserRole.institutionDirector,
        });
  }

  if (path.startsWith('/automation')) {
    return any({UserRole.administration, UserRole.superAdmin});
  }

  if (path.startsWith('/import') || path.startsWith('/onboarding')) {
    return any({UserRole.administration, UserRole.superAdmin});
  }

  if (path.startsWith('/executive')) {
    return any({
      UserRole.administration,
      UserRole.superAdmin,
      UserRole.institutionDirector,
      UserRole.schoolDirector,
    });
  }

  if (path.startsWith('/ops/health')) {
    return any({UserRole.administration, UserRole.superAdmin});
  }

  if (path.startsWith('/academic-master')) {
    return any({
      UserRole.administration,
      UserRole.superAdmin,
      UserRole.academicMaster,
      UserRole.academicMasterLower,
      UserRole.academicMasterSecondary,
      UserRole.headmaster,
      UserRole.headmasterLower,
      UserRole.headmasterSecondary,
    });
  }

  if (path.startsWith('/settings/institution') || path.startsWith('/settings/branding')) {
    return roles.contains(UserRole.superAdmin);
  }

  if (path.startsWith('/settings')) {
    return any({
      UserRole.administration,
      UserRole.superAdmin,
      UserRole.headmaster,
      UserRole.headmasterLower,
      UserRole.headmasterSecondary,
      UserRole.institutionDirector,
      UserRole.schoolDirector,
    });
  }

  return false;
}
