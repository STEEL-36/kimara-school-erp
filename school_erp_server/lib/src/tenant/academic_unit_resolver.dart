import 'dart:io';

import 'package:school_erp_server/src/auth/jwt_claims.dart';
import 'package:school_erp_server/src/auth/jwt_service.dart';
import 'package:school_erp_server/src/models/academic_unit.dart';
import 'package:school_erp_server/src/models/auth_user.dart';
import 'package:school_erp_server/src/models/erp_role.dart';
import 'package:school_erp_server/src/models/institution.dart';
import 'package:school_erp_server/src/repositories/academic_unit_assignment_repository.dart';
import 'package:school_erp_server/src/repositories/security_audit_repository.dart';
import 'package:school_erp_server/src/repositories/user_repository.dart';
import 'package:school_erp_server/src/tenant/academic_unit_context.dart';
import 'package:school_erp_server/src/tenant/staff_academic_unit_service.dart';
import 'package:school_erp_server/src/tenant/tenant_school_scope.dart';

/// Resolves institution + academic unit from JWT (single-school model).
class AcademicUnitResolver {
  AcademicUnitResolver({
    required JwtService jwt,
    required UserRepository users,
    required AcademicUnitAssignmentRepository unitAssignments,
    required SecurityAuditRepository securityAudit,
    StaffAcademicUnitService? staffUnits,
  })  : _jwt = jwt,
        _users = users,
        _unitAssignments = unitAssignments,
        _securityAudit = securityAudit,
        _staffUnits = staffUnits ?? StaffAcademicUnitService(unitAssignments);

  final JwtService _jwt;
  final UserRepository _users;
  final AcademicUnitAssignmentRepository _unitAssignments;
  final SecurityAuditRepository _securityAudit;
  final StaffAcademicUnitService _staffUnits;

  Future<AcademicUnitContext?> resolve(HttpRequest request) async {
    final header = request.headers.value(HttpHeaders.authorizationHeader);
    if (header != null && header.startsWith('Bearer ')) {
      return resolveToken(header.substring(7).trim(), request);
    }
    final qpToken = request.uri.queryParameters['token']?.trim() ?? '';
    if (qpToken.isNotEmpty) {
      return resolveToken(qpToken, request);
    }
    return null;
  }

  Future<AcademicUnitContext?> resolveToken(String token, HttpRequest request) async {
    final claims = _jwt.verifyClaims(token);
    if (claims == null) return null;

    final user = await _users.findById(claims.userId);
    if (user == null || !user.isActive) return null;

    final activeRole = _resolveActiveRole(user, claims, request);
    if (activeRole == null) {
      await _auditDenied(request, user, claims, 'Role not assigned');
      throw AcademicUnitAccessDenied('Role not assigned');
    }

    final support = await _resolveSupportContext(request, user, activeRole, claims);
    final effectiveUser = support?.supportedUser ?? user;
    final supportActor = support?.actor;

    final academicUnit = await _resolveAcademicUnit(effectiveUser, activeRole, claims);
    _logClientUnitMismatch(request, claims, academicUnit);

    if (user.mustChangePassword && !_passwordChangeExempt(request.uri.path)) {
      await _auditDenied(request, user, claims, 'Password change required');
      throw AcademicUnitAccessDenied('Password change required');
    }

    final resolvedSchoolId = claims.institutionId.isNotEmpty ? claims.institutionId : Institution.lowerSchoolId;
    TenantSchoolScope.setCurrentSchoolId(resolvedSchoolId);

    return AcademicUnitContext(
      user: effectiveUser,
      claims: JwtClaims(
        userId: claims.userId,
        roles: user.roleCodes,
        institutionId: resolvedSchoolId,
        activeAcademicUnit: academicUnit,
        activeRole: activeRole.name,
        expiresAtEpoch: claims.expiresAtEpoch,
        accessibleSchoolIds: claims.accessibleSchoolIds,
      ),
      activeRole: activeRole,
      clientIp: request.connectionInfo?.remoteAddress.address,
      supportActor: supportActor,
    );
  }

  static bool canUseHeadmasterSupport(ErpRole role) =>
      role == ErpRole.headmaster ||
      role == ErpRole.headmasterLower ||
      role == ErpRole.headmasterSecondary;

  Future<_SupportContext?> _resolveSupportContext(
    HttpRequest request,
    AuthUser actor,
    ErpRole activeRole,
    JwtClaims claims,
  ) async {
    final supportUserId = request.headers.value('x-support-as-user-id')?.trim() ?? '';
    if (supportUserId.isEmpty) return null;

    if (!canUseHeadmasterSupport(activeRole)) {
      throw AcademicUnitAccessDenied('Only headmaster may support staff workspaces');
    }

    final supportRole = request.headers.value('x-support-role')?.trim() ?? '';
    if (supportRole.isEmpty) {
      throw AcademicUnitAccessDenied('Missing support role context');
    }

    if (supportRole == 'parent') {
      throw AcademicUnitAccessDenied('Parent accounts cannot be used for support');
    }

    final supported = await _users.findById(supportUserId);
    if (supported == null || !supported.isActive) {
      throw AcademicUnitAccessDenied('Support staff account not found');
    }
    if (supported.roleCodes.contains('parent')) {
      throw AcademicUnitAccessDenied('Parent accounts cannot be used for support');
    }
    if (!supported.roleCodes.contains(supportRole)) {
      throw AcademicUnitAccessDenied('Staff account does not have role $supportRole');
    }

    final headmasterUnit = await _resolveAcademicUnit(actor, activeRole, claims);
    if (headmasterUnit != null &&
        headmasterUnit.isNotEmpty &&
        !await _staffUnits.staffBelongsToUnit(
          userId: supported.id,
          roleCodes: supported.roleCodes,
          filterUnit: headmasterUnit,
        )) {
      throw AcademicUnitAccessDenied('Staff account is not in the $headmasterUnit academic unit');
    }

    await _securityAudit.record(
      userId: actor.id,
      schoolId: claims.institutionId.isNotEmpty ? claims.institutionId : Institution.lowerSchoolId,
      action: 'HEADMASTER_SUPPORT_SESSION',
      resourceType: 'auth',
      detail: 'supportUser=$supportUserId;role=$supportRole;path=${request.uri.path}',
      ipAddress: request.connectionInfo?.remoteAddress.address,
      success: true,
    );

    return _SupportContext(actor: actor, supportedUser: supported);
  }

  static bool _passwordChangeExempt(String path) {
    const allowed = {
      '/api/v1/auth/change-password',
      '/api/v1/auth/logout',
      '/api/v1/auth/password-policy',
    };
    return allowed.contains(path);
  }

  ErpRole? _resolveActiveRole(AuthUser user, JwtClaims claims, HttpRequest request) {
    final assigned = user.roleCodes;
    final requested = request.headers.value('x-role');
    if (requested != null && requested.isNotEmpty && requested != claims.activeRole) {
      _securityAudit.record(
        userId: claims.userId,
        schoolId: claims.institutionId.isNotEmpty ? claims.institutionId : Institution.lowerSchoolId,
        action: 'ACADEMIC_UNIT_IGNORED_CLIENT_ROLE',
        resourceType: 'http',
        detail: 'Ignored x-role=$requested; JWT activeRole=${claims.activeRole}',
        ipAddress: request.connectionInfo?.remoteAddress.address,
        success: false,
      );
    }
    var roleCode = claims.activeRole;
    if (roleCode.isEmpty && assigned.isNotEmpty) roleCode = assigned.first;
    for (final r in ErpRole.values) {
      if (r.name == roleCode) return r;
    }
    return null;
  }

  Future<String?> _resolveAcademicUnit(AuthUser user, ErpRole role, JwtClaims claims) async {
    if (!isAcademicScopedRole(role.name) || user.roleCodes.contains('superAdmin')) {
      return claims.activeAcademicUnit;
    }
    final fromRole = academicUnitForRole(role.name);
    if (fromRole != null) return fromRole;
    final assigned = await _unitAssignments.unitsForUser(user.id);
    if (assigned.length == 1) return assigned.first;
    if (claims.activeAcademicUnit != null && claims.activeAcademicUnit!.isNotEmpty) {
      if (assigned.isEmpty || assigned.contains(claims.activeAcademicUnit)) {
        return claims.activeAcademicUnit;
      }
    }
    return assigned.firstOrNull;
  }

  void _logClientUnitMismatch(HttpRequest request, JwtClaims claims, String? resolvedUnit) {
    final headerUnit = request.headers.value('x-academic-unit');
    final queryUnit = request.uri.queryParameters['academicUnit'];
    for (final client in [headerUnit, queryUnit]) {
      if (client != null &&
          client.isNotEmpty &&
          resolvedUnit != null &&
          client != resolvedUnit &&
          !claims.isPlatformScope) {
        _securityAudit.record(
          userId: claims.userId,
          schoolId: claims.institutionId.isNotEmpty ? claims.institutionId : Institution.lowerSchoolId,
          action: 'ACADEMIC_UNIT_CLIENT_MISMATCH',
          resourceType: 'http',
          detail: 'Ignored client unit=$client; active=$resolvedUnit',
          ipAddress: request.connectionInfo?.remoteAddress.address,
          success: false,
        );
      }
    }
  }

  Future<void> _auditDenied(HttpRequest request, AuthUser user, JwtClaims claims, String reason) async {
    await _securityAudit.record(
      userId: user.id,
      schoolId: claims.institutionId.isNotEmpty ? claims.institutionId : Institution.lowerSchoolId,
      action: 'ACADEMIC_UNIT_ACCESS_DENIED',
      resourceType: 'http',
      detail: reason,
      ipAddress: request.connectionInfo?.remoteAddress.address,
      success: false,
    );
  }
}

class _SupportContext {
  const _SupportContext({required this.actor, required this.supportedUser});

  final AuthUser actor;
  final AuthUser supportedUser;
}

/// Backward-compatible alias.
typedef TenantResolver = AcademicUnitResolver;
