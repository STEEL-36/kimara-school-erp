import 'package:school_erp_server/src/models/student_leave_enums.dart';
import 'package:school_erp_server/src/repositories/student_leave_repository.dart';
import 'package:school_erp_server/src/services/student_leave_service.dart';
import 'package:school_erp_server/src/services/student_service.dart';
import 'package:school_erp_server/src/services/workflow_action_service.dart';
import 'package:school_erp_server/src/repositories/student_repository.dart';
import 'package:school_erp_server/src/repositories/workflow_action_repository.dart';
import 'package:school_erp_server/src/repositories/workflow_state_repository.dart';
import 'package:school_erp_server/src/services/rbac_service.dart';
import 'package:school_erp_server/src/services/workflow_transition_service.dart';
import 'package:test/test.dart';

void main() {
  group('StudentLeaveService', () {
    late InMemoryStudentLeaveRepository leaveRepo;
    late StudentLeaveService service;

    setUp(() {
      leaveRepo = InMemoryStudentLeaveRepository.test();
      final studentRepo = InMemoryStudentRepository();
      final students = StudentService(studentRepo);
      final wf = WorkflowActionService(
        RbacService(),
        WorkflowTransitionService(InMemoryWorkflowStateRepository()),
        InMemoryWorkflowActionRepository(),
      );
      service = StudentLeaveService(leaveRepo, students, wf);
    });

    test('reports filters medical leaves', () async {
      final report = await service.reports(reportType: 'medical');
      expect(report['reportType'], 'medical');
      expect(report['items'], isA<List>());
    });

    test('LeaveReason detects medical', () {
      expect(LeaveReason.isMedical('MEDICAL_APPOINTMENT'), isTrue);
      expect(LeaveReason.isMedical('FUNERAL'), isFalse);
    });
  });
}
