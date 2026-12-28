import 'package:school_erp_app/src/core/auth/role_access.dart';
import 'package:school_erp_app/src/core/auth/role_aliases.dart';
import 'package:school_erp_app/src/core/auth/user_role.dart';
import 'package:school_erp_app/src/core/config/deployment_config.dart';

class AuthSession {
  const AuthSession({
    required this.userId,
    required this.email,
    required this.fullName,
    required this.roles,
    required this.accessToken,
    required this.refreshToken,
    required this.institutionId,
    this.activeAcademicUnit,
    required this.activeRoleCode,
    this.mustChangePassword = false,
    this.extraModuleAccess = const [],
    List<String>? schoolIds,
    String? activeSchoolId,
  })  : _legacySchoolIds = schoolIds,
        _legacyActiveSchoolId = activeSchoolId;

  final String userId;
  final String email;
  final String fullName;
  final Set<UserRole> roles;
  final String accessToken;
  final String refreshToken;
  final String institutionId;
  final String? activeAcademicUnit;
  final String activeRoleCode;
  final bool mustChangePassword;
  final List<String> extraModuleAccess;
  final List<String>? _legacySchoolIds;
  final String? _legacyActiveSchoolId;

  List<String> get schoolIds =>
      _legacySchoolIds ?? (institutionId.isNotEmpty ? [institutionId] : const []);

  String get activeSchoolId => institutionId.isNotEmpty ? institutionId : (_legacyActiveSchoolId ?? '');

  String get primaryRoleCode {
    if (activeRoleCode.isNotEmpty) return activeRoleCode;
    if (roles.contains(UserRole.administration)) return UserRole.administration.name;
    if (roles.contains(UserRole.institutionDirector)) return UserRole.institutionDirector.name;
    if (roles.contains(UserRole.parent)) return UserRole.parent.name;
    return roles.first.name;
  }

  bool get canSwitchSchool => !DeploymentConfig.singleInstitution && schoolIds.length > 1;

  bool get canSwitchAcademicUnit =>
      DeploymentConfig.singleInstitution && roles.any(isAcademicUnitScopedRole);

  bool get canSwitchRole => roles.length > 1;

  AuthSession copyWith({
    String? userId,
    String? email,
    String? fullName,
    Set<UserRole>? roles,
    String? accessToken,
    String? refreshToken,
    String? institutionId,
    String? activeAcademicUnit,
    String? activeRoleCode,
    bool? mustChangePassword,
    List<String>? extraModuleAccess,
  }) {
    return AuthSession(
      userId: userId ?? this.userId,
      email: email ?? this.email,
      fullName: fullName ?? this.fullName,
      roles: roles ?? this.roles,
      accessToken: accessToken ?? this.accessToken,
      refreshToken: refreshToken ?? this.refreshToken,
      institutionId: institutionId ?? this.institutionId,
      activeAcademicUnit: activeAcademicUnit ?? this.activeAcademicUnit,
      activeRoleCode: activeRoleCode ?? this.activeRoleCode,
      mustChangePassword: mustChangePassword ?? this.mustChangePassword,
      extraModuleAccess: extraModuleAccess ?? this.extraModuleAccess,
    );
  }

  static AuthSession fromLoginResponse(Map<String, dynamic> result, {Set<UserRole>? roles}) {
    final user = result['user'] as Map<String, dynamic>? ?? {};
    final roleList = roles ??
        userRolesFromCodes(result['roles'] as List<dynamic>? ?? user['roles'] as List<dynamic>? ?? []);
    // Platform accounts may have no school — do not invent a default tenant.
    final institution = result['institutionId'] as String? ??
        result['activeSchoolId'] as String? ??
        '';
    final activeRole = result['activeRole'] as String? ?? roleList.firstOrNull?.name ?? '';
    return AuthSession(
      userId: user['id'] as String? ?? '',
      email: user['email'] as String? ?? '',
      fullName: user['fullName'] as String? ?? 'User',
      roles: roleList.isEmpty ? {UserRole.administration} : roleList,
      accessToken: result['accessToken'] as String? ?? '',
      refreshToken: result['refreshToken'] as String? ?? '',
      institutionId: institution,
      activeAcademicUnit: result['activeAcademicUnit'] as String?,
      activeRoleCode: activeRole,
      mustChangePassword: result['mustChangePassword'] as bool? ?? false,
      extraModuleAccess: extraModuleAccessForRoles(
        roleList.isEmpty ? {UserRole.administration} : roleList,
        (result['extraModuleAccess'] as List? ?? []).map((e) => e.toString()).where((e) => e.isNotEmpty).toList(),
      ),
      schoolIds: (result['schoolIds'] as List<dynamic>? ?? []).map((e) => e.toString()).toList(),
      activeSchoolId: result['activeSchoolId'] as String?,
    );
  }
}
