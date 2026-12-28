import 'dart:convert';
import 'dart:io';

import 'package:school_erp_server/src/tenant/resolve_tenant.dart';
import 'package:school_erp_server/src/services/discipline_officer_service.dart';
import 'package:school_erp_server/src/services/rbac_service.dart';


class DisciplineOfficerRoutes {
  DisciplineOfficerRoutes({
    required this.service,
    required this.rbac,
    required this.resolveTenant,
    required this.writeJson,
  });

  final DisciplineOfficerService service;
  final RbacService rbac;
  final ResolveTenant resolveTenant;
  final WriteJson writeJson;

  Future<bool> handle(HttpRequest request) async {
    final path = request.uri.path;
    if (!path.startsWith('/api/v1/discipline-officer')) return false;

    final method = request.method.toUpperCase();
    final tenant = await resolveTenant(request);
    if (tenant == null) {
      writeJson(request.response, HttpStatus.unauthorized, {'error': 'Unauthorized'});
      return true;
    }
    if (!rbac.canAccessDisciplineOfficer(tenant.activeRole)) {
      writeJson(request.response, HttpStatus.forbidden, {'error': 'Discipline officer role required'});
      return true;
    }

    if (path == '/api/v1/discipline-officer/dashboard' && method == 'GET') {
      writeJson(request.response, HttpStatus.ok, await service.dashboardOverview());
      return true;
    }
    if (path == '/api/v1/discipline-officer/cases' && method == 'GET') {
      final items = await service.listCases();
      writeJson(request.response, HttpStatus.ok, {'items': items.map((e) => e.toJson()).toList()});
      return true;
    }
    if (path == '/api/v1/discipline-officer/cases' && method == 'POST') {
      final data = await _readBody(request);
      final created = await service.createCase(data);
      writeJson(request.response, HttpStatus.created, created.toJson());
      return true;
    }
    if (path == '/api/v1/discipline-officer/cases/status' && method == 'POST') {
      final data = await _readBody(request);
      try {
        final updated = await service.updateCaseStatus(data);
        writeJson(request.response, HttpStatus.ok, updated.toJson());
      } on StateError catch (e) {
        writeJson(request.response, HttpStatus.badRequest, {'error': e.message});
      }
      return true;
    }
    if (path == '/api/v1/discipline-officer/cases/investigation' && method == 'POST') {
      final data = await _readBody(request);
      try {
        final updated = await service.addInvestigationNote(data);
        writeJson(request.response, HttpStatus.ok, updated.toJson());
      } on StateError catch (e) {
        writeJson(request.response, HttpStatus.badRequest, {'error': e.message});
      }
      return true;
    }
    final studentMatch = RegExp(r'^/api/v1/discipline-officer/students/([^/]+)/behavior$').firstMatch(path);
    if (studentMatch != null && method == 'GET') {
      writeJson(request.response, HttpStatus.ok, await service.studentBehaviorRecord(studentMatch.group(1)!));
      return true;
    }
    if (path == '/api/v1/discipline-officer/warnings' && method == 'GET') {
      final items = await service.listWarnings();
      writeJson(request.response, HttpStatus.ok, {'items': items.map((e) => e.toJson()).toList()});
      return true;
    }
    if (path == '/api/v1/discipline-officer/warnings' && method == 'POST') {
      final data = await _readBody(request);
      final created = await service.issueWarning(data);
      writeJson(request.response, HttpStatus.created, created.toJson());
      return true;
    }
    if (path == '/api/v1/discipline-officer/suspensions' && method == 'GET') {
      final items = await service.listSuspensions();
      writeJson(request.response, HttpStatus.ok, {'items': items.map((e) => e.toJson()).toList()});
      return true;
    }
    if (path == '/api/v1/discipline-officer/suspensions' && method == 'POST') {
      final data = await _readBody(request);
      final created = await service.createSuspension(data);
      writeJson(request.response, HttpStatus.created, created.toJson());
      return true;
    }
    if (path == '/api/v1/discipline-officer/expulsions' && method == 'GET') {
      final items = await service.listExpulsions();
      writeJson(request.response, HttpStatus.ok, {'items': items.map((e) => e.toJson()).toList()});
      return true;
    }
    if (path == '/api/v1/discipline-officer/expulsions' && method == 'POST') {
      final data = await _readBody(request);
      final created = await service.recommendExpulsion(data);
      writeJson(request.response, HttpStatus.created, created.toJson());
      return true;
    }
    if (path == '/api/v1/discipline-officer/referrals' && method == 'GET') {
      final items = await service.listReferrals();
      writeJson(request.response, HttpStatus.ok, {'items': items.map((e) => e.toJson()).toList()});
      return true;
    }
    if (path == '/api/v1/discipline-officer/referrals' && method == 'POST') {
      final data = await _readBody(request);
      final created = await service.createReferral(data);
      writeJson(request.response, HttpStatus.created, created.toJson());
      return true;
    }
    if (path == '/api/v1/discipline-officer/communications' && method == 'GET') {
      final items = await service.listCommunications();
      writeJson(request.response, HttpStatus.ok, {'items': items.map((e) => e.toJson()).toList()});
      return true;
    }
    if (path == '/api/v1/discipline-officer/communications' && method == 'POST') {
      final data = await _readBody(request);
      final sent = await service.sendCommunication(data);
      writeJson(request.response, HttpStatus.created, sent.toJson());
      return true;
    }
    if (path == '/api/v1/discipline-officer/positive-conduct' && method == 'GET') {
      final items = await service.listPositiveConduct();
      writeJson(request.response, HttpStatus.ok, {'items': items.map((e) => e.toJson()).toList()});
      return true;
    }
    if (path == '/api/v1/discipline-officer/positive-conduct' && method == 'POST') {
      final data = await _readBody(request);
      final created = await service.recordPositiveConduct(data);
      writeJson(request.response, HttpStatus.created, created.toJson());
      return true;
    }
    if (path == '/api/v1/discipline-officer/rules' && method == 'GET') {
      final items = await service.listRules();
      writeJson(request.response, HttpStatus.ok, {'items': items.map((e) => e.toJson()).toList()});
      return true;
    }
    if (path == '/api/v1/discipline-officer/reports' && method == 'GET') {
      writeJson(request.response, HttpStatus.ok, await service.reports());
      return true;
    }

    return false;
  }

  Future<Map<String, dynamic>> _readBody(HttpRequest request) async {
    final body = await utf8.decoder.bind(request).join();
    if (body.isEmpty) return <String, dynamic>{};
    return Map<String, dynamic>.from(jsonDecode(body) as Map);
  }
}
