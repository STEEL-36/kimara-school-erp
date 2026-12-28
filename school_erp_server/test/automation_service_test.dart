import 'package:school_erp_server/src/models/automation_models.dart';
import 'package:school_erp_server/src/repositories/automation_repository.dart';
import 'package:school_erp_server/src/repositories/communication_center_repository.dart';
import 'package:school_erp_server/src/repositories/workflow_action_repository.dart';
import 'package:school_erp_server/src/repositories/workflow_state_repository.dart';
import 'package:school_erp_server/src/services/automation_service.dart';
import 'package:school_erp_server/src/services/rbac_service.dart';
import 'package:school_erp_server/src/services/workflow_action_service.dart';
import 'package:school_erp_server/src/services/workflow_transition_service.dart';
import 'package:test/test.dart';

void main() {
  group('AutomationService', () {
    late AutomationService service;

    setUp(() {
      final repo = InMemoryAutomationRepository.test();
      InMemoryAutomationRepository.seedDemo(repo);
      service = AutomationService(
        repo,
        InMemoryCommunicationCenterRepository.test(),
        WorkflowActionService(
          RbacService(),
          WorkflowTransitionService(InMemoryWorkflowStateRepository()),
          InMemoryWorkflowActionRepository(),
        ),
        RbacService(),
      );
    });

    test('dashboard returns active rules', () async {
      final dash = await service.dashboard('sch-1');
      expect(dash['activeRules'], greaterThan(0));
      expect(dash['executionStatistics'], isA<Map>());
    });

    test('processEvent fires high fee balance rule', () async {
      final results = await service.processEvent(
        schoolId: 'sch-1',
        trigger: AutomationTrigger.feeBalanceChanged,
        context: {'feeBalance': 750000},
      );
      expect(results, isNotEmpty);
      expect(results.first['status'], 'SUCCESS');
    });

    test('scheduled contract expiry rule runs on daily schedule', () async {
      final results = await service.runScheduledJobs(
        schoolId: 'sch-1',
        scheduleType: RuleScheduleType.daily,
        context: {'contractDaysUntilExpiry': 20},
      );
      expect(results.any((r) => r['ruleId'] == 'rule-contract-expiry'), isTrue);
    });
  });
}
