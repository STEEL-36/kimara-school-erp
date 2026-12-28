import 'dart:convert';
import 'dart:io';

import 'package:school_erp_server/src/tenant/resolve_tenant.dart';
import 'package:school_erp_server/src/services/printing_officer_service.dart';
import 'package:school_erp_server/src/services/rbac_service.dart';


class PrintingOfficerRoutes {
  PrintingOfficerRoutes({required this.service, required this.rbac, required this.resolveTenant, required this.writeJson});
  final PrintingOfficerService service;
  final RbacService rbac;
  final ResolveTenant resolveTenant;
  final WriteJson writeJson;

  Future<bool> handle(HttpRequest request) async {
    final path = request.uri.path;
    if (!path.startsWith('/api/v1/printing-officer')) return false;
    final method = request.method.toUpperCase();
    final tenant = await resolveTenant(request);
    if (tenant == null) { writeJson(request.response, HttpStatus.unauthorized, {'error': 'Unauthorized'}); return true; }
    if (!rbac.canAccessPrintingOfficer(tenant.activeRole)) { writeJson(request.response, HttpStatus.forbidden, {'error': 'Printing officer role required'}); return true; }

    if (path == '/api/v1/printing-officer/dashboard' && method == 'GET') { writeJson(request.response, HttpStatus.ok, await service.dashboardOverview()); return true; }
    if (path == '/api/v1/printing-officer/jobs' && method == 'GET') {
      final status = request.uri.queryParameters['status'];
      final items = await service.listJobs(status: status);
      writeJson(request.response, HttpStatus.ok, {'items': items.map((e) => e.toJson()).toList()});
      return true;
    }
    if (path == '/api/v1/printing-officer/jobs/complete' && method == 'POST') { writeJson(request.response, HttpStatus.ok, (await service.completeJob(await _body(request))).toJson()); return true; }
    if (path == '/api/v1/printing-officer/jobs/fail' && method == 'POST') { writeJson(request.response, HttpStatus.ok, (await service.markJobFailed(await _body(request))).toJson()); return true; }
    if (path == '/api/v1/printing-officer/printers' && method == 'GET') {
      final items = await service.listPrinters();
      writeJson(request.response, HttpStatus.ok, {'items': items.map((e) => e.toJson()).toList()});
      return true;
    }
    if (path == '/api/v1/printing-officer/inventory' && method == 'GET') {
      final items = await service.listInventory();
      writeJson(request.response, HttpStatus.ok, {'items': items.map((e) => e.toJson()).toList()});
      return true;
    }
    if (path == '/api/v1/printing-officer/scans' && method == 'GET') {
      final items = await service.listScans();
      writeJson(request.response, HttpStatus.ok, {'items': items.map((e) => e.toJson()).toList()});
      return true;
    }
    if (path == '/api/v1/printing-officer/scans' && method == 'POST') { writeJson(request.response, HttpStatus.created, (await service.archiveScan(await _body(request))).toJson()); return true; }
    if (path == '/api/v1/printing-officer/logs' && method == 'GET') {
      final items = await service.listLogs();
      writeJson(request.response, HttpStatus.ok, {'items': items.map((e) => e.toJson()).toList()});
      return true;
    }
    if (path == '/api/v1/printing-officer/reports' && method == 'GET') { writeJson(request.response, HttpStatus.ok, await service.reports()); return true; }

    writeJson(request.response, HttpStatus.notFound, {'error': 'Not found'});
    return true;
  }

  Future<Map<String, dynamic>> _body(HttpRequest request) async {
    final body = await request.toList();
    if (body.isEmpty) return {};
    return jsonDecode(utf8.decode(body.expand((e) => e).toList())) as Map<String, dynamic>;
  }
}
