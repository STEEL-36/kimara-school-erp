/// Claims embedded in access tokens (never trust client headers for these values).
class JwtClaims {
  const JwtClaims({
    required this.userId,
    required this.roles,
    required this.institutionId,
    this.activeAcademicUnit,
    required this.activeRole,
    required this.expiresAtEpoch,
    List<String>? accessibleSchoolIds,
    // Legacy — read-only from old tokens
    List<String>? schoolIds,
    String? activeSchoolId,
  })  : accessibleSchoolIds = accessibleSchoolIds ?? const [],
        _legacySchoolIds = schoolIds,
        _legacyActiveSchoolId = activeSchoolId;

  final String userId;
  final List<String> roles;
  final String institutionId;
  final String? activeAcademicUnit;
  final String activeRole;
  final int expiresAtEpoch;
  final List<String> accessibleSchoolIds;
  final List<String>? _legacySchoolIds;
  final String? _legacyActiveSchoolId;

  /// Active school / institution context.
  String get activeSchoolId =>
      institutionId.isNotEmpty ? institutionId : (_legacyActiveSchoolId ?? '');

  List<String> get schoolIds {
    if (accessibleSchoolIds.isNotEmpty) return List.unmodifiable(accessibleSchoolIds);
    if (institutionId.isNotEmpty) return [institutionId];
    final legacy = _legacySchoolIds ?? [];
    return legacy.where((s) => s != '*').toList();
  }

  Map<String, dynamic> toJson() => {
        'userId': userId,
        'roles': roles,
        'institutionId': institutionId,
        if (activeAcademicUnit != null && activeAcademicUnit!.isNotEmpty)
          'activeAcademicUnit': activeAcademicUnit,
        'activeRole': activeRole,
        'exp': expiresAtEpoch,
        if (accessibleSchoolIds.isNotEmpty) 'accessibleSchoolIds': accessibleSchoolIds,
      };

  factory JwtClaims.fromJson(Map<String, dynamic> json) {
    final institution = json['institutionId'] as String? ??
        json['activeSchoolId'] as String? ??
        (json['schoolIds'] as List?)?.cast<String>().where((s) => s != '*').firstOrNull ??
        '';
    final accessible = (json['accessibleSchoolIds'] as List? ?? json['schoolIds'] as List? ?? [])
        .map((e) => '$e')
        .where((s) => s.isNotEmpty && s != '*')
        .toList();
    return JwtClaims(
      userId: json['userId'] as String? ?? '',
      roles: (json['roles'] as List? ?? []).map((e) => '$e').toList(),
      institutionId: institution,
      activeAcademicUnit: json['activeAcademicUnit'] as String?,
      activeRole: json['activeRole'] as String? ?? '',
      expiresAtEpoch: (json['exp'] as num?)?.toInt() ?? 0,
      accessibleSchoolIds: accessible,
      schoolIds: (json['schoolIds'] as List? ?? []).map((e) => '$e').toList(),
      activeSchoolId: json['activeSchoolId'] as String?,
    );
  }

  bool get isPlatformScope => roles.contains('superAdmin');
}
