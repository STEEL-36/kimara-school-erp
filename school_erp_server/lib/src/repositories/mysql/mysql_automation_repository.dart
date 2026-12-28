import 'dart:convert';

import 'package:school_erp_server/src/database/mysql_database.dart';
import 'package:school_erp_server/src/models/automation_models.dart';
import 'package:school_erp_server/src/repositories/automation_repository.dart';

class MysqlAutomationRepository implements AutomationRepository {
  MysqlAutomationRepository(this._db);
  final MysqlDatabase _db;

  @override
  Future<List<AutomationRule>> listRules(String schoolId, {bool? enabled, AutomationTrigger? trigger}) async {
    final conn = await _db.connection();
    final result = await conn.execute(
      '''
      SELECT id, school_id, name, description, trigger_type, schedule_type,
             conditions_json, actions_json, enabled, priority, module_scope,
             created_by_user_id, created_by_role, created_at, updated_at,
             updated_by_user_id, updated_by_role, last_executed_at, execution_count, failure_count
      FROM automation_rules
      WHERE school_id = :schoolId
      ''',
      {'schoolId': schoolId},
    );
    return result.rows.map((row) => _ruleFromRow(row.assoc())).where((r) {
      if (enabled != null && r.enabled != enabled) return false;
      if (trigger != null && r.trigger != trigger) return false;
      return true;
    }).toList()
      ..sort((a, b) => a.priority.compareTo(b.priority));
  }

  @override
  Future<AutomationRule?> getRule(String id) async {
    final conn = await _db.connection();
    final result = await conn.execute('SELECT * FROM automation_rules WHERE id = :id', {'id': id});
    if (result.rows.isEmpty) return null;
    return _ruleFromRow(result.rows.first.assoc());
  }

  @override
  Future<AutomationRule> saveRule(AutomationRule rule) async {
    final conn = await _db.connection();
    await conn.execute(
      '''
      INSERT INTO automation_rules (
        id, school_id, name, description, trigger_type, schedule_type,
        conditions_json, actions_json, enabled, priority, module_scope,
        created_by_user_id, created_by_role, created_at, updated_at,
        updated_by_user_id, updated_by_role, last_executed_at, execution_count, failure_count
      ) VALUES (
        :id, :schoolId, :name, :description, :trigger, :schedule,
        :conditions, :actions, :enabled, :priority, :moduleScope,
        :createdBy, :createdRole, :createdAt, :updatedAt,
        :updatedBy, :updatedRole, :lastExec, :execCount, :failCount
      )
      ON DUPLICATE KEY UPDATE
        name = VALUES(name), description = VALUES(description),
        trigger_type = VALUES(trigger_type), schedule_type = VALUES(schedule_type),
        conditions_json = VALUES(conditions_json), actions_json = VALUES(actions_json),
        enabled = VALUES(enabled), priority = VALUES(priority), module_scope = VALUES(module_scope),
        updated_at = VALUES(updated_at), updated_by_user_id = VALUES(updated_by_user_id),
        updated_by_role = VALUES(updated_by_role), last_executed_at = VALUES(last_executed_at),
        execution_count = VALUES(execution_count), failure_count = VALUES(failure_count)
      ''',
      {
        'id': rule.id,
        'schoolId': rule.schoolId,
        'name': rule.name,
        'description': rule.description,
        'trigger': rule.trigger.wire,
        'schedule': rule.scheduleType.wire,
        'conditions': jsonEncode(rule.conditions.map((c) => c.toJson()).toList()),
        'actions': jsonEncode(rule.actions.map((a) => a.toJson()).toList()),
        'enabled': rule.enabled ? 1 : 0,
        'priority': rule.priority,
        'moduleScope': rule.moduleScope,
        'createdBy': rule.createdByUserId,
        'createdRole': rule.createdByRole,
        'createdAt': rule.createdAt,
        'updatedAt': rule.updatedAt,
        'updatedBy': rule.updatedByUserId,
        'updatedRole': rule.updatedByRole,
        'lastExec': rule.lastExecutedAt,
        'execCount': rule.executionCount,
        'failCount': rule.failureCount,
      },
    );
    return rule;
  }

  @override
  Future<void> deleteRule(String id) async {
    final conn = await _db.connection();
    await conn.execute('DELETE FROM automation_rules WHERE id = :id', {'id': id});
  }

  @override
  Future<List<RuleExecutionLog>> listExecutionLogs(String schoolId, {int limit = 100, String? ruleId, String? status}) async {
    final conn = await _db.connection();
    var sql = '''
      SELECT * FROM automation_execution_logs
      WHERE school_id = :schoolId
    ''';
    final params = <String, dynamic>{'schoolId': schoolId, 'limit': limit};
    if (ruleId != null) {
      sql += ' AND rule_id = :ruleId';
      params['ruleId'] = ruleId;
    }
    if (status != null) {
      sql += ' AND status = :status';
      params['status'] = status;
    }
    sql += ' ORDER BY executed_at DESC LIMIT :limit';
    final result = await conn.execute(sql, params);
    return result.rows.map((row) {
      final d = row.assoc();
      return RuleExecutionLog(
        id: d['id'] ?? '',
        schoolId: d['school_id'] ?? '',
        ruleId: d['rule_id'] ?? '',
        ruleName: d['rule_name'] ?? '',
        trigger: d['trigger_type'] ?? '',
        scheduleType: d['schedule_type'] ?? '',
        status: d['status'] ?? '',
        executedAt: d['executed_at']?.toString() ?? '',
        durationMs: int.tryParse('${d['duration_ms']}') ?? 0,
      );
    }).toList();
  }

  @override
  Future<RuleExecutionLog> saveExecutionLog(RuleExecutionLog log) async {
    final conn = await _db.connection();
    await conn.execute(
      '''
      INSERT INTO automation_execution_logs (
        id, school_id, rule_id, rule_name, trigger_type, schedule_type, status,
        executed_at, execution_result_json, failure_reason, context_json, action_results_json, duration_ms
      ) VALUES (
        :id, :schoolId, :ruleId, :ruleName, :trigger, :schedule, :status,
        :executedAt, :result, :failure, :context, :actions, :duration
      )
      ON DUPLICATE KEY UPDATE status = VALUES(status), execution_result_json = VALUES(execution_result_json)
      ''',
      {
        'id': log.id,
        'schoolId': log.schoolId,
        'ruleId': log.ruleId,
        'ruleName': log.ruleName,
        'trigger': log.trigger,
        'schedule': log.scheduleType,
        'status': log.status,
        'executedAt': log.executedAt,
        'result': log.executionResult == null ? null : jsonEncode(log.executionResult),
        'failure': log.failureReason,
        'context': jsonEncode(log.context),
        'actions': jsonEncode(log.actionResults),
        'duration': log.durationMs,
      },
    );
    return log;
  }

  @override
  Future<List<Map<String, dynamic>>> listTasks(String schoolId, {int limit = 50}) async => [];

  @override
  Future<Map<String, dynamic>> saveTask(Map<String, dynamic> task) async => task;

  @override
  Future<List<Map<String, dynamic>>> listReminders(String schoolId, {int limit = 50}) async => [];

  @override
  Future<Map<String, dynamic>> saveReminder(Map<String, dynamic> reminder) async => reminder;

  @override
  Future<void> recordAudit({
    required String schoolId,
    required String actorUserId,
    required String actorRole,
    required String action,
    required String detail,
    Map<String, dynamic>? metadata,
  }) async {
    final conn = await _db.connection();
    await conn.execute(
      '''
      INSERT INTO automation_audit (school_id, actor_user_id, actor_role, action, detail, metadata_json)
      VALUES (:schoolId, :userId, :role, :action, :detail, :meta)
      ''',
      {
        'schoolId': schoolId,
        'userId': actorUserId,
        'role': actorRole,
        'action': action,
        'detail': detail,
        'meta': metadata == null ? null : jsonEncode(metadata),
      },
    );
  }

  @override
  Future<List<Map<String, dynamic>>> listAudit(String schoolId, {int limit = 100}) async {
    final conn = await _db.connection();
    final result = await conn.execute(
      '''
      SELECT actor_user_id, actor_role, action, detail, metadata_json, created_at
      FROM automation_audit WHERE school_id = :schoolId
      ORDER BY created_at DESC LIMIT :limit
      ''',
      {'schoolId': schoolId, 'limit': limit},
    );
    return result.rows.map((row) {
      final d = row.assoc();
      return {
        'actorUserId': d['actor_user_id'],
        'actorRole': d['actor_role'],
        'action': d['action'],
        'detail': d['detail'],
        'createdAt': d['created_at']?.toString(),
      };
    }).toList();
  }

  AutomationRule _ruleFromRow(Map<String, dynamic> d) {
    final conditions = jsonDecode(d['conditions_json'] ?? '[]') as List;
    final actions = jsonDecode(d['actions_json'] ?? '[]') as List;
    return AutomationRule(
      id: d['id'] ?? '',
      schoolId: d['school_id'] ?? '',
      name: d['name'] ?? '',
      description: d['description'] ?? '',
      trigger: AutomationTrigger.fromRaw(d['trigger_type'] as String?),
      scheduleType: RuleScheduleType.fromRaw(d['schedule_type'] as String?),
      conditions: conditions.map((e) => RuleCondition.fromJson((e as Map).cast<String, dynamic>())).toList(),
      actions: actions.map((e) => RuleAction.fromJson((e as Map).cast<String, dynamic>())).toList(),
      enabled: (d['enabled'] ?? 1).toString() != '0',
      priority: int.tryParse('${d['priority']}') ?? 100,
      moduleScope: d['module_scope'] ?? 'all',
      createdByUserId: d['created_by_user_id'] ?? '',
      createdByRole: d['created_by_role'] ?? '',
      createdAt: d['created_at']?.toString() ?? '',
      updatedAt: d['updated_at']?.toString(),
      updatedByUserId: d['updated_by_user_id']?.toString(),
      updatedByRole: d['updated_by_role']?.toString(),
      lastExecutedAt: d['last_executed_at']?.toString(),
      executionCount: int.tryParse('${d['execution_count']}') ?? 0,
      failureCount: int.tryParse('${d['failure_count']}') ?? 0,
    );
  }
}
