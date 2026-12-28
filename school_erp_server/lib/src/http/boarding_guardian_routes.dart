import 'dart:convert';
import 'dart:io';

import 'package:school_erp_server/src/tenant/resolve_tenant.dart';
import 'package:school_erp_server/src/services/boarding_guardian_service.dart';
import 'package:school_erp_server/src/services/rbac_service.dart';


class BoardingGuardianRoutes {
  BoardingGuardianRoutes({
    required this.service,
    required this.rbac,
    required this.resolveTenant,
    required this.writeJson,
  });

  final BoardingGuardianService service;
  final RbacService rbac;
  final ResolveTenant resolveTenant;
  final WriteJson writeJson;

  Future<bool> handle(HttpRequest request) async {
    final path = request.uri.path;
    if (!path.startsWith('/api/v1/boarding-guardian')) return false;

    final method = request.method.toUpperCase();
    final tenant = await resolveTenant(request);
    if (tenant == null) {
      writeJson(request.response, HttpStatus.unauthorized, {'error': 'Unauthorized'});
      return true;
    }
    if (!rbac.canAccessBoardingGuardian(tenant.activeRole)) {
      writeJson(request.response, HttpStatus.forbidden, {'error': 'Matron/patron role required'});
      return true;
    }

    final userId = tenant.userId;

    if (path == '/api/v1/boarding-guardian/dashboard' && method == 'GET') {
      writeJson(request.response, HttpStatus.ok, await service.dashboardOverview(userId));
      return true;
    }
    if (path == '/api/v1/boarding-guardian/students' && method == 'GET') {
      await _run(request, HttpStatus.ok, () async {
        final items = await service.assignedStudents(userId);
        return {'items': items};
      });
      return true;
    }
    if (path == '/api/v1/boarding-guardian/attendance' && method == 'GET') {
      await _run(request, HttpStatus.ok, () async {
        final date = request.uri.queryParameters['date'];
        final session = request.uri.queryParameters['session'];
        final items = await service.listAttendance(userId, date: date, session: session);
        return {'items': items.map((e) => e.toJson()).toList()};
      });
      return true;
    }
    if (path == '/api/v1/boarding-guardian/attendance/batch' && method == 'POST') {
      await _run(request, HttpStatus.created, () async {
        final data = await _readBody(request);
        return service.recordAttendanceBatch(userId, data);
      });
      return true;
    }
    if (path == '/api/v1/boarding-guardian/attendance' && method == 'POST') {
      await _run(request, HttpStatus.created, () async {
        final data = await _readBody(request);
        final saved = await service.recordAttendance(userId, data);
        return saved.toJson();
      });
      return true;
    }
    if (path == '/api/v1/boarding-guardian/welfare' && method == 'GET') {
      final items = await service.listWelfareNotes(userId);
      writeJson(request.response, HttpStatus.ok, {'items': items.map((e) => e.toJson()).toList()});
      return true;
    }
    if (path == '/api/v1/boarding-guardian/welfare' && method == 'POST') {
      await _run(request, HttpStatus.created, () async {
        final data = await _readBody(request);
        final saved = await service.saveWelfareNote(userId, data);
        return saved.toJson();
      });
      return true;
    }
    if (path == '/api/v1/boarding-guardian/health' && method == 'GET') {
      final items = await service.listHealthReports(userId);
      writeJson(request.response, HttpStatus.ok, {'items': items.map((e) => e.toJson()).toList()});
      return true;
    }
    if (path == '/api/v1/boarding-guardian/health' && method == 'POST') {
      await _run(request, HttpStatus.created, () async {
        final data = await _readBody(request);
        final saved = await service.saveHealthReport(userId, data);
        return saved.toJson();
      });
      return true;
    }
    if (path == '/api/v1/boarding-guardian/discipline' && method == 'GET') {
      await _run(request, HttpStatus.ok, () async {
        final items = await service.listDiscipline(userId);
        return {'items': items.map((e) => e.toJson()).toList()};
      });
      return true;
    }
    if (path == '/api/v1/boarding-guardian/discipline' && method == 'POST') {
      await _run(request, HttpStatus.created, () async {
        final data = await _readBody(request);
        final saved = await service.saveDiscipline(userId, data);
        return saved.toJson();
      });
      return true;
    }
    if (path == '/api/v1/boarding-guardian/inspections' && method == 'GET') {
      final items = await service.listInspections(userId);
      writeJson(request.response, HttpStatus.ok, {'items': items.map((e) => e.toJson()).toList()});
      return true;
    }
    if (path == '/api/v1/boarding-guardian/inspections' && method == 'POST') {
      await _run(request, HttpStatus.created, () async {
        final data = await _readBody(request);
        final saved = await service.saveInspection(userId, data);
        return saved.toJson();
      });
      return true;
    }
    if (path == '/api/v1/boarding-guardian/leave' && method == 'GET') {
      await _run(request, HttpStatus.ok, () async {
        final items = await service.listLeave(userId);
        return {'items': items.map((e) => e.toJson()).toList()};
      });
      return true;
    }
    if (path == '/api/v1/boarding-guardian/leave/verify' && method == 'POST') {
      await _run(request, HttpStatus.created, () async {
        final data = await _readBody(request);
        final saved = await service.verifyLeave(userId, data);
        return saved.toJson();
      });
      return true;
    }
    if (path == '/api/v1/boarding-guardian/visitors' && method == 'GET') {
      await _run(request, HttpStatus.ok, () async {
        final items = await service.listVisitors(userId);
        return {'items': items.map((e) => e.toJson()).toList()};
      });
      return true;
    }
    if (path == '/api/v1/boarding-guardian/visitors' && method == 'POST') {
      await _run(request, HttpStatus.created, () async {
        final data = await _readBody(request);
        final saved = await service.saveVisitor(userId, data);
        return saved.toJson();
      });
      return true;
    }
    if (path == '/api/v1/boarding-guardian/maintenance' && method == 'GET') {
      await _run(request, HttpStatus.ok, () async {
        final items = await service.listMaintenance(userId);
        return {'items': items.map((e) => e.toJson()).toList()};
      });
      return true;
    }
    if (path == '/api/v1/boarding-guardian/maintenance' && method == 'POST') {
      await _run(request, HttpStatus.created, () async {
        final data = await _readBody(request);
        final saved = await service.saveMaintenance(userId, data);
        return saved.toJson();
      });
      return true;
    }
    if (path == '/api/v1/boarding-guardian/reports' && method == 'GET') {
      await _run(request, HttpStatus.ok, () async => service.personalReports(userId));
      return true;
    }

    writeJson(request.response, HttpStatus.notFound, {'error': 'Not found'});
    return true;
  }

  Future<void> _run(
    HttpRequest request,
    int successStatus,
    Future<Map<String, dynamic>> Function() action,
  ) async {
    try {
      writeJson(request.response, successStatus, await action());
    } on StateError catch (e) {
      writeJson(request.response, HttpStatus.badRequest, {'error': e.message});
    }
  }

  Future<Map<String, dynamic>> _readBody(HttpRequest request) async {
    final body = await utf8.decoder.bind(request).join();
    if (body.isEmpty) return <String, dynamic>{};
    return Map<String, dynamic>.from(jsonDecode(body) as Map);
  }
}
