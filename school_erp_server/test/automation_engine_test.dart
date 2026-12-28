import 'package:school_erp_server/src/automation/automation_engine.dart';
import 'package:school_erp_server/src/models/automation_models.dart';
import 'package:test/test.dart';

void main() {
  group('AutomationEngine', () {
    final engine = AutomationEngine();

    test('matches fee balance greater than threshold', () {
      final ok = engine.evaluateConditions(
        [const RuleCondition(field: 'feeBalance', operator: ConditionOperator.gt, value: 500000)],
        {'feeBalance': 600000},
      );
      expect(ok, isTrue);
    });

    test('rejects low attendance', () {
      final ok = engine.evaluateConditions(
        [const RuleCondition(field: 'attendancePercent', operator: ConditionOperator.lt, value: 70)],
        {'attendancePercent': 85},
      );
      expect(ok, isFalse);
    });

    test('compares inventory to reorder level field ref', () {
      final ok = engine.evaluateConditions(
        [
          const RuleCondition(
            field: 'inventoryQuantity',
            operator: ConditionOperator.lt,
            value: 'reorderLevel',
            valueType: 'fieldRef',
          ),
        ],
        {'inventoryQuantity': 5, 'reorderLevel': 10},
      );
      expect(ok, isTrue);
    });
  });
}
