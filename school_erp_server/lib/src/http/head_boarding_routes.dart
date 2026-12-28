import 'dart:convert';
import 'dart:io';

import 'package:school_erp_server/src/tenant/resolve_tenant.dart';
import 'package:school_erp_server/src/services/head_boarding_service.dart';
import 'package:school_erp_server/src/services/rbac_service.dart';


class HeadBoardingRoutes {
  HeadBoardingRoutes({
    required this.service,
    required this.rbac,
    required this.resolveTenant,
    required this.writeJson,
  });

  final HeadBoardingService service;
  final RbacService rbac;
  final ResolveTenant resolveTenant;
  final WriteJson writeJson;

  Future<bool> handle(HttpRequest request) async {
    final path = request.uri.path;
    if (!path.startsWith('/api/v1/head-boarding')) return false;

    final method = request.method.toUpperCase();
    final tenant = await resolveTenant(request);
    if (tenant == null) {
      writeJson(request.response, HttpStatus.unauthorized, {'error': 'Unauthorized'});
      return true;
    }
    if (!rbac.canAccessHeadBoarding(tenant.activeRole)) {
      writeJson(request.response, HttpStatus.forbidden, {'error': 'Head boarding role required'});
      return true;
    }

    if (path == '/api/v1/head-boarding/dashboard' && method == 'GET') {
      writeJson(request.response, HttpStatus.ok, await service.dashboardOverview());
      return true;
    }
    if (path == '/api/v1/head-boarding/hostels' && method == 'GET') {
      final items = await service.listHostels();
      writeJson(request.response, HttpStatus.ok, {'items': items.map((e) => e.toJson()).toList()});
      return true;
    }
    if (path == '/api/v1/head-boarding/rooms' && method == 'GET') {
      final hostelId = request.uri.queryParameters['hostelId'];
      final items = await service.listRooms(hostelId: hostelId);
      writeJson(request.response, HttpStatus.ok, {'items': items.map((e) => e.toJson()).toList()});
      return true;
    }
    if (path == '/api/v1/head-boarding/allocations' && method == 'GET') {
      final items = await service.listAllocations();
      writeJson(request.response, HttpStatus.ok, {'items': items.map((e) => e.toJson()).toList()});
      return true;
    }
    if (path == '/api/v1/head-boarding/allocations' && method == 'POST') {
      final data = await _readBody(request);
      final created = await service.assignBed(data);
      writeJson(request.response, HttpStatus.created, created.toJson());
      return true;
    }
    if (path == '/api/v1/head-boarding/transfers' && method == 'GET') {
      final items = await service.listTransfers();
      writeJson(request.response, HttpStatus.ok, {'items': items.map((e) => e.toJson()).toList()});
      return true;
    }
    if (path == '/api/v1/head-boarding/transfers' && method == 'POST') {
      final data = await _readBody(request);
      final created = await service.transferRoom(data);
      writeJson(request.response, HttpStatus.created, created.toJson());
      return true;
    }
    if (path == '/api/v1/head-boarding/students' && method == 'GET') {
      final items = await service.listStudents();
      writeJson(request.response, HttpStatus.ok, {'items': items.map((e) => e.toJson()).toList()});
      return true;
    }
    if (path == '/api/v1/head-boarding/check-in-out' && method == 'GET') {
      final items = await service.listCheckInOut();
      writeJson(request.response, HttpStatus.ok, {'items': items.map((e) => e.toJson()).toList()});
      return true;
    }
    if (path == '/api/v1/head-boarding/check-in-out' && method == 'POST') {
      final data = await _readBody(request);
      final saved = await service.saveCheckInOut(data);
      writeJson(request.response, HttpStatus.created, saved.toJson());
      return true;
    }
    if (path == '/api/v1/head-boarding/attendance' && method == 'GET') {
      final date = request.uri.queryParameters['date'];
      final session = request.uri.queryParameters['session'];
      final items = await service.listAttendance(date: date, session: session);
      writeJson(request.response, HttpStatus.ok, {'items': items.map((e) => e.toJson()).toList()});
      return true;
    }
    if (path == '/api/v1/head-boarding/attendance/batch' && method == 'POST') {
      final data = await _readBody(request);
      final result = await service.recordAttendanceBatch(data);
      writeJson(request.response, HttpStatus.created, result);
      return true;
    }
    if (path == '/api/v1/head-boarding/attendance' && method == 'POST') {
      final data = await _readBody(request);
      final saved = await service.recordAttendance(data);
      writeJson(request.response, HttpStatus.created, saved.toJson());
      return true;
    }
    if (path == '/api/v1/head-boarding/leave' && method == 'GET') {
      final items = await service.listLeaveRequests();
      writeJson(request.response, HttpStatus.ok, {'items': items.map((e) => e.toJson()).toList()});
      return true;
    }
    if (path == '/api/v1/head-boarding/leave/review' && method == 'POST') {
      final data = await _readBody(request);
      try {
        final updated = await service.reviewLeave(data);
        writeJson(request.response, HttpStatus.ok, updated.toJson());
      } on StateError catch (e) {
        writeJson(request.response, HttpStatus.badRequest, {'error': e.message});
      }
      return true;
    }
    if (path == '/api/v1/head-boarding/welfare' && method == 'GET') {
      final items = await service.listWelfareRecords();
      writeJson(request.response, HttpStatus.ok, {'items': items.map((e) => e.toJson()).toList()});
      return true;
    }
    if (path == '/api/v1/head-boarding/welfare' && method == 'POST') {
      final data = await _readBody(request);
      final saved = await service.saveWelfareRecord(data);
      writeJson(request.response, HttpStatus.created, saved.toJson());
      return true;
    }
    if (path == '/api/v1/head-boarding/support-cases' && method == 'GET') {
      final items = await service.listSupportCases();
      writeJson(request.response, HttpStatus.ok, {'items': items.map((e) => e.toJson()).toList()});
      return true;
    }
    if (path == '/api/v1/head-boarding/support-cases' && method == 'POST') {
      final data = await _readBody(request);
      final saved = await service.saveSupportCase(data);
      writeJson(request.response, HttpStatus.created, saved.toJson());
      return true;
    }
    if (path == '/api/v1/head-boarding/sick-bay' && method == 'GET') {
      final items = await service.listSickBay();
      writeJson(request.response, HttpStatus.ok, {'items': items.map((e) => e.toJson()).toList()});
      return true;
    }
    if (path == '/api/v1/head-boarding/sick-bay' && method == 'POST') {
      final data = await _readBody(request);
      final saved = await service.saveSickBay(data);
      writeJson(request.response, HttpStatus.created, saved.toJson());
      return true;
    }
    if (path == '/api/v1/head-boarding/discipline' && method == 'GET') {
      final items = await service.listDiscipline();
      writeJson(request.response, HttpStatus.ok, {'items': items.map((e) => e.toJson()).toList()});
      return true;
    }
    if (path == '/api/v1/head-boarding/discipline' && method == 'POST') {
      final data = await _readBody(request);
      final saved = await service.saveDiscipline(data);
      writeJson(request.response, HttpStatus.created, saved.toJson());
      return true;
    }
    if (path == '/api/v1/head-boarding/visitors' && method == 'GET') {
      final items = await service.listVisitors();
      writeJson(request.response, HttpStatus.ok, {'items': items.map((e) => e.toJson()).toList()});
      return true;
    }
    if (path == '/api/v1/head-boarding/visitors' && method == 'POST') {
      final data = await _readBody(request);
      final saved = await service.saveVisitor(data);
      writeJson(request.response, HttpStatus.created, saved.toJson());
      return true;
    }
    if (path == '/api/v1/head-boarding/visitors/approve' && method == 'POST') {
      final data = await _readBody(request);
      try {
        final updated = await service.approveVisitor(data);
        writeJson(request.response, HttpStatus.ok, updated.toJson());
      } on StateError catch (e) {
        writeJson(request.response, HttpStatus.badRequest, {'error': e.message});
      }
      return true;
    }
    if (path == '/api/v1/head-boarding/maintenance' && method == 'GET') {
      final items = await service.listMaintenance();
      writeJson(request.response, HttpStatus.ok, {'items': items.map((e) => e.toJson()).toList()});
      return true;
    }
    if (path == '/api/v1/head-boarding/maintenance' && method == 'POST') {
      final data = await _readBody(request);
      final saved = await service.saveMaintenance(data);
      writeJson(request.response, HttpStatus.created, saved.toJson());
      return true;
    }
    if (path == '/api/v1/head-boarding/lost-found' && method == 'GET') {
      final items = await service.listLostFound();
      writeJson(request.response, HttpStatus.ok, {'items': items.map((e) => e.toJson()).toList()});
      return true;
    }
    if (path == '/api/v1/head-boarding/lost-found' && method == 'POST') {
      final data = await _readBody(request);
      final saved = await service.saveLostFound(data);
      writeJson(request.response, HttpStatus.created, saved.toJson());
      return true;
    }
    if (path == '/api/v1/head-boarding/reports' && method == 'GET') {
      writeJson(request.response, HttpStatus.ok, await service.reports());
      return true;
    }
    if (path == '/api/v1/head-boarding/notices' && method == 'GET') {
      final items = await service.listNotices();
      writeJson(request.response, HttpStatus.ok, {'items': items.map((e) => e.toJson()).toList()});
      return true;
    }
    if (path == '/api/v1/head-boarding/notices' && method == 'POST') {
      final data = await _readBody(request);
      final sent = await service.sendNotice(data);
      writeJson(request.response, HttpStatus.created, sent.toJson());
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
