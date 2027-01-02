import 'dart:math';

import 'package:school_erp_server/src/models/auth_user.dart';
import 'package:school_erp_server/src/models/erp_role.dart';
import 'package:school_erp_server/src/models/hr_models.dart';
import 'package:school_erp_server/src/repositories/communication_center_repository.dart';
import 'package:school_erp_server/src/repositories/finance_repository.dart';
import 'package:school_erp_server/src/repositories/hr_repository.dart';
import 'package:school_erp_server/src/repositories/student_repository.dart';
import 'package:school_erp_server/src/repositories/user_repository.dart';
import 'package:school_erp_server/src/repositories/user_school_membership_repository.dart';
import 'package:school_erp_server/src/repositories/workflow_state_repository.dart';
import 'package:school_erp_server/src/auth/password_hasher.dart';
import 'package:school_erp_server/src/auth/password_policy.dart';
import 'package:school_erp_server/src/services/dedicated_portal_login.dart';
import 'package:school_erp_server/src/services/school_user_provisioning_service.dart';

/// School administrator: create HR/staff logins and assign system profiles to HR records.
class SchoolUserManagementService {
  SchoolUserManagementService({
    required SchoolUserProvisioningService provisioning,
    required UserRepository users,
    required UserSchoolMembershipRepository memberships,
    required HrRepository hr,
    StudentRepository? students,
    FinanceRepository? finance,
    WorkflowStateRepository? workflowStates,
    CommunicationCenterRepository? communications,
  })  : _provisioning = provisioning,
        _users = users,
        _memberships = memberships,
        _hr = hr,
        _students = students,
        _finance = finance,
        _workflowStates = workflowStates,
        _communications = communications;

  final SchoolUserProvisioningService _provisioning;
  final UserRepository _users;
  final UserSchoolMembershipRepository _memberships;
  final HrRepository _hr;
  final StudentRepository? _students;
  final FinanceRepository? _finance;
  final WorkflowStateRepository? _workflowStates;
  final CommunicationCenterRepository? _communications;

  static const hrRoleCode = 'hrStaff';

  static const assignableRoles = [
    ('hrStaff', 'HR officer'),
    ('cashier', 'Cashier'),
    ('procurementAccountant', 'Procurement Accountant'),
    ('chiefAccountant', 'Chief Accountant'),
    ('accountsStaff', 'Accounts / Finance (Legacy)'),
    ('headmaster', 'Headmaster'),
    ('headmasterLower', 'Headmaster (Lower)'),
    ('headmasterSecondary', 'Headmaster (Secondary)'),
    ('academicMaster', 'Academic Master'),
    ('academicMasterLower', 'Academic Master (Lower)'),
    ('academicMasterSecondary', 'Academic Master (Secondary)'),
    ('academicStaff', 'Academic Staff / HOD'),
    ('classTeacher', 'Class Teacher'),
    ('subjectTeacher', 'Subject Teacher'),
    ('teacher', 'Teacher'),
    ('teacherLower', 'Teacher (Lower)'),
    ('teacherSecondary', 'Teacher (Secondary)'),
    ('headBoarding', 'Head Matron / Patron'),
    ('boardingGuardian', 'Matron / Patron'),
    ('schoolSecretary', 'Secretary'),
    ('schoolDoctor', 'School Doctor'),
    ('schoolNurse', 'Nurse'),
    ('healthOfficer', 'Health Officer'),
    ('headDriver', 'Head Driver'),
    ('driver', 'Driver'),
    ('headSecurity', 'Head Security'),
    ('securityOfficer', 'Security Officer'),
    ('securityGuard', 'Security Guard'),
    ('headChef', 'Head Chef'),
    ('kitchenStaff', 'Kitchen Staff'),
    ('disciplineOfficer', 'Discipline Officer'),
    ('printingOfficer', 'Printing Officer'),
    ('librarian', 'Librarian'),
    ('storekeeper', 'Storekeeper / Inventory'),
    ('schoolDirector', 'School Director'),
    ('institutionDirector', 'Institution Director'),
  ];

  static const extraModuleOptions = [
    ('hr', 'Human resources'),
    ('finance', 'Finance'),
    ('students', 'Students'),
    ('parents', 'Parents'),
    ('academics', 'Academics'),
    ('reports', 'Reports'),
    ('communication', 'Communication'),
  ];

  Future<List<Map<String, dynamic>>> listSchoolUsers(String schoolId) async {
    final users = await _users.listUsersForSchool(schoolId);
    final employees = await _hr.listEmployees(schoolId);
    final byUserId = {for (final e in employees) if (e.userId != null && e.userId!.isNotEmpty) e.userId!: e};
    final depts = {for (final d in await _hr.listDepartments(schoolId)) d.id: d.name};

    return users.map((u) {
      final employee = byUserId[u.id];
      return _userJson(
        u,
        employee,
        departmentName: employee != null ? depts[employee.departmentId] : null,
      );
    }).toList();
  }

  Future<Map<String, dynamic>> getSchoolUser(String schoolId, String userId) async {
    final user = await _ensureSchoolMember(schoolId, userId);
    final employee = await _hr.getEmployeeByUserId(userId);
    return _userJson(user, employee);
  }

  Map<String, dynamic> _userJson(AuthUser user, Employee? employee, {String? departmentName}) {
    final primary = employee?.profile.systemRole ?? employee?.roleId ?? user.roleCodes.firstOrNull ?? '';
    final additional = employee?.profile.additionalRoles ??
        user.roleCodes.where((r) => r != primary).toList();
    return {
      'id': user.id,
      'email': user.email,
      'fullName': user.fullName,
      'roles': user.roleCodes,
      'primaryRole': primary,
      'additionalRoles': additional,
      'extraModuleAccess': employee?.profile.extraModuleAccess ?? const [],
      'mustChangePassword': user.mustChangePassword,
      'isActive': user.isActive,
      if (employee != null) ...{
        'employeeId': employee.id,
        'departmentId': employee.departmentId,
        if (departmentName != null) 'departmentName': departmentName,
      },
    };
  }

  Future<Map<String, dynamic>> createStaffUser(String schoolId, Map<String, dynamic> body) async {
    final role = (body['role'] as String? ?? hrRoleCode).trim();
    if (role == ErpRole.superAdmin.name || role == ErpRole.administration.name) {
      throw ArgumentError('Cannot create platform or school admin accounts here');
    }
    if (role != hrRoleCode && role != ErpRole.parent.name) {
      throw ArgumentError(
        'Only the HR officer (hrStaff) account can be created directly by School Administrator. '
        'Add all other staff as employees in HR first, then create their account from Pending HR Profiles.',
      );
    }
    final phone = (body['phone'] as String? ?? '').trim();
    final created = await _provisioning.provision(
      schoolId: schoolId,
      email: body['email'] as String? ?? '',
      fullName: body['fullName'] as String? ?? '',
      roleCode: role,
      temporaryPassword: body['temporaryPassword'] as String?,
      phone: phone,
    );
    if (role == hrRoleCode) {
      await _ensureEmployeeForUser(
        schoolId: schoolId,
        userId: created['userId'] as String,
        fullName: created['fullName'] as String,
        email: created['email'] as String,
        roleCode: created['role'] as String,
        phone: phone,
      );
    }
    return created;
  }

  /// Creates HR employee rows for school staff logins that do not yet have records.
  Future<void> syncMissingEmployeeRecords(String schoolId) async {
    await _ensureDefaultDepartments(schoolId);
    final users = await _users.listUsersForSchool(schoolId);
    for (final user in users) {
      if (DedicatedPortalLogin.isDedicated(user)) continue;
      if (user.roleCodes.contains(ErpRole.superAdmin.name) ||
          user.roleCodes.contains(ErpRole.administration.name) ||
          user.roleCodes.contains(ErpRole.student.name) ||
          user.roleCodes.contains(ErpRole.parent.name)) {
        continue;
      }
      final existing = await _hr.getEmployeeByUserId(user.id);
      if (existing != null) continue;
      await _ensureEmployeeForUser(
        schoolId: schoolId,
        userId: user.id,
        fullName: user.fullName,
        email: user.email,
        roleCode: user.roleCodes.firstOrNull ?? hrRoleCode,
      );
    }
  }

  Future<List<Map<String, dynamic>>> listEmployeesPendingProfile(String schoolId) async {
    final employees = await _hr.listEmployees(schoolId);
    final depts = {for (final d in await _hr.listDepartments(schoolId)) d.id: d.name};
    return employees
        .where((e) => e.userId == null || e.userId!.isEmpty)
        .map(
          (e) => {
            ...e.toJson(departmentName: depts[e.departmentId]),
            'pendingProfile': true,
          },
        )
        .toList();
  }

  Future<Map<String, dynamic>> assignEmployeeProfile(
    String schoolId,
    String employeeId,
    Map<String, dynamic> body,
  ) async {
    final employee = await _hr.getEmployee(employeeId);
    if (employee == null) throw StateError('Employee not found');
    if (employee.schoolId != schoolId) throw ArgumentError('Employee belongs to another school');

    final primary = ((body['role'] as String? ?? body['primaryRole'] as String? ?? '').trim().isNotEmpty
            ? (body['role'] as String? ?? body['primaryRole'] as String?)
            : employee.roleId)!
        .trim();
    if (primary.isEmpty) throw ArgumentError('System role is required');

    final additionalRoles = _stringList(body['additionalRoles']);
    final extraModuleAccess = _sanitizeExtraModules(_stringList(body['extraModuleAccess']));
    _validateAdditionalRoles(primary, additionalRoles);
    _validateExtraModulesForRole(primary, extraModuleAccess);

    final bodyEmail = (body['email'] as String? ?? '').trim().toLowerCase();
    final email = bodyEmail.isNotEmpty ? bodyEmail : employee.email.trim().toLowerCase();
    if (email.isEmpty) throw ArgumentError('Employee email is required for system access');
    final bodyPhone = (body['phone'] as String? ?? '').trim();
    final phone = bodyPhone.isNotEmpty ? bodyPhone : employee.phone.trim();

    Map<String, dynamic>? createdUser;
    var userId = employee.userId ?? '';

    if (userId.isEmpty) {
      final existing = await _users.findByEmail(email);
      if (existing != null) {
        userId = existing.id;
        await _memberships.addMembership(userId: userId, schoolId: schoolId);
        await _users.setUserRoles(userId, _allRoles(primary, additionalRoles));
      } else {
        final effectiveRoles = _allRoles(primary, additionalRoles);
        createdUser = await _provisioning.provision(
          schoolId: schoolId,
          email: email,
          fullName: employee.fullName,
          roleCode: primary,
          temporaryPassword: body['temporaryPassword'] as String?,
          phone: phone,
          roles: effectiveRoles,
        );
        userId = createdUser['userId'] as String;
        if (additionalRoles.isNotEmpty) {
          await _users.setUserRoles(userId, effectiveRoles);
        }
      }
    } else {
      await _memberships.addMembership(userId: userId, schoolId: schoolId);
      await _users.setUserRoles(userId, _allRoles(primary, additionalRoles));
    }

    final updated = Employee.fromBody(
      schoolId,
      {
        'userId': userId,
        'roleId': primary,
        if (phone.isNotEmpty) 'phone': phone,
        'profile': {
          ...employee.profile.toJson(),
          'systemRole': primary,
          'additionalRoles': additionalRoles,
          'extraModuleAccess': extraModuleAccess,
          'username': email,
          'accountStatus': 'ACTIVE',
        },
      },
      existing: employee,
    );
    await _hr.saveEmployee(updated);
    if (_communications != null) {
      final reqItem = await _communications.getById('hr-pending-emp-${employee.id}');
      if (reqItem != null) {
        await _communications.save(reqItem.copyWith(status: 'APPROVED'));
      }
    }

    return {
      'employee': updated.toJson(),
      if (createdUser != null) 'userAccount': createdUser,
      'message': createdUser != null
          ? 'Profile assigned. Share the temporary password securely.'
          : 'Profile linked to existing user account.',
    };
  }

  Future<Map<String, dynamic>> updateUserAccess(
    String schoolId,
    String userId,
    Map<String, dynamic> body,
  ) async {
    await _ensureSchoolMember(schoolId, userId);
    final user = await _users.findById(userId);
    if (user == null) throw StateError('User not found');

    final primary = (body['primaryRole'] as String? ?? body['role'] as String? ?? user.roleCodes.firstOrNull ?? '')
        .trim();
    if (primary.isEmpty) throw ArgumentError('Primary role is required');

    final additionalRoles = _stringList(body['additionalRoles']);
    final extraModuleAccess = _sanitizeExtraModules(_stringList(body['extraModuleAccess']));
    _validateAdditionalRoles(primary, additionalRoles);
    _validateExtraModulesForRole(primary, extraModuleAccess);
    await _users.setUserRoles(userId, _allRoles(primary, additionalRoles));

    final employee = await _hr.getEmployeeByUserId(userId);
    if (employee != null) {
      final profile = employee.profile.merge({
        'systemRole': primary,
        'additionalRoles': additionalRoles,
        'extraModuleAccess': extraModuleAccess,
      });
      await _hr.saveEmployee(
        employee.copyWith(roleId: primary, profile: profile, updatedAt: DateTime.now().toUtc().toIso8601String()),
      );
    }

    return {'status': 'updated', 'userId': userId};
  }

  /// Update staff login profile (name, email) and optionally set a new temporary password.
  Future<Map<String, dynamic>> updateSchoolStaffAccount(
    String schoolId,
    String userId,
    Map<String, dynamic> body,
  ) async {
    await _ensureEditableSchoolStaffUser(schoolId, userId);

    final fullName = body['fullName'] as String?;
    final email = body['email'] as String?;
    final hasProfileChange = (fullName?.trim().isNotEmpty == true) || (email?.trim().isNotEmpty == true);
    if (hasProfileChange) {
      await _users.updateUserProfile(
        userId: userId,
        fullName: fullName?.trim(),
        email: email?.trim(),
      );
      await _syncEmployeeFromUser(userId, fullName: fullName?.trim(), email: email?.trim());
    }

    String? temporaryPassword;
    if (body.containsKey('temporaryPassword')) {
      var password = (body['temporaryPassword'] as String? ?? '').trim();
      if (password.isEmpty) {
        password = _generateTemporaryPassword();
      } else {
        final policy = PasswordPolicy.validate(password);
        if (!policy.valid) {
          throw ArgumentError('Temporary password does not meet policy: ${policy.errors.join(' ')}');
        }
      }
      final updated = await _users.updatePasswordHash(
        userId,
        PasswordHasher.hash(password),
        clearMustChangePassword: false,
      );
      if (!updated) throw StateError('Could not update password');
      temporaryPassword = password;
    }

    final refreshed = await _users.findById(userId);
    if (refreshed == null) throw StateError('User not found');
    final employee = await _hr.getEmployeeByUserId(userId);
    final resetPhone = (body['phone'] as String? ?? employee?.phone ?? '').trim();

    Map<String, dynamic>? smsDelivery;
    if (temporaryPassword != null && resetPhone.isNotEmpty) {
      final roleDisplay = refreshed.roleCodes.isNotEmpty
          ? refreshed.roleCodes.join(', ')
          : (employee?.roleId ?? '');
      smsDelivery = await _provisioning.sendCredentialsSms(
        schoolId: schoolId,
        userId: '${userId}-reset-${DateTime.now().millisecondsSinceEpoch}',
        phone: resetPhone,
        email: refreshed.email,
        fullName: refreshed.fullName,
        password: temporaryPassword,
        roleCode: roleDisplay,
      );
    }

    return {
      ..._userJson(refreshed, employee),
      if (temporaryPassword != null) 'temporaryPassword': temporaryPassword,
      if (smsDelivery != null) 'smsDelivery': smsDelivery,
      if (temporaryPassword != null)
        'message':
            'Temporary password set. Share it securely — the user must choose a new password on next login.',
    };
  }

  /// Revokes a staff login for this school and unlinks the HR employee record.
  /// Does not delete the global user row (audit trail). Blocks school/platform admins.
  Future<Map<String, dynamic>> deleteSchoolStaffAccount(
    String schoolId,
    String userId, {
    String? actorUserId,
  }) async {
    if (actorUserId != null && actorUserId == userId) {
      throw ArgumentError('You cannot remove your own login while signed in');
    }

    final user = await _users.findById(userId);
    if (user == null) throw StateError('User not found');

    if (!await _memberships.isMember(userId, schoolId)) {
      throw ArgumentError('User is not linked to this school');
    }

    if (user.roleCodes.contains(ErpRole.administration.name) ||
        user.roleCodes.contains(ErpRole.superAdmin.name)) {
      throw ArgumentError('School administrator and platform owner accounts cannot be removed here');
    }

    await _memberships.removeMembership(userId: userId, schoolId: schoolId);

    final employee = await _hr.getEmployeeByUserId(userId);
    if (employee != null && employee.schoolId == schoolId) {
      final profile = employee.profile.merge({
        'systemRole': null,
        'additionalRoles': <String>[],
        'extraModuleAccess': <String>[],
        'accountStatus': 'REVOKED',
      });
      await _hr.saveEmployee(
        employee.copyWith(
          clearUserId: true,
          profile: profile,
          updatedAt: DateTime.now().toUtc().toIso8601String(),
        ),
      );
    }

    return {
      'status': 'deleted',
      'userId': userId,
      'message': 'Staff login removed. The employee can be assigned a new login from Awaiting login.',
    };
  }

  Map<String, dynamic> extraAccessOptions() => {
        'roles': assignableRoles.map((r) => {'code': r.$1, 'label': r.$2}).toList(),
        'modules': extraModuleOptions.map((m) => {'code': m.$1, 'label': m.$2}).toList(),
      };

  /// KPIs for school administration hub — staff logins, HR linkage, access health.
  Future<Map<String, dynamic>> administrationOverview(String schoolId) async {
    final users = await listSchoolUsers(schoolId);
    final pending = await listEmployeesPendingProfile(schoolId);
    final employees = await _hr.listEmployees(schoolId);
    final linked = employees.where((e) => e.userId != null && e.userId!.isNotEmpty).length;
    final activeLogins = users.where((u) => u['isActive'] != false).length;
    final tempPasswordPending = users.where((u) => u['mustChangePassword'] == true).length;

    final studentList = _students != null ? await _students.listStudents(schoolId: schoolId) : const [];
    final invoices = _finance != null ? await _finance.listInvoicesForSchool(schoolId) : const [];
    var feeBalanceTzs = 0.0;
    var feeDefaulters = 0;
    for (final inv in invoices) {
      final balance = inv.amountDue - inv.amountPaid;
      if (balance > 0) {
        feeBalanceTzs += balance;
        feeDefaulters++;
      }
    }
    final openWorkflows = _workflowStates != null ? await _workflowStates.listOpenForSchool(schoolId) : const [];

    return {
      'schoolLogins': users.length,
      'activeLogins': activeLogins,
      'pendingProfileAssignments': pending.length,
      'pendingStaffLogins': pending.length,
      'tempPasswordPending': tempPasswordPending,
      'hrEmployees': employees.length,
      'totalEmployees': employees.length,
      'linkedEmployees': linked,
      'unlinkedEmployees': employees.length - linked,
      'totalStudents': studentList.length,
      'feeBalanceTzs': feeBalanceTzs.round(),
      'feeDefaulters': feeDefaulters,
      'pendingWorkflows': openWorkflows.length,
      'recentLogins': users.take(8).toList(),
      'pendingProfiles': pending.take(8).toList(),
    };
  }

  List<String> _allRoles(String primary, List<String> additional) =>
      {primary, ...additional}.where((r) => r.trim().isNotEmpty).toList();

  List<String> _stringList(Object? raw) {
    if (raw is! List) return const [];
    return raw.map((e) => e.toString()).where((e) => e.isNotEmpty).toList();
  }

  void _validateAdditionalRoles(String primary, List<String> additional) {
    if (additional.contains(primary)) {
      throw ArgumentError('Additional roles cannot duplicate the primary role');
    }
    for (final role in additional) {
      if (role == ErpRole.superAdmin.name || role == ErpRole.administration.name) {
        throw ArgumentError('Cannot assign elevated roles as additional roles');
      }
    }
  }

  void _validateExtraModules(List<String> modules) {
    final allowed = extraModuleOptions.map((e) => e.$1).toSet();
    for (final module in modules) {
      if (!allowed.contains(module)) {
        throw ArgumentError('Unknown module access: $module');
      }
    }
  }

  List<String> _sanitizeExtraModules(List<String> modules) {
    final allowed = extraModuleOptions.map((e) => e.$1).toSet();
    return modules.where(allowed.contains).toList();
  }

  void _validateExtraModulesForRole(String primaryRole, List<String> modules) {
    _validateExtraModules(modules);
    if (primaryRole == hrRoleCode) {
      const blocked = {'students', 'parents', 'finance'};
      for (final module in modules) {
        if (blocked.contains(module)) {
          throw ArgumentError('HR officers cannot be granted $module access');
        }
      }
      return;
    }
    if (primaryRole == ErpRole.subjectTeacher.name) {
      const blocked = {'students', 'academics'};
      for (final module in modules) {
        if (blocked.contains(module)) {
          throw ArgumentError('Subject teachers use the subject-teacher workspace — cannot grant $module access');
        }
      }
    }
  }

  Future<AuthUser> _ensureSchoolMember(String schoolId, String userId) async {
    final user = await _users.findById(userId);
    if (user == null) throw StateError('User not found');
    if (!await _memberships.isMember(userId, schoolId)) {
      throw ArgumentError('User is not linked to this school');
    }
    return user;
  }

  Future<AuthUser> _ensureEditableSchoolStaffUser(String schoolId, String userId) async {
    final user = await _ensureSchoolMember(schoolId, userId);
    if (user.roleCodes.contains(ErpRole.administration.name) ||
        user.roleCodes.contains(ErpRole.superAdmin.name)) {
      throw ArgumentError('Platform and school administrator accounts cannot be edited here');
    }
    return user;
  }

  Future<void> _syncEmployeeFromUser(
    String userId, {
    String? fullName,
    String? email,
  }) async {
    final employee = await _hr.getEmployeeByUserId(userId);
    if (employee == null) return;

    final profile = employee.profile;
    final nextProfile = email != null && email.isNotEmpty
        ? profile.merge({'username': email.trim().toLowerCase()})
        : profile;

    await _hr.saveEmployee(
      employee.copyWith(
        email: email?.isNotEmpty == true ? email!.trim().toLowerCase() : employee.email,
        profile: nextProfile,
        updatedAt: DateTime.now().toUtc().toIso8601String(),
      ),
    );
  }

  Future<void> _ensureEmployeeForUser({
    required String schoolId,
    required String userId,
    required String fullName,
    required String email,
    required String roleCode,
    String? phone,
  }) async {
    if (await _hr.getEmployeeByUserId(userId) != null) return;

    await _ensureDefaultDepartments(schoolId);
    final depts = await _hr.listDepartments(schoolId);
    final dept = _departmentForRole(depts, roleCode) ??
        depts.where((d) => d.code == 'ADMIN').firstOrNull ??
        depts.firstOrNull;
    if (dept == null) return;

    final parts = fullName.trim().split(RegExp(r'\s+'));
    final firstName = parts.isNotEmpty ? parts.first : 'Staff';
    final lastName = parts.length > 1 ? parts.sublist(1).join(' ') : 'Member';
    final employeeNumber = await _nextEmployeeNumber(schoolId);
    final today = DateTime.now().toIso8601String().substring(0, 10);

    await _hr.saveEmployee(
      Employee.fromBody(
        schoolId,
        {
          'id': 'emp-$userId',
          'userId': userId,
          'employeeNumber': employeeNumber,
          'firstName': firstName,
          'lastName': lastName,
          'gender': 'UNSPECIFIED',
          'email': email.trim().toLowerCase(),
          if ((phone ?? '').trim().isNotEmpty) 'phone': phone!.trim(),
          'departmentId': dept.id,
          'roleId': roleCode,
          'employmentType': EmploymentType.permanent.wire,
          'hireDate': today,
          'status': EmployeeStatus.active.wire,
          'profile': {'systemRole': roleCode, 'username': email.trim().toLowerCase()},
        },
      ),
    );
  }

  Future<void> _ensureDefaultDepartments(String schoolId) async {
    await _hr.listDepartments(schoolId);
  }

  Department? _departmentForRole(List<Department> depts, String roleCode) {
    if (roleCode == ErpRole.accountsStaff.name ||
        roleCode == ErpRole.cashier.name ||
        roleCode == ErpRole.procurementAccountant.name ||
        roleCode == ErpRole.chiefAccountant.name) {
      return depts.where((d) {
        final code = d.code.toUpperCase();
        final name = d.name.toLowerCase();
        return code == 'FIN' ||
            _financeDepartmentCodes.contains(code) ||
            name.contains('finance') ||
            name.contains('account');
      }).firstOrNull;
    }
    if (roleCode == ErpRole.hrStaff.name) {
      return depts.where((d) {
        final code = d.code.toUpperCase();
        final name = d.name.toLowerCase();
        return code == 'HR' || name.contains('human resource') || name == 'hr';
      }).firstOrNull;
    }
    return depts.where((d) => d.code == 'ADMIN').firstOrNull;
  }

  static const _financeDepartmentCodes = {'FIN', 'FINANCE', 'ACC', 'ACCOUNTS'};

  Future<String> _nextEmployeeNumber(String schoolId) async {
    final year = DateTime.now().year;
    final employees = await _hr.listEmployees(schoolId);
    var maxSeq = 0;
    final prefix = 'EMP-$year-';
    for (final e in employees) {
      final no = e.employeeNumber;
      if (!no.startsWith(prefix)) continue;
      final seq = int.tryParse(no.substring(prefix.length)) ?? 0;
      if (seq > maxSeq) maxSeq = seq;
    }
    return '$prefix${(maxSeq + 1).toString().padLeft(4, '0')}';
  }

  String _generateTemporaryPassword() {
    const upper = 'ABCDEFGHJKLMNPQRSTUVWXYZ';
    const lower = 'abcdefghjkmnpqrstuvwxyz';
    const digits = '23456789';
    final random = Random.secure();
    final chars = <String>[
      upper[random.nextInt(upper.length)],
      lower[random.nextInt(lower.length)],
      digits[random.nextInt(digits.length)],
    ];
    const all = upper + lower + digits;
    for (var i = 0; i < 9; i++) {
      chars.add(all[random.nextInt(all.length)]);
    }
    chars.shuffle(random);
    return chars.join();
  }
}
