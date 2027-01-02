import 'package:school_erp_server/src/models/erp_role.dart';
import 'package:school_erp_server/src/services/rbac_service.dart';

class HrPermissions {
  HrPermissions(this._rbac);
  final RbacService _rbac;

  bool canAccess(ErpRole role) => _rbac.canAccessHr(role);

  /// HR officers, Headmasters, and School Admins can register/update employee records;
  /// login credential assignment remains controlled by `canAssignStaffProfiles`.
  bool canManageEmployees(ErpRole role) =>
      role == ErpRole.superAdmin ||
      role == ErpRole.administration ||
      role == ErpRole.headmaster ||
      role == ErpRole.headmasterLower ||
      role == ErpRole.headmasterSecondary ||
      role == ErpRole.hrStaff ||
      role == ErpRole.accountsStaff ||
      role == ErpRole.chiefAccountant ||
      role == ErpRole.schoolSecretary;

  bool canAssignStaffProfiles(ErpRole role) =>
      role == ErpRole.administration || role == ErpRole.superAdmin;

  bool canProcessPayroll(ErpRole role) => _rbac.canProcessPayroll(role);

  bool canApproveStaffLeave(ErpRole role) =>
      role == ErpRole.headmaster ||
      role == ErpRole.administration ||
      role == ErpRole.superAdmin ||
      role == ErpRole.academicMaster ||
      role == ErpRole.hrStaff;

  bool canFinalApproveLeave(ErpRole role) =>
      role == ErpRole.headmaster ||
      role == ErpRole.administration ||
      role == ErpRole.superAdmin;

  Map<String, dynamic> forRole(ErpRole role) => {
        'canAccess': canAccess(role),
        'canManageEmployees': canManageEmployees(role),
        'canAssignStaffProfiles': canAssignStaffProfiles(role),
        'canProcessPayroll': canProcessPayroll(role),
        'canApproveLeave': canApproveStaffLeave(role),
        'canFinalApproveLeave': canFinalApproveLeave(role),
      };
}
