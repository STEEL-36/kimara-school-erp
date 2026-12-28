import 'package:school_erp_server/src/models/erp_role.dart';
import 'package:school_erp_server/src/repositories/communication_center_repository.dart';
import 'package:school_erp_server/src/repositories/headmaster_repository.dart';
import 'package:school_erp_server/src/repositories/student_leave_repository.dart';
import 'package:school_erp_server/src/repositories/student_repository.dart';
import 'package:school_erp_server/src/repositories/workflow_action_repository.dart';
import 'package:school_erp_server/src/repositories/workflow_state_repository.dart';
import 'package:school_erp_server/src/services/academic_structure_service.dart';
import 'package:school_erp_server/src/services/communication_center_permissions.dart';
import 'package:school_erp_server/src/services/communication_center_service.dart';
import 'package:school_erp_server/src/services/erp_modules_service.dart';
import 'package:school_erp_server/src/services/parent_service.dart';
import 'package:school_erp_server/src/services/rbac_service.dart';
import 'package:school_erp_server/src/services/student_leave_service.dart';
import 'package:school_erp_server/src/services/student_service.dart';
import 'package:school_erp_server/src/services/workflow_action_service.dart';
import 'package:school_erp_server/src/services/workflow_transition_service.dart';
import 'package:school_erp_server/src/repositories/academic_structure_repository.dart';
import 'package:school_erp_server/src/repositories/finance_repository.dart';
import 'package:school_erp_server/src/repositories/in_memory_catalog_repository.dart';
import 'package:school_erp_server/src/services/finance_service.dart';
import 'package:school_erp_server/src/repositories/hr_repository.dart';
import 'package:school_erp_server/src/repositories/user_repository.dart';
import 'package:school_erp_server/src/repositories/user_school_membership_repository.dart';
import 'package:school_erp_server/src/services/message_audience_resolver.dart';
import 'package:school_erp_server/src/services/school_user_management_service.dart';
import 'package:school_erp_server/src/services/school_user_provisioning_service.dart';
import 'package:test/test.dart';

void main() {
  group('CommunicationCenterService', () {
    late CommunicationCenterService service;
    final rbac = RbacService();

    setUp(() {
      final repo = InMemoryCommunicationCenterRepository.test();
      final students = StudentService(InMemoryStudentRepository());
      final wf = WorkflowActionService(
        rbac,
        WorkflowTransitionService(InMemoryWorkflowStateRepository()),
        InMemoryWorkflowActionRepository(),
      );
      final leave = StudentLeaveService(InMemoryStudentLeaveRepository.test(), students, wf);
      final modules = ErpModulesService(InMemoryCatalogRepository());
      final finance = FinanceService(InMemoryFinanceRepository());
      final schoolUsers = SchoolUserManagementService(
        provisioning: SchoolUserProvisioningService(
          users: InMemoryUserRepository(),
          memberships: InMemoryUserSchoolMembershipRepository(),
        ),
        users: InMemoryUserRepository(),
        memberships: InMemoryUserSchoolMembershipRepository(),
        hr: InMemoryHrRepository.test(),
      );
      service = CommunicationCenterService(
        repository: repo,
        rbac: rbac,
        workflowActions: wf,
        studentLeave: leave,
        modules: modules,
        parentService: ParentService(students, finance),
        academicStructure: AcademicStructureService(InMemoryAcademicStructureRepository()),
        headmasterRepo: InMemoryHeadmasterRepository(),
        audienceResolver: MessageAudienceResolver(
          schoolUsers: schoolUsers,
          students: InMemoryStudentRepository(),
          users: InMemoryUserRepository(),
          hr: InMemoryHrRepository.test(),
        ),
      );
    });

    test('permissions expose categories per role', () {
      final parentPerms = CommunicationCenterPermissions(rbac).forRole(ErpRole.parent);
      expect(parentPerms['visibleCategories'], contains('message'));
      expect(parentPerms['canViewApprovals'], isFalse);

      final hmPerms = CommunicationCenterPermissions(rbac).forRole(ErpRole.headmaster);
      expect(hmPerms['canViewApprovals'], isTrue);
      expect(hmPerms['canBroadcastEmergency'], isTrue);
    });

    test('summary returns stats for headmaster', () async {
      final summary = await service.summary(
        role: ErpRole.headmaster,
        userId: 'user-1',
        schoolId: 'sch-1',
      );
      expect(summary['stats'], isA<Map>());
      expect(summary['permissions'], isA<Map>());
    });
  });
}
