class AuthUser {
  const AuthUser({
    required this.id,
    required this.email,
    required this.fullName,
    required this.roleCodes,
    this.isActive = true,
    this.mustChangePassword = false,
  });

  final String id;
  final String email;
  final String fullName;
  final List<String> roleCodes;
  final bool isActive;
  final bool mustChangePassword;
}
