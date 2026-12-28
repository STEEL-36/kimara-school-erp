import 'package:school_erp_server/src/models/erp_role.dart';
import 'package:school_erp_server/src/services/rbac_service.dart';

class AutomationPermissions {
  AutomationPermissions(this._rbac);
  final RbacService _rbac;

  bool canAccess(ErpRole role) => _rbac.canAccessAutomation(role);

  bool canManageRules(ErpRole role) => _rbac.canManageAutomation(role);

  bool canExecuteManually(ErpRole role) => canManageRules(role);

  Map<String, dynamic> forRole(ErpRole role) => {
        'canAccess': canAccess(role),
        'canManageRules': canManageRules(role),
        'canExecuteManually': canExecuteManually(role),
      };
}
