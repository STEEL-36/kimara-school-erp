import 'package:school_erp_server/src/auth/jwt_claims.dart';
import 'package:school_erp_server/src/auth/jwt_service.dart';
import 'package:school_erp_server/src/auth/mfa_service.dart';
import 'package:school_erp_server/src/auth/password_hasher.dart';
import 'package:school_erp_server/src/auth/password_policy.dart';
import 'package:school_erp_server/src/models/auth_user.dart';
import 'package:school_erp_server/src/repositories/login_attempt_repository.dart';
import 'package:school_erp_server/src/repositories/security_audit_repository.dart';
import 'package:school_erp_server/src/repositories/token_repository.dart';
import 'package:school_erp_server/src/repositories/hr_repository.dart';
import 'package:school_erp_server/src/repositories/user_repository.dart';
import 'package:school_erp_server/src/services/dedicated_portal_login.dart';
import 'package:school_erp_server/src/services/legacy_hr_role_service.dart';
import 'package:school_erp_server/src/models/academic_unit.dart';
import 'package:school_erp_server/src/models/institution.dart';
import 'package:school_erp_server/src/models/single_school_mode.dart';
import 'package:school_erp_server/src/repositories/academic_unit_assignment_repository.dart';
import 'package:school_erp_server/src/repositories/school_config_repository.dart';
import 'package:school_erp_server/src/repositories/student_repository.dart';
import 'package:school_erp_server/src/repositories/user_school_membership_repository.dart';
import 'package:school_erp_server/src/services/parent_login_resolver.dart';

class AuthEndpoint {
  AuthEndpoint(
    this.jwtService,
    this.tokenRepository,
    this.userRepository,
    this.loginAttempts,
    this.unitAssignments, {
    SecurityAuditRepository? securityAudit,
    MfaService? mfa,
    HrRepository? hrRepository,
    StudentRepository? studentRepository,
    UserSchoolMembershipRepository? memberships,
    SchoolConfigRepository? schoolConfig,
  })  : securityAudit = securityAudit ?? InMemorySecurityAuditRepository.shared,
        mfa = mfa ?? MfaService(),
        hrRepository = hrRepository,
        studentRepository = studentRepository,
        memberships = memberships,
        schoolConfig = schoolConfig;

  final JwtService jwtService;
  final TokenRepository tokenRepository;
  final UserRepository userRepository;
  final LoginAttemptRepository loginAttempts;
  final AcademicUnitAssignmentRepository unitAssignments;
  final SecurityAuditRepository securityAudit;
  final MfaService mfa;
  final HrRepository? hrRepository;
  final StudentRepository? studentRepository;
  final UserSchoolMembershipRepository? memberships;
  final SchoolConfigRepository? schoolConfig;

  Future<AuthUser?> _resolveLoginUser(String identifier) async {
    final students = studentRepository;
    if (students == null) {
      return userRepository.findByEmail(identifier);
    }
    return ParentLoginResolver.resolveUser(
      users: userRepository,
      students: students,
      identifier: identifier,
    );
  }

  Map<String, dynamic> passwordPolicy() => PasswordPolicy.rulesJson();

  Future<Map<String, dynamic>> loginWithSsoEmail({
    required String email,
    String? ipAddress,
  }) async {
    final user = await userRepository.findByEmail(email.trim());
    if (user == null || !user.isActive) {
      await securityAudit.record(
        userId: 'sso',
        schoolId: '',
        action: 'AUTH_SSO_DENIED',
        resourceType: 'auth',
        detail: 'email=$email',
        ipAddress: ipAddress,
        success: false,
      );
      return {'error': 'SSO account not provisioned or inactive'};
    }
    return _issueTokensForUser(user, ipAddress: ipAddress);
  }

  Future<Map<String, dynamic>> loginWithEmail({
    required String email,
    required String password,
    required String lockKey,
    String? mfaCode,
    String? ipAddress,
  }) async {
    final lock = await loginAttempts.status(lockKey);
    if (lock.isLocked) {
      return {
        'error': 'Account temporarily locked due to failed login attempts',
        'retryAfterSeconds': lock.retryAfterSeconds,
      };
    }
    final user = await _resolveLoginUser(email);
    if (user == null || !user.isActive) {
      await loginAttempts.registerFailure(lockKey);
      return {'error': 'Invalid email or password'};
    }
    if (!await userRepository.verifyPassword(user, password)) {
      final failure = await loginAttempts.registerFailure(lockKey);
      if (failure.isLocked) {
        return {
          'error': 'Account temporarily locked due to failed login attempts',
          'retryAfterSeconds': failure.retryAfterSeconds,
        };
      }
      return {'error': 'Invalid email or password'};
    }
    if (!await mfa.isSatisfied(user.id, mfaCode)) {
      final challenge = await mfa.challenge(user.id);
      return {
        'error': 'MFA verification required',
        'mfaRequired': true,
        ...challenge,
      };
    }
    await loginAttempts.clear(lockKey);
    final preferredSchool = await _preferredSchoolForLogin(email, user);
    final tokens = await _issueTokensForUser(
      user,
      ipAddress: ipAddress,
      preferredSchoolId: preferredSchool,
    );
    await securityAudit.record(
      userId: user.id,
      schoolId: tokens['institutionId'] as String?,
      action: 'AUTH_LOGIN_SUCCESS',
      resourceType: 'auth',
      ipAddress: ipAddress,
      success: true,
    );
    return tokens;
  }

  Future<Map<String, dynamic>> changePassword({
    required AuthUser user,
    required String currentPassword,
    required String newPassword,
  }) async {
    final policy = PasswordPolicy.validate(newPassword);
    if (!policy.valid) {
      return {'error': 'Password does not meet policy', 'details': policy.errors};
    }
    if (!await userRepository.verifyPassword(user, currentPassword)) {
      return {'error': 'Current password is incorrect'};
    }
    final hash = PasswordHasher.hash(newPassword);
    final updated = await userRepository.updatePasswordHash(user.id, hash);
    if (!updated) {
      return {'error': 'Could not update password'};
    }
    return {'status': 'updated', 'mustChangePassword': false};
  }

  Future<Map<String, dynamic>> loginWithUserId({
    required String userId,
    String? ipAddress,
  }) async {
    final user = await userRepository.findById(userId);
    if (user == null || !user.isActive) {
      return {'error': 'User not found'};
    }
    return _issueTokensForUser(user, ipAddress: ipAddress);
  }

  Future<Map<String, dynamic>> refresh({
    required String refreshToken,
    String? ipAddress,
  }) async {
    if (!await tokenRepository.validate(refreshToken)) {
      return {'error': 'Invalid refresh token'};
    }
    final claims = jwtService.verifyClaims(refreshToken);
    if (claims == null) {
      final userId = await tokenRepository.userIdFor(refreshToken);
      if (userId == null) return {'error': 'Session not found'};
      final user = await userRepository.findById(userId);
      if (user == null || !user.isActive) return {'error': 'User not found'};
      await tokenRepository.revoke(refreshToken);
      return _issueTokensForUser(user, ipAddress: ipAddress);
    }
    final user = await userRepository.findById(claims.userId);
    if (user == null || !user.isActive) return {'error': 'User not found'};
    await tokenRepository.revoke(refreshToken);
    return _issueTokensForUser(
      user,
      ipAddress: ipAddress,
      preferredSchoolId: claims.institutionId.isNotEmpty ? claims.institutionId : null,
    );
  }

  Future<Map<String, dynamic>> logout({
    required String refreshToken,
    String? userId,
    String? ipAddress,
  }) async {
    final claims = jwtService.verifyClaims(refreshToken);
    await tokenRepository.revoke(refreshToken);
    await securityAudit.record(
      userId: claims?.userId ?? userId ?? 'unknown',
      schoolId: claims?.activeSchoolId,
      action: 'AUTH_LOGOUT',
      resourceType: 'auth',
      ipAddress: ipAddress,
      success: true,
    );
    return {'status': 'logged_out'};
  }

  Future<Map<String, dynamic>> switchSchool({
    required AuthUser user,
    required JwtClaims currentClaims,
    required String targetSchoolId,
    String? ipAddress,
  }) async {
    if (SingleSchoolMode.enabled) {
      return {
        'error': 'Deprecated',
        'message': 'School switching removed — single institution model.',
      };
    }
    final allowed = await _accessibleSchoolIds(user, currentClaims);
    if (!user.roleCodes.contains('superAdmin') && !allowed.contains(targetSchoolId)) {
      await securityAudit.record(
        userId: user.id,
        schoolId: currentClaims.activeSchoolId,
        action: 'AUTH_SCHOOL_SWITCH_DENIED',
        resourceType: 'auth',
        detail: 'target=$targetSchoolId',
        ipAddress: ipAddress,
        success: false,
      );
      return {'error': 'Forbidden', 'message': 'Not assigned to $targetSchoolId'};
    }
    if (!await _isSchoolActive(targetSchoolId)) {
      return {
        'error': 'School suspended',
        'message': 'This school is suspended on the platform. Contact the system administrator.',
      };
    }
    final academicUnit = await _defaultAcademicUnitForSchool(user, targetSchoolId);
    final next = JwtClaims(
      userId: user.id,
      roles: user.roleCodes,
      institutionId: targetSchoolId,
      activeAcademicUnit: academicUnit,
      activeRole: currentClaims.activeRole.isNotEmpty ? currentClaims.activeRole : user.roleCodes.first,
      expiresAtEpoch: DateTime.now().add(const Duration(minutes: 30)).millisecondsSinceEpoch ~/ 1000,
      accessibleSchoolIds: allowed,
    );
    await securityAudit.record(
      userId: user.id,
      schoolId: targetSchoolId,
      action: 'AUTH_SCHOOL_SWITCH',
      resourceType: 'auth',
      detail: targetSchoolId,
      ipAddress: ipAddress,
      success: true,
    );
    return await _tokenResponse(user, next);
  }

  Future<Map<String, dynamic>> switchAcademicUnit({
    required AuthUser user,
    required JwtClaims currentClaims,
    required String targetUnit,
    String? ipAddress,
  }) async {
    final unit = AcademicUnitCode.parse(targetUnit);
    if (unit == null) {
      return {'error': 'Invalid academic unit', 'message': 'Use LOWER or SECONDARY'};
    }
    if (!isAcademicScopedRole(currentClaims.activeRole)) {
      return {'error': 'Forbidden', 'message': 'Only academic roles may switch academic unit'};
    }
    final assigned = await unitAssignments.unitsForUser(user.id);
    if (assigned.isNotEmpty && !assigned.contains(unit.code)) {
      await securityAudit.record(
        userId: user.id,
        schoolId: currentClaims.institutionId,
        action: 'AUTH_UNIT_SWITCH_DENIED',
        resourceType: 'auth',
        detail: 'target=${unit.code}',
        ipAddress: ipAddress,
        success: false,
      );
      return {'error': 'Forbidden', 'message': 'Not assigned to ${unit.code}'};
    }
    final next = JwtClaims(
      userId: user.id,
      roles: user.roleCodes,
      institutionId: currentClaims.institutionId,
      activeAcademicUnit: unit.code,
      activeRole: currentClaims.activeRole.isNotEmpty ? currentClaims.activeRole : user.roleCodes.first,
      expiresAtEpoch: DateTime.now().add(const Duration(minutes: 30)).millisecondsSinceEpoch ~/ 1000,
      accessibleSchoolIds: currentClaims.accessibleSchoolIds,
    );
    await securityAudit.record(
      userId: user.id,
      schoolId: currentClaims.institutionId,
      action: 'AUTH_UNIT_SWITCH',
      resourceType: 'auth',
      detail: unit.code,
      ipAddress: ipAddress,
      success: true,
    );
    return await _tokenResponse(user, next);
  }

  Future<Map<String, dynamic>> switchRole({
    required AuthUser user,
    required JwtClaims currentClaims,
    required String targetRole,
    String? ipAddress,
  }) async {
    if (!user.roleCodes.contains(targetRole)) {
      await securityAudit.record(
        userId: user.id,
        schoolId: currentClaims.activeSchoolId,
        action: 'AUTH_ROLE_SWITCH_DENIED',
        resourceType: 'auth',
        detail: 'target=$targetRole',
        ipAddress: ipAddress,
        success: false,
      );
      return {'error': 'Forbidden', 'message': 'Role not assigned'};
    }
    final next = JwtClaims(
      userId: user.id,
      roles: user.roleCodes,
      institutionId: currentClaims.institutionId,
      activeAcademicUnit: currentClaims.activeAcademicUnit,
      activeRole: targetRole,
      expiresAtEpoch: DateTime.now().add(const Duration(minutes: 30)).millisecondsSinceEpoch ~/ 1000,
    );
    await securityAudit.record(
      userId: user.id,
      schoolId: currentClaims.activeSchoolId,
      action: 'AUTH_ROLE_SWITCH',
      resourceType: 'auth',
      detail: targetRole,
      ipAddress: ipAddress,
      success: true,
    );
    return await _tokenResponse(user, next);
  }

  Future<Map<String, dynamic>> _issueTokensForUser(
    AuthUser user, {
    String? ipAddress,
    String? preferredSchoolId,
  }) async {
    final activeUser = await _normalizeLegacyHrRole(user);
    final schools = await _resolveSchoolContext(activeUser, preferredSchoolId: preferredSchoolId);
    if (!activeUser.roleCodes.contains('superAdmin') && schools.accessibleSchoolIds.isEmpty) {
      return {
        'error': 'No school access',
        'message': 'Your account is not linked to an active school. Contact the platform administrator.',
      };
    }
    final academicUnit = await _defaultAcademicUnitForSchool(activeUser, schools.activeSchoolId);
    final claims = JwtClaims(
      userId: activeUser.id,
      roles: activeUser.roleCodes,
      institutionId: schools.activeSchoolId,
      activeAcademicUnit: academicUnit,
      activeRole: _defaultActiveRole(activeUser),
      expiresAtEpoch: DateTime.now().add(const Duration(minutes: 30)).millisecondsSinceEpoch ~/ 1000,
      accessibleSchoolIds: schools.accessibleSchoolIds,
    );
    return _issueTokensFromClaims(activeUser, claims, ipAddress: ipAddress);
  }

  Future<String?> _preferredSchoolForLogin(String identifier, AuthUser user) async {
    final students = studentRepository;
    if (students == null || ParentLoginResolver.looksLikeEmail(identifier)) return null;
    final parentId = await students.findParentUserIdByAdmissionNo(identifier);
    if (parentId != user.id) return null;
    return students.findSchoolIdByAdmissionNo(identifier);
  }

  Future<({String activeSchoolId, List<String> accessibleSchoolIds})> _resolveSchoolContext(
    AuthUser user, {
    String? preferredSchoolId,
  }) async {
    if (SingleSchoolMode.enabled) {
      return (
        activeSchoolId: Institution.legacySchoolId,
        accessibleSchoolIds: [Institution.legacySchoolId],
      );
    }
    if (user.roleCodes.contains('superAdmin')) {
      final all = await _listActiveSchoolIds();
      // Platform owner is not pinned to a school — school names must not become
      // the product chrome. Only use a school when explicitly preferred.
      final active = preferredSchoolId != null && all.contains(preferredSchoolId)
          ? preferredSchoolId
          : '';
      return (activeSchoolId: active, accessibleSchoolIds: all);
    }
    final allowed = await _membershipSchoolIds(user.id);
    if (allowed.isEmpty) {
      return (
        activeSchoolId: '',
        accessibleSchoolIds: const <String>[],
      );
    }
    final active = preferredSchoolId != null && allowed.contains(preferredSchoolId)
        ? preferredSchoolId
        : allowed.first;
    return (activeSchoolId: active, accessibleSchoolIds: allowed);
  }

  Future<List<String>> _accessibleSchoolIds(AuthUser user, JwtClaims claims) async {
    if (claims.accessibleSchoolIds.isNotEmpty) return claims.accessibleSchoolIds;
    return _resolveSchoolContext(user).then((ctx) => ctx.accessibleSchoolIds);
  }

  Future<List<String>> _membershipSchoolIds(String userId) async {
    final repo = memberships;
    if (repo == null) return const [];
    final ids = await repo.schoolIdsForUser(userId);
    final filtered = ids.where((id) => !Institution.isLegacy(id)).toList();
    return _filterActiveSchoolIds(filtered);
  }

  Future<List<String>> _filterActiveSchoolIds(List<String> schoolIds) async {
    if (schoolIds.isEmpty) return const [];
    final repo = schoolConfig;
    if (repo == null) return schoolIds;
    final active = await repo.listSchools(activeOnly: true);
    final activeIds = active.map((s) => s.id).toSet();
    return schoolIds.where(activeIds.contains).toList();
  }

  Future<bool> _isSchoolActive(String schoolId) async {
    final repo = schoolConfig;
    if (repo == null) return true;
    final school = await repo.getSchool(schoolId);
    return school?.isActive ?? false;
  }

  Future<List<String>> _listActiveSchoolIds() async {
    final repo = schoolConfig;
    if (repo == null) {
      return [Institution.lowerSchoolId, Institution.secondarySchoolId];
    }
    final schools = await repo.listSchools(activeOnly: true);
    return schools
        .map((s) => s.id)
        .where((id) => id.isNotEmpty && !Institution.isLegacy(id))
        .toList()
      ..sort();
  }

  Future<String?> _defaultAcademicUnitForSchool(AuthUser user, String schoolId) async {
    if (schoolId == Institution.lowerSchoolId) {
      if (user.roleCodes.any((r) => r.contains('Secondary') && !r.contains('Lower'))) {
        return null;
      }
      return 'LOWER';
    }
    if (schoolId == Institution.secondarySchoolId) {
      return 'SECONDARY';
    }
    return _defaultAcademicUnit(user);
  }

  Future<String?> _defaultAcademicUnit(AuthUser user) async {
    final fromRole = academicUnitForRole(_defaultActiveRole(user));
    if (fromRole != null) return fromRole;
    final assigned = await unitAssignments.unitsForUser(user.id);
    return assigned.firstOrNull;
  }

  Future<AuthUser> _normalizeLegacyHrRole(AuthUser user) async {
    final hr = hrRepository;
    if (hr == null) return user;
    return LegacyHrRoleService(
      users: userRepository,
      hr: hr,
      memberships: null,
    ).normalizeIfLegacyHr(user);
  }

  Future<Map<String, dynamic>> _issueTokensFromClaims(
    AuthUser user,
    JwtClaims claims, {
    String? ipAddress,
  }) async {
    final access = jwtService.signClaims(claims);
    final refreshClaims = JwtClaims(
      userId: claims.userId,
      roles: claims.roles,
      institutionId: claims.institutionId,
      activeAcademicUnit: claims.activeAcademicUnit,
      activeRole: claims.activeRole,
      expiresAtEpoch: DateTime.now().add(const Duration(days: 14)).millisecondsSinceEpoch ~/ 1000,
      accessibleSchoolIds: claims.accessibleSchoolIds,
    );
    final refresh = jwtService.signClaims(refreshClaims);
    await tokenRepository.save(
      userId: user.id,
      refreshToken: refresh,
      expiresAt: DateTime.fromMillisecondsSinceEpoch(refreshClaims.expiresAtEpoch * 1000),
    );
    return await _tokenResponse(user, claims, accessToken: access, refreshToken: refresh);
  }

  Future<Map<String, dynamic>> _tokenResponse(
    AuthUser user,
    JwtClaims claims, {
    String? accessToken,
    String? refreshToken,
  }) async {
    final accessExpiry = DateTime.fromMillisecondsSinceEpoch(claims.expiresAtEpoch * 1000);
    final refreshExpiry = DateTime.now().add(const Duration(days: 14));
    final extraModuleAccess = await _extraModuleAccessFor(user.id);
    final mfaPolicy = await mfa.policyStatus(userId: user.id, roleCodes: user.roleCodes);
    return {
      'accessToken': accessToken ?? jwtService.signClaims(claims),
      'refreshToken': refreshToken ??
          jwtService.signClaims(JwtClaims(
            userId: claims.userId,
            roles: claims.roles,
            institutionId: claims.institutionId,
            activeAcademicUnit: claims.activeAcademicUnit,
            activeRole: claims.activeRole,
            expiresAtEpoch: refreshExpiry.millisecondsSinceEpoch ~/ 1000,
            accessibleSchoolIds: claims.accessibleSchoolIds,
          )),
      'accessTokenExpiresAt': accessExpiry.toIso8601String(),
      'refreshTokenExpiresAt': refreshExpiry.toIso8601String(),
      'user': {
        'id': user.id,
        'email': user.email,
        'fullName': user.fullName,
      },
      'roles': user.roleCodes,
      'institutionId': claims.institutionId,
      'activeAcademicUnit': claims.activeAcademicUnit,
      'activeSchoolId': claims.institutionId,
      'schoolIds': claims.schoolIds,
      'activeRole': claims.activeRole,
      'mustChangePassword': user.mustChangePassword,
      'mfaPolicy': mfaPolicy,
      if (extraModuleAccess.isNotEmpty) 'extraModuleAccess': extraModuleAccess,
    };
  }

  Future<List<String>> _extraModuleAccessFor(String userId) async {
    final hr = hrRepository;
    if (hr == null) return [];
    final employee = await hr.getEmployeeByUserId(userId);
    return employee?.profile.extraModuleAccess ?? [];
  }

  String _defaultActiveRole(AuthUser user) {
    if (user.roleCodes.contains('administration')) return 'administration';
    if (user.roleCodes.contains('superAdmin')) return 'superAdmin';
    if (user.roleCodes.contains('institutionDirector')) return 'institutionDirector';
    final preferred = DedicatedRoleLanding.preferredActiveRole(user.roleCodes);
    if (preferred != null) return preferred;
    return user.roleCodes.isNotEmpty ? user.roleCodes.first : '';
  }
}
