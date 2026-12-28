import 'package:school_erp_server/src/models/automation_models.dart';

/// Evaluates rule conditions and produces action execution plans.
class AutomationEngine {
  bool evaluateConditions(List<RuleCondition> conditions, Map<String, dynamic> context) {
    if (conditions.isEmpty) return true;
    for (final c in conditions) {
      if (!_evaluateOne(c, context)) return false;
    }
    return true;
  }

  bool _evaluateOne(RuleCondition condition, Map<String, dynamic> context) {
    final left = _resolveField(condition.field, context);
    final right = condition.valueType == 'fieldRef'
        ? _resolveField('${condition.value}', context)
        : condition.value;

    switch (condition.operator) {
      case ConditionOperator.gt:
        return _asNum(left) > _asNum(right);
      case ConditionOperator.gte:
        return _asNum(left) >= _asNum(right);
      case ConditionOperator.lt:
        return _asNum(left) < _asNum(right);
      case ConditionOperator.lte:
        return _asNum(left) <= _asNum(right);
      case ConditionOperator.eq:
        return '$left' == '$right';
      case ConditionOperator.neq:
        return '$left' != '$right';
      case ConditionOperator.contains:
        return '$left'.toLowerCase().contains('$right'.toLowerCase());
      case ConditionOperator.inList:
        if (right is List) return right.map((e) => '$e').contains('$left');
        return '$right'.split(',').map((e) => e.trim()).contains('$left');
    }
  }

  dynamic _resolveField(String field, Map<String, dynamic> context) {
    if (context.containsKey(field)) return context[field];
    final parts = field.split('.');
    dynamic current = context;
    for (final p in parts) {
      if (current is Map && current.containsKey(p)) {
        current = current[p];
      } else {
        return null;
      }
    }
    return current;
  }

  double _asNum(dynamic v) {
    if (v is num) return v.toDouble();
    return double.tryParse('$v') ?? 0;
  }
}
