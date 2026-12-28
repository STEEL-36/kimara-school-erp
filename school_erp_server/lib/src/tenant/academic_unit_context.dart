import 'package:school_erp_server/src/auth/jwt_claims.dart';
import 'package:school_erp_server/src/models/academic_unit.dart';
import 'package:school_erp_server/src/models/auth_user.dart';
import 'package:school_erp_server/src/models/erp_role.dart';
import 'package:school_erp_server/src/models/institution.dart';

/// Resolved institution + academic unit scope for an authenticated request.
class AcademicUnitContext {
  AcademicUnitContext({
    required this.user,
    required this.claims,
    required this.activeRole,
    this.clientIp,
    this.supportActor,
  });

  final AuthUser user;
  final JwtClaims claims;
  final ErpRole activeRole;
  final String? clientIp;

  /// Headmaster (or other lead) acting on behalf of [user] when set.
  final AuthUser? supportActor;

  String get userId => user.id;

  /// Authenticated account id — unchanged when supporting another staff member.
  String get actorUserId => supportActor?.id ?? user.id;

  bool get isSupportSession => supportActor != null;
  String get institutionId =>
      claims.institutionId.isNotEmpty ? claims.institutionId : Institution.lowerSchoolId;
  String? get activeAcademicUnit => claims.activeAcademicUnit;
  List<ErpRole> get roles => claims.roles.map(_parseRole).whereType<ErpRole>().toList();

  bool get isPlatformOperator =>
      claims.isPlatformScope || activeRole == ErpRole.superAdmin;

  bool get isSharedRole => !isAcademicScopedRole(activeRole.name);

  List<String> get accessibleSchoolIds => claims.schoolIds;

  /// Academic users see only their unit; shared users see all.
  bool canAccessAcademicUnit(String? unit) {
    if (unit == null || unit.isEmpty) return true;
    if (isSharedRole || isPlatformOperator) return true;
    final scoped = activeAcademicUnit ?? academicUnitForRole(activeRole.name);
    if (scoped == null) return true;
    return scoped == unit;
  }

  void assertAcademicUnitAccess(String? unit) {
    if (!canAccessAcademicUnit(unit)) {
      throw AcademicUnitAccessDenied('Access to academic unit $unit is forbidden');
    }
  }

  void assertSchoolAccess(String schoolId) {
    if (schoolId.isEmpty) {
      throw AcademicUnitAccessDenied('Missing institution context');
    }
    if (isPlatformOperator) return;
    if (schoolId == institutionId) return;
    if (accessibleSchoolIds.contains(schoolId)) return;
    throw AcademicUnitAccessDenied('Access to institution $schoolId is forbidden');
  }

  String enforceSchoolId(String? clientSupplied) {
    if (clientSupplied != null && clientSupplied.isNotEmpty) {
      assertSchoolAccess(clientSupplied);
      return clientSupplied;
    }
    return institutionId;
  }

  void assertResourceSchool(String? resourceSchoolId) {
    if (resourceSchoolId == null || resourceSchoolId.isEmpty) return;
    assertSchoolAccess(resourceSchoolId);
  }

  String enforceAcademicUnit(String? clientSupplied) {
    if (clientSupplied != null && clientSupplied.isNotEmpty) {
      assertAcademicUnitAccess(clientSupplied);
      return clientSupplied;
    }
    return activeAcademicUnit ?? '';
  }

  void assertRoleAssigned(ErpRole role) {
    if (!roles.contains(role) && activeRole != role) {
      throw AcademicUnitAccessDenied('Role ${role.name} is not assigned to this user');
    }
  }

  String get activeSchoolId => institutionId;
  List<String> get schoolIds =>
      accessibleSchoolIds.isNotEmpty ? accessibleSchoolIds : [institutionId];
}

class AcademicUnitAccessDenied implements Exception {
  AcademicUnitAccessDenied(this.message);
  final String message;
  @override
  String toString() => message;
}

/// Backward-compatible alias used across handlers.
typedef TenantContext = AcademicUnitContext;
typedef TenantAccessDenied = AcademicUnitAccessDenied;

ErpRole? _parseRole(String code) {
  for (final r in ErpRole.values) {
    if (r.name == code) return r;
  }
  return null;
}
