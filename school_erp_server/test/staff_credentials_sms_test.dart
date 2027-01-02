import 'dart:convert';

import 'package:dotenv/dotenv.dart';
import 'package:school_erp_server/src/repositories/hr_repository.dart';
import 'package:school_erp_server/src/repositories/user_repository.dart';
import 'package:school_erp_server/src/repositories/user_school_membership_repository.dart';
import 'package:school_erp_server/src/repositories/workflow_action_repository.dart';
import 'package:school_erp_server/src/repositories/workflow_state_repository.dart';
import 'package:school_erp_server/src/services/hr_service.dart';
import 'package:school_erp_server/src/services/message_delivery_service.dart';
import 'package:school_erp_server/src/services/rbac_service.dart';
import 'package:school_erp_server/src/services/rodsms_client.dart';
import 'package:school_erp_server/src/services/school_admin_provisioning_service.dart';
import 'package:school_erp_server/src/services/school_user_management_service.dart';
import 'package:school_erp_server/src/services/school_user_provisioning_service.dart';
import 'package:school_erp_server/src/services/workflow_action_service.dart';
import 'package:school_erp_server/src/services/workflow_transition_service.dart';
import 'package:test/test.dart';

void main() {
  group('Staff Account Provisioning Credentials SMS (Mocked RodSMS)', () {
    late List<RodSmsHttpRequest> smsRequests;
    late DotEnv env;
    late RodSmsClient rodSms;
    late MessageDeliveryService delivery;
    late InMemoryUserRepository users;
    late InMemoryUserSchoolMembershipRepository memberships;
    late InMemoryHrRepository hr;
    late HrService hrService;
    late SchoolUserProvisioningService provisioning;
    late SchoolUserManagementService userMgmt;
    late SchoolAdminProvisioningService adminProv;

    setUp(() async {
      smsRequests = <RodSmsHttpRequest>[];
      env = DotEnv(includePlatformEnvironment: false)
        ..addAll({
          'RODSMS_API_KEY': 'rodsms_live_test_staff_sms',
          'RODSMS_SENDER_ID': 'KIMARA',
        });
      rodSms = RodSmsClient.fromEnv(
        env,
        httpHandler: (req) async {
          smsRequests.add(req);
          return RodSmsHttpResponse(
            statusCode: 202,
            body: jsonEncode({
              'success': true,
              'data': {
                'id': 'msg_staff_${smsRequests.length}',
                'submission_status': 'queued',
                'delivery_status': 'not_available',
                'estimated_segments': 1,
                'reserved_credits': 1,
                'excluded_recipients': [],
              },
              'request_id': 'req_staff_${smsRequests.length}',
            }),
          );
        },
      );
      delivery = MessageDeliveryService(env, rodSmsClient: rodSms);
      users = InMemoryUserRepository();
      memberships = InMemoryUserSchoolMembershipRepository();
      hr = InMemoryHrRepository.test();
      final rbac = RbacService();
      hrService = HrService(
        hr,
        WorkflowActionService(
          rbac,
          WorkflowTransitionService(InMemoryWorkflowStateRepository()),
          InMemoryWorkflowActionRepository(),
        ),
        rbac,
      );
      await hrService.listDepartments('sch-1');
      provisioning = SchoolUserProvisioningService(
        users: users,
        memberships: memberships,
      )..bindMessageDelivery(delivery);
      userMgmt = SchoolUserManagementService(
        provisioning: provisioning,
        users: users,
        memberships: memberships,
        hr: hr,
      );
      adminProv = SchoolAdminProvisioningService(
        users: users,
        memberships: memberships,
      )..bindMessageDelivery(delivery);
    });

    test('createStaffUser (hrStaff) dispatches RodSMS with email, temporary password, and role', () async {
      final created = await userMgmt.createStaffUser('sch-1', {
        'fullName': 'Amina Hassan',
        'email': 'amina.hr@kimara.tz',
        'phone': '0712345678',
        'role': 'hrStaff',
      });

      expect(created['role'], 'hrStaff');
      expect(smsRequests.length, 1);
      final req = smsRequests.single;
      expect(req.uri.path, '/api/v1/messages');
      expect(req.body!['recipient'], '255712345678');
      expect(req.body!['sms_type'], 'transactional');
      final text = req.body!['message'] as String;
      expect(text, contains('amina.hr@kimara.tz'));
      expect(text, contains(created['temporaryPassword'] as String));
      expect(text, contains('hrStaff'));
      expect(created['smsDelivery']['status'], 'QUEUED');

      final emp = await hr.getEmployeeByUserId(created['userId'] as String);
      expect(emp?.phone, '0712345678');
    });

    test('assignEmployeeProfile sends RodSMS to HR employee phone with email, temp password, and roles', () async {
      final depts = await hrService.listDepartments('sch-1');
      final deptId = depts.first['id'] as String;
      final savedEmp = await hrService.createEmployee('sch-1', {
        'firstName': 'Juma',
        'lastName': 'Mushi',
        'gender': 'MALE',
        'email': 'juma.cashier@kimara.tz',
        'phone': '+255713999888',
        'departmentId': deptId,
        'roleId': 'cashier',
        'employmentType': 'PERMANENT',
        'hireDate': '2027-01-02',
      });

      final result = await userMgmt.assignEmployeeProfile('sch-1', savedEmp['id'] as String, {
        'role': 'cashier',
        'additionalRoles': ['schoolSecretary'],
      });

      final account = result['userAccount'] as Map<String, dynamic>;
      expect(smsRequests.length, 1);
      final req = smsRequests.single;
      expect(req.body!['recipient'], '255713999888');
      final text = req.body!['message'] as String;
      expect(text, contains('juma.cashier@kimara.tz'));
      expect(text, contains(account['temporaryPassword'] as String));
      expect(text, contains('cashier'));
      expect(text, contains('schoolSecretary'));
    });

    test('updateSchoolStaffAccount temporary password reset dispatches updated credentials SMS', () async {
      final created = await userMgmt.createStaffUser('sch-1', {
        'fullName': 'Neema John',
        'email': 'neema@kimara.tz',
        'phone': '0755111222',
        'role': 'hrStaff',
      });
      smsRequests.clear();

      final reset = await userMgmt.updateSchoolStaffAccount(
        'sch-1',
        created['userId'] as String,
        {'temporaryPassword': ''},
      );

      expect(smsRequests.length, 1);
      final text = smsRequests.single.body!['message'] as String;
      expect(smsRequests.single.body!['recipient'], '255755111222');
      expect(text, contains('neema@kimara.tz'));
      expect(text, contains(reset['temporaryPassword'] as String));
      expect(text, contains('hrStaff'));
    });

    test('SchoolAdminProvisioningService sends RodSMS when phone is provided', () async {
      final admin = await adminProv.provision(
        schoolId: 'sch-1',
        email: 'admin@kimara.tz',
        fullName: 'Head Admin',
        phone: '0714000999',
      );

      expect(smsRequests.length, 1);
      final text = smsRequests.single.body!['message'] as String;
      expect(smsRequests.single.body!['recipient'], '255714000999');
      expect(text, contains('admin@kimara.tz'));
      expect(text, contains(admin['temporaryPassword'] as String));
      expect(text, contains('administration'));
    });
  });
}
