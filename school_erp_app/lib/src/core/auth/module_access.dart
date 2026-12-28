import 'package:school_erp_app/src/config/modules/module_tab_config.dart';
import 'package:school_erp_app/src/core/auth/user_role.dart';

abstract final class ModuleAccess {
  static bool canManage(ModuleHubConfig config, Set<UserRole> roles) {
    if (roles.contains(UserRole.superAdmin) || roles.contains(UserRole.administration)) {
      return true;
    }
    return switch (config.summaryEndpoint) {
      '/api/v1/academics/summary' => roles.contains(UserRole.academicMaster),
      '/api/v1/boarding/summary' => roles.contains(UserRole.headBoarding) || roles.contains(UserRole.boardingGuardian),
      '/api/v1/health/summary' => roles.contains(UserRole.schoolDoctor) || roles.contains(UserRole.schoolNurse) || roles.contains(UserRole.healthOfficer),
      '/api/v1/security/summary' =>
        roles.contains(UserRole.securityOfficer) ||
        roles.contains(UserRole.headSecurity) ||
        roles.contains(UserRole.securityGuard),
      '/api/v1/discipline/summary' =>
        roles.contains(UserRole.academicMaster) || roles.contains(UserRole.classTeacher),
      '/api/v1/transport/summary' => roles.contains(UserRole.headDriver),
      '/api/v1/kitchen/summary' => roles.contains(UserRole.headChef) || roles.contains(UserRole.kitchenStaff),
      '/api/v1/notifications/summary' => false,
      '/api/v1/parents/summary' => roles.contains(UserRole.academicMaster),
      _ => false,
    };
  }

  static bool canManageNotifications(Set<UserRole> roles) =>
      roles.contains(UserRole.superAdmin) || roles.contains(UserRole.administration);
}
