import 'dart:convert';
import 'dart:io';

import 'package:school_erp_server/src/tenant/resolve_tenant.dart';
import 'package:school_erp_server/src/models/single_school_mode.dart';
import 'package:school_erp_server/src/services/school_director_service.dart';
import 'package:school_erp_server/src/services/rbac_service.dart';


class SchoolDirectorRoutes {
  SchoolDirectorRoutes({required this.service, required this.rbac, required this.resolveTenant, required this.writeJson});
  final SchoolDirectorService service;
  final RbacService rbac;
  final ResolveTenant resolveTenant;
  final WriteJson writeJson;

  
  Future<bool> handle(HttpRequest request) async {
    final path = request.uri.path;
    if (!path.startsWith('/api/v1/school-director')) return false;
    final method = request.method.toUpperCase();
    final tenant = await resolveTenant(request);
    if (tenant == null) { writeJson(request.response, HttpStatus.unauthorized, {'error': 'Unauthorized'}); return true; }
    if (!rbac.canAccessSchoolDirector(tenant.activeRole)) { writeJson(request.response, HttpStatus.forbidden, {'error': 'School director role required'}); return true; }

    final schoolId = tenant.activeSchoolId;

    if (path == '/api/v1/school-director/schools' && method == 'GET') {
      if (SingleSchoolMode.enabled) {
        writeJson(request.response, HttpStatus.ok, {'items': [SingleSchoolMode.institutionJson()]});
        return true;
      }
      final schools = await service.listSchools();
      writeJson(request.response, HttpStatus.ok, {'items': schools.map((e) => e.toJson()).toList()});
      return true;
    }
    if (path == '/api/v1/school-director/dashboard' && method == 'GET') {
      writeJson(request.response, HttpStatus.ok, await service.dashboardOverview(schoolId: schoolId));
      return true;
    }
    if (path == '/api/v1/school-director/analytics' && method == 'GET') {
      writeJson(request.response, HttpStatus.ok, await service.analytics(schoolId: schoolId));
      return true;
    }
    if (path == '/api/v1/school-director/departments' && method == 'GET') {
      writeJson(request.response, HttpStatus.ok, await service.departmentMonitoring(schoolId: schoolId));
      return true;
    }
    if (path == '/api/v1/school-director/approvals' && method == 'GET') {
      final items = await service.listApprovals(schoolId: schoolId);
      writeJson(request.response, HttpStatus.ok, {'items': items.map((e) => e.toJson()).toList()});
      return true;
    }
    if (path == '/api/v1/school-director/approvals/decide' && method == 'POST') {
      writeJson(request.response, HttpStatus.ok, (await service.decideApproval(await _body(request))).toJson());
      return true;
    }
    if (path == '/api/v1/school-director/strategic-goals' && method == 'GET') {
      final items = await service.listGoals(schoolId: schoolId);
      writeJson(request.response, HttpStatus.ok, {'items': items.map((e) => e.toJson()).toList()});
      return true;
    }
    if (path == '/api/v1/school-director/strategic-goals' && method == 'POST') {
      writeJson(request.response, HttpStatus.created, (await service.createGoal(await _body(request))).toJson());
      return true;
    }
    if (path == '/api/v1/school-director/risks' && method == 'GET') {
      final items = await service.listRisks(schoolId: schoolId);
      writeJson(request.response, HttpStatus.ok, {'items': items.map((e) => e.toJson()).toList()});
      return true;
    }
    if (path == '/api/v1/school-director/compliance' && method == 'GET') {
      final items = await service.listCompliance(schoolId: schoolId);
      writeJson(request.response, HttpStatus.ok, {'items': items.map((e) => e.toJson()).toList()});
      return true;
    }
    if (path == '/api/v1/school-director/admissions' && method == 'GET') {
      writeJson(request.response, HttpStatus.ok, await service.admissionsOversight(schoolId: schoolId));
      return true;
    }
    if (path == '/api/v1/school-director/audit-logs' && method == 'GET') {
      final items = await service.listAuditLogs(schoolId: schoolId);
      writeJson(request.response, HttpStatus.ok, {'items': items.map((e) => e.toJson()).toList()});
      return true;
    }
    if (path == '/api/v1/school-director/communications' && method == 'POST') {
      writeJson(request.response, HttpStatus.created, await service.sendCommunication(await _body(request)));
      return true;
    }
    if (path == '/api/v1/school-director/reports' && method == 'GET') {
      writeJson(request.response, HttpStatus.ok, await service.reports(schoolId: schoolId));
      return true;
    }
    if (path == '/api/v1/school-director/reports/export' && method == 'GET') {
      final reportType = request.uri.queryParameters['type'] ?? 'executive';
      final format = request.uri.queryParameters['format'] ?? 'pdf';
      writeJson(
        request.response,
        HttpStatus.ok,
        await service.exportReport(reportType: reportType, format: format, schoolId: schoolId),
      );
      return true;
    }

    writeJson(request.response, HttpStatus.notFound, {'error': 'Not found'});
    return true;
  }

  Future<Map<String, dynamic>> _body(HttpRequest request) async {
    final body = await request.toList();
    if (body.isEmpty) return {};
    return jsonDecode(utf8.decode(body.expand((e) => e).toList())) as Map<String, dynamic>;
  }
}
