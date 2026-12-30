import 'package:school_erp_server/src/models/auth_user.dart';
import 'package:school_erp_server/src/repositories/user_repository.dart';
import 'package:school_erp_server/src/tenant/staff_academic_unit_service.dart';

/// Staff accounts a headmaster may act through when supporting a role workspace.
class HeadmasterSupportService {
  HeadmasterSupportService(this._users, this._staffUnits);

  final UserRepository _users;
  final StaffAcademicUnitService _staffUnits;

  /// Primary module role → all ERP role codes that belong to that workspace.
  static const roleVariants = <String, List<String>>{
    'academicMaster': ['academicMaster', 'academicMasterLower', 'academicMasterSecondary', 'academicStaff'],
    'classTeacher': ['classTeacher'],
    'subjectTeacher': ['subjectTeacher', 'teacher', 'teacherLower', 'teacherSecondary'],
    'accountsStaff': ['accountsStaff', 'chiefAccountant', 'procurementAccountant', 'cashier'],
    'cashier': ['cashier'],
    'procurementAccountant': ['procurementAccountant'],
    'chiefAccountant': ['chiefAccountant'],
    'hrStaff': ['hrStaff'],
    'headDriver': ['headDriver'],
    'driver': ['driver'],
    'headBoarding': ['headBoarding'],
    'boardingGuardian': ['boardingGuardian'],
    'schoolDoctor': ['schoolDoctor', 'healthOfficer'],
    'schoolNurse': ['schoolNurse', 'healthOfficer'],
    'headSecurity': ['headSecurity', 'securityOfficer'],
    'securityGuard': ['securityGuard', 'securityOfficer'],
    'disciplineOfficer': ['disciplineOfficer'],
    'headChef': ['headChef', 'kitchenStaff'],
    'schoolSecretary': ['schoolSecretary'],
    'printingOfficer': ['printingOfficer'],
  };

  static List<String> rolesForModule(String primaryRole) =>
      roleVariants[primaryRole] ?? [primaryRole];

  Future<List<Map<String, dynamic>>> listStaffForRole({
    required String schoolId,
    required String roleCode,
    String? academicUnit,
  }) async {
    final accepted = rolesForModule(roleCode.trim());
    if (accepted.isEmpty) return const [];

    final users = await _users.listUsersForSchool(schoolId);
    final items = <Map<String, dynamic>>[];
    for (final user in users) {
      if (!user.isActive || user.roleCodes.contains('parent')) continue;
      final matched = _matchedSupportRole(user, accepted);
      if (matched == null) continue;
      if (!await _staffUnits.staffBelongsToUnit(
        userId: user.id,
        roleCodes: user.roleCodes,
        filterUnit: academicUnit,
      )) {
        continue;
      }
      items.add({
        'id': user.id,
        'email': user.email,
        'fullName': user.fullName,
        'roles': user.roleCodes,
        'supportRole': matched,
      });
    }
    items.sort((a, b) => (a['fullName'] as String).compareTo(b['fullName'] as String));
    return items;
  }

  static String? _matchedSupportRole(AuthUser user, List<String> accepted) {
    for (final role in accepted) {
      if (user.roleCodes.contains(role)) return role;
    }
    return null;
  }
}
