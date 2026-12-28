import 'package:school_erp_server/src/models/auth_user.dart';
import 'package:school_erp_server/src/models/hr_models.dart';
import 'package:school_erp_server/src/repositories/hr_repository.dart';
import 'package:school_erp_server/src/repositories/user_repository.dart';
import 'package:school_erp_server/src/repositories/user_school_membership_repository.dart';
import 'package:school_erp_server/src/services/dedicated_portal_login.dart';

/// Upgrades legacy HR logins that were provisioned as [accountsStaff] before [hrStaff] existed,
/// and repairs school staff accounts that were saved with no role when the role code was missing.
class LegacyHrRoleService {
  LegacyHrRoleService({
    required UserRepository users,
    required HrRepository hr,
    UserSchoolMembershipRepository? memberships,
  })  : _users = users,
        _hr = hr,
        _memberships = memberships;

  final UserRepository _users;
  final HrRepository _hr;
  final UserSchoolMembershipRepository? _memberships;

  static const _protectedRoles = {'administration', 'superAdmin', 'headmaster'};
  static const _financeDepartmentIds = {'dept-fin'};
  static const _financeDepartmentCodes = {'FIN', 'FINANCE', 'ACC', 'ACCOUNTS'};

  Future<AuthUser> normalizeIfLegacyHr(AuthUser user) async {
    if (user.roleCodes.any(_protectedRoles.contains)) return user;
    if (DedicatedPortalLogin.isDedicated(user)) return user;

    final repaired = await _repairMissingStaffRole(user);
    if (repaired.id != user.id || !_sameRoles(repaired.roleCodes, user.roleCodes)) {
      user = repaired;
    }

    if (!user.roleCodes.contains('accountsStaff')) return user;

    final employee = await _hr.getEmployeeByUserId(user.id);
    if (employee == null) return user;
    if (await _isFinanceAffiliated(employee)) return user;
    if (_hasFinanceExtraAccess(employee)) return user;

    // Only migrate when the HR record itself is still tagged as accountsStaff.
    if (employee.roleId != 'accountsStaff' && employee.profile.systemRole != 'accountsStaff') {
      return user;
    }

    final updatedRoles = user.roleCodes
        .map((role) => role == 'accountsStaff' ? 'hrStaff' : role)
        .toSet()
        .toList();
    if (_sameRoles(user.roleCodes, updatedRoles)) return user;

    await _users.setUserRoles(user.id, updatedRoles);
    await _upgradeEmployeeRole(employee);

    return await _users.findById(user.id) ?? user;
  }

  /// Staff provisioned before [hrStaff] existed in the roles table were left with no role;
  /// the repository then defaulted them to parent in the client.
  Future<AuthUser> _repairMissingStaffRole(AuthUser user) async {
    if (DedicatedPortalLogin.isDedicated(user)) return user;
    if (!_looksRolelessStaff(user)) return user;

    final memberships = _memberships;
    if (memberships == null) return user;

    final schoolIds = await memberships.schoolIdsForUser(user.id);
    if (schoolIds.isEmpty) return user;

    await _users.setUserRoles(user.id, const ['hrStaff']);
    return await _users.findById(user.id) ?? user;
  }

  bool _looksRolelessStaff(AuthUser user) {
    if (user.roleCodes.isEmpty) return true;
    if (user.roleCodes.length == 1 && user.roleCodes.first == 'parent') return true;
    return user.roleCodes.contains('parent') &&
        user.roleCodes.every((role) => role == 'parent' || role == 'hrStaff');
  }

  Future<void> _upgradeEmployeeRole(Employee? employee) async {
    if (employee == null) return;
    if (employee.roleId != 'accountsStaff' && employee.profile.systemRole != 'accountsStaff') {
      return;
    }
    if (await _isFinanceAffiliated(employee)) return;

    final profile = employee.profile.merge({'systemRole': 'hrStaff'});
    await _hr.saveEmployee(
      employee.copyWith(
        roleId: 'hrStaff',
        profile: profile,
        updatedAt: DateTime.now().toUtc().toIso8601String(),
      ),
    );
  }

  Future<bool> _isFinanceAffiliated(Employee? employee) async {
    if (employee == null) return false;
    if (_financeDepartmentIds.contains(employee.departmentId)) return true;

    final departments = await _hr.listDepartments(employee.schoolId);
    final department = departments.where((d) => d.id == employee.departmentId).firstOrNull;
    if (department == null) return false;

    final code = department.code.toUpperCase();
    if (_financeDepartmentCodes.contains(code)) return true;

    final name = department.name.toLowerCase();
    return name.contains('finance') || name.contains('account');
  }

  bool _hasFinanceExtraAccess(Employee? employee) =>
      employee?.profile.extraModuleAccess.contains('finance') ?? false;

  bool _sameRoles(List<String> left, List<String> right) {
    if (left.length != right.length) return false;
    final a = left.toSet();
    final b = right.toSet();
    return a.length == b.length && a.containsAll(b);
  }
}
