import 'dart:io';

import 'package:school_erp_server/src/models/communication_item.dart';
import 'package:school_erp_server/src/models/erp_role.dart';
import 'package:school_erp_server/src/testing/test_fixtures.dart';

import 'helpers/api_test_harness.dart';
import 'package:school_erp_server/src/repositories/communication_center_repository.dart';
import 'package:school_erp_server/src/repositories/hr_repository.dart';
import 'package:school_erp_server/src/repositories/user_repository.dart';
import 'package:school_erp_server/src/repositories/user_school_membership_repository.dart';
import 'package:school_erp_server/src/repositories/workflow_action_repository.dart';
import 'package:school_erp_server/src/repositories/workflow_state_repository.dart';
import 'package:school_erp_server/src/services/hr_service.dart';
import 'package:school_erp_server/src/services/rbac_service.dart';
import 'package:school_erp_server/src/services/school_user_management_service.dart';
import 'package:school_erp_server/src/services/school_user_provisioning_service.dart';
import 'package:school_erp_server/src/services/workflow_action_service.dart';
import 'package:school_erp_server/src/services/workflow_transition_service.dart';
import 'package:test/test.dart';

void main() {
  group('HR-First Staff Account Provisioning Workflow', () {
    test('Administrator creates HR first; HR adds employee -> pending request -> Admin creates account from HR details', () async {
      final rbac = RbacService();
      expect(rbac.canManageSchoolStaffAccounts(ErpRole.administration), isTrue);
      expect(rbac.canManageSchoolStaffAccounts(ErpRole.superAdmin), isTrue);
      expect(rbac.canManageSchoolStaffAccounts(ErpRole.hrStaff), isFalse);
      expect(rbac.canManageSchoolStaffAccounts(ErpRole.headmaster), isFalse);
      expect(rbac.canManageSchoolStaffAccounts(ErpRole.schoolDirector), isFalse);

      final users = InMemoryUserRepository();
      final memberships = InMemoryUserSchoolMembershipRepository();
      final hrRepo = InMemoryHrRepository.test();
      final commRepo = InMemoryCommunicationCenterRepository.test();
      final provisioning = SchoolUserProvisioningService(users: users, memberships: memberships);
      final userMgmt = SchoolUserManagementService(
        provisioning: provisioning,
        users: users,
        memberships: memberships,
        hr: hrRepo,
        communications: commRepo,
      );
      final workflow = WorkflowActionService(
        rbac,
        WorkflowTransitionService(InMemoryWorkflowStateRepository()),
        InMemoryWorkflowActionRepository(),
      );
      final hrService = HrService(
        hrRepo,
        workflow,
        rbac,
        onEmployeeSaved: (emp) async {
          if (emp.userId == null || emp.userId!.isEmpty) {
            await commRepo.save(
              CommunicationItem(
                id: 'hr-pending-emp-${emp.id}',
                schoolId: emp.schoolId,
                category: 'approval',
                sourceModule: 'HR',
                title: 'Pending Account Request: ${emp.fullName}',
                body: 'HR added ${emp.fullName} (${emp.roleId}).',
                priority: 'HIGH',
                actionRoute: '/school-admin/staff-accounts/assign-profiles',
                resourceId: emp.id,
                resourceType: 'hr_employee',
                targetRoles: const ['administration'],
              ),
            );
          }
        },
      );

      // 1. Only HR account can be created directly by School Administrator
      final hrCreated = await userMgmt.createStaffUser('sch-test', {
        'fullName': 'Asha Mwalimu',
        'email': 'hr@test.school.tz',
        'role': 'hrStaff',
      });
      expect(hrCreated['role'], 'hrStaff');
      expect(hrCreated['temporaryPassword'], isNotEmpty);

      // Direct creation of non-HR staff roles must fail
      await expectLater(
        () => userMgmt.createStaffUser('sch-test', {
          'fullName': 'Direct Teacher',
          'email': 'teacher@test.school.tz',
          'role': 'classTeacher',
        }),
        throwsA(isA<ArgumentError>()),
      );

      // 2. HR adds an employee -> stays unlinked (PENDING) & triggers Admin request
      final depts = await hrService.listDepartments('sch-test');
      final emp = await hrService.createEmployee('sch-test', {
        'firstName': 'Juma',
        'lastName': 'Bakari',
        'gender': 'MALE',
        'email': 'juma.bakari@test.school.tz',
        'departmentId': depts.first['id'],
        'roleId': 'classTeacher',
        'userId': 'forged-user-id', // must be ignored/cleared
      });
      expect(emp['userId'], isNull);

      final pending = await userMgmt.listEmployeesPendingProfile('sch-test');
      expect(pending.length, 1);
      expect(pending.first['email'], 'juma.bakari@test.school.tz');
      expect(pending.first['roleId'], 'classTeacher');

      final alerts = await commRepo.listStored(schoolId: 'sch-test');
      expect(alerts.any((a) => a.id == 'hr-pending-emp-${emp['id']}' && a.status == 'UNREAD'), isTrue);

      // 3. School Administrator creates login using HR details
      final assigned = await userMgmt.assignEmployeeProfile('sch-test', emp['id'] as String, const {});
      final account = assigned['userAccount'] as Map<String, dynamic>;
      expect(account['email'], 'juma.bakari@test.school.tz');
      expect(account['fullName'], 'Juma Bakari');
      expect(account['role'], 'classTeacher');
      expect(account['temporaryPassword'], isNotEmpty);

      expect(await userMgmt.listEmployeesPendingProfile('sch-test'), isEmpty);
      final resolvedAlert = await commRepo.getById('hr-pending-emp-${emp['id']}');
      expect(resolvedAlert?.status, 'APPROVED');
    });

    test('Headmaster can manually create HR employee via POST /api/v1/hr/employees and bad input returns 400', () async {
      final api = await ApiTestHarness.start();
      final hmToken = await api.login(TestFixtures.headmasterAEmail);

      final missingName = await api.post(
        '/api/v1/hr/employees',
        token: hmToken,
        body: {'email': 'no.name@kimara.tz', 'roleId': 'subjectTeacher'},
      );
      expect(missingName.status, HttpStatus.badRequest);
      expect(missingName.json?['error'], contains('firstName'));

      final created = await api.post(
        '/api/v1/hr/employees',
        token: hmToken,
        body: {
          'firstName': 'Asha',
          'lastName': 'Mwalimu',
          'email': 'asha.teacher@kimara.tz',
          'phone': '0712888999',
          'roleId': 'subjectTeacher',
        },
      );
      expect(created.status, HttpStatus.created);
      expect(created.json?['fullName'], 'Asha Mwalimu');
      expect(created.json?['hireDate'], isNotEmpty);
    });
  });
}
