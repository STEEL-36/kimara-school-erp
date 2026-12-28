import 'package:school_erp_app/src/core/auth/user_role.dart';

/// Maps unit-specific / institution roles to legacy dashboards and navigation.
UserRole canonicalDedicatedRole(UserRole role) => switch (role) {
      UserRole.institutionDirector => UserRole.schoolDirector,
      UserRole.headmasterLower || UserRole.headmasterSecondary => UserRole.headmaster,
      UserRole.academicMasterLower || UserRole.academicMasterSecondary => UserRole.academicMaster,
      UserRole.teacherLower || UserRole.teacherSecondary => UserRole.teacher,
      _ => role,
    };

/// Same mapping for dedicated home dashboards.
UserRole canonicalDashboardRole(UserRole role) => canonicalDedicatedRole(role);

/// Roles that may switch LOWER ↔ SECONDARY (not multi-school).
const academicUnitScopedRoles = {
  UserRole.headmaster,
  UserRole.headmasterLower,
  UserRole.headmasterSecondary,
  UserRole.academicMaster,
  UserRole.academicMasterLower,
  UserRole.academicMasterSecondary,
  UserRole.teacher,
  UserRole.teacherLower,
  UserRole.teacherSecondary,
  UserRole.academicStaff,
  UserRole.classTeacher,
    UserRole.subjectTeacher,
    UserRole.disciplineOfficer,
    UserRole.schoolSecretary,
    UserRole.printingOfficer,
  };

bool isAcademicUnitScopedRole(UserRole role) => academicUnitScopedRoles.contains(role);

bool rolesIncludeCanonical(Set<UserRole> roles, UserRole canonical) =>
    roles.contains(canonical) || roles.any((r) => canonicalDedicatedRole(r) == canonical);
