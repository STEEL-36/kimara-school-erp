import 'dart:convert';
import 'dart:io';

import 'package:school_erp_server/src/tenant/resolve_tenant.dart';
import 'package:school_erp_server/src/models/automation_models.dart';
import 'package:school_erp_server/src/services/automation_permissions.dart';
import 'package:school_erp_server/src/services/automation_service.dart';
import 'package:school_erp_server/src/services/rbac_service.dart';


class AutomationRoutes {
  AutomationRoutes({
    required this.service,
    required this.rbac,
    required this.resolveTenant,
    required this.writeJson,
  });

  final AutomationService service;
  final RbacService rbac;
  final ResolveTenant resolveTenant;
  final WriteJson writeJson;

  late final AutomationPermissions _perms = AutomationPermissions(rbac);

  

  Future<bool> handle(HttpRequest request) async {
    final path = request.uri.path;
    if (!path.startsWith('/api/v1/automation')) return false;

    final method = request.method.toUpperCase();
    final tenant = await resolveTenant(request);
    if (tenant == null) {
      writeJson(request.response, HttpStatus.unauthorized, {'error': 'Unauthorized'});
      return true;
    }

    if (!_perms.canAccess(tenant.activeRole)) {
      writeJson(request.response, HttpStatus.forbidden, {'error': 'Insufficient role'});
      return true;
    }

    final schoolId = tenant.activeSchoolId;

    if (path == '/api/v1/automation/permissions' && method == 'GET') {
      writeJson(request.response, HttpStatus.ok, service.permissionsFor(tenant.activeRole));
      return true;
    }

    if (path == '/api/v1/automation/dashboard' && method == 'GET') {
      writeJson(request.response, HttpStatus.ok, await service.dashboard(schoolId));
      return true;
    }

    if (path == '/api/v1/automation/catalog' && method == 'GET') {
      writeJson(request.response, HttpStatus.ok, await service.catalog());
      return true;
    }

    if (path == '/api/v1/automation/rules' && method == 'GET') {
      final enabled = request.uri.queryParameters['enabled'];
      writeJson(
        request.response,
        HttpStatus.ok,
        {
          'items': await service.listRules(
            schoolId,
            enabled: enabled == null ? null : enabled == 'true',
          ),
        },
      );
      return true;
    }

    if (path == '/api/v1/automation/rules' && method == 'POST') {
      if (!_perms.canManageRules(tenant.activeRole)) {
        writeJson(request.response, HttpStatus.forbidden, {'error': 'Insufficient role'});
        return true;
      }
      writeJson(
        request.response,
        HttpStatus.created,
        await service.createRule(
          schoolId: schoolId,
          body: await _readBody(request),
          actorUserId: tenant.userId,
          actorRole: tenant.activeRole.name,
        ),
      );
      return true;
    }

    if (path == '/api/v1/automation/executions' && method == 'GET') {
      writeJson(
        request.response,
        HttpStatus.ok,
        {
          'items': await service.executionLogs(
            schoolId,
            limit: int.tryParse(request.uri.queryParameters['limit'] ?? '100') ?? 100,
            status: request.uri.queryParameters['status'],
          ),
        },
      );
      return true;
    }

    if (path == '/api/v1/automation/audit' && method == 'GET') {
      writeJson(request.response, HttpStatus.ok, {'items': await service.auditLog(schoolId)});
      return true;
    }

    if (path == '/api/v1/automation/scheduler/run' && method == 'POST') {
      if (!_perms.canManageRules(tenant.activeRole)) {
        writeJson(request.response, HttpStatus.forbidden, {'error': 'Insufficient role'});
        return true;
      }
      final body = await _readBody(request);
      final schedule = RuleScheduleType.fromRaw(body['scheduleType'] as String? ?? 'DAILY');
      final context = (body['context'] as Map?)?.cast<String, dynamic>() ?? {};
      writeJson(
        request.response,
        HttpStatus.ok,
        {'items': await service.runScheduledJobs(schoolId: schoolId, scheduleType: schedule, context: context)},
      );
      return true;
    }

    if (path == '/api/v1/automation/events/emit' && method == 'POST') {
      if (!_perms.canExecuteManually(tenant.activeRole)) {
        writeJson(request.response, HttpStatus.forbidden, {'error': 'Insufficient role'});
        return true;
      }
      final body = await _readBody(request);
      writeJson(
        request.response,
        HttpStatus.ok,
        {
          'items': await service.processEvent(
            schoolId: schoolId,
            trigger: AutomationTrigger.fromRaw(body['trigger'] as String?),
            context: (body['context'] as Map?)?.cast<String, dynamic>() ?? {},
          ),
        },
      );
      return true;
    }

    final ruleMatch = RegExp(r'^/api/v1/automation/rules/([^/]+)(/.*)?$').firstMatch(path);
    if (ruleMatch != null) {
      final id = ruleMatch.group(1)!;
      final sub = ruleMatch.group(2) ?? '';

      if (sub.isEmpty && method == 'GET') {
        writeJson(request.response, HttpStatus.ok, await service.getRule(id));
        return true;
      }

      if (sub.isEmpty && method == 'PATCH') {
        if (!_perms.canManageRules(tenant.activeRole)) {
          writeJson(request.response, HttpStatus.forbidden, {'error': 'Insufficient role'});
          return true;
        }
        writeJson(
          request.response,
          HttpStatus.ok,
          await service.updateRule(
            id: id,
            body: await _readBody(request),
            actorUserId: tenant.userId,
            actorRole: tenant.activeRole.name,
            schoolId: schoolId,
          ),
        );
        return true;
      }

      if (sub.isEmpty && method == 'DELETE') {
        if (!_perms.canManageRules(tenant.activeRole)) {
          writeJson(request.response, HttpStatus.forbidden, {'error': 'Insufficient role'});
          return true;
        }
        await service.deleteRule(id, actorUserId: tenant.userId, actorRole: tenant.activeRole.name, schoolId: schoolId);
        writeJson(request.response, HttpStatus.ok, {'deleted': true, 'id': id});
        return true;
      }

      if (sub == '/execute' && method == 'POST') {
        if (!_perms.canExecuteManually(tenant.activeRole)) {
          writeJson(request.response, HttpStatus.forbidden, {'error': 'Insufficient role'});
          return true;
        }
        final body = await _readBody(request);
        writeJson(
          request.response,
          HttpStatus.ok,
          await service.executeRuleManually(
            ruleId: id,
            schoolId: schoolId,
            context: (body['context'] as Map?)?.cast<String, dynamic>() ?? {},
            actorUserId: tenant.userId,
            actorRole: tenant.activeRole.name,
          ),
        );
        return true;
      }
    }

    writeJson(request.response, HttpStatus.notFound, {'error': 'Not found'});
    return true;
  }

  Future<Map<String, dynamic>> _readBody(HttpRequest request) async {
    final bytes = await request.toList();
    if (bytes.isEmpty) return {};
    return jsonDecode(utf8.decode(bytes.expand((e) => e).toList())) as Map<String, dynamic>;
  }
}
