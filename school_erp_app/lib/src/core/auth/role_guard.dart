import 'package:school_erp_app/src/core/auth/user_role.dart';

class RoleGuard {
  const RoleGuard._();

  static bool hasAnyRole(Set<UserRole> userRoles, Set<UserRole> allowedRoles) {
    for (final role in userRoles) {
      if (allowedRoles.contains(role)) return true;
    }
    return false;
  }
}
