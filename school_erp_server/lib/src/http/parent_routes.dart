import 'dart:convert';
import 'dart:io';

import 'package:school_erp_server/src/tenant/resolve_tenant.dart';
import 'package:school_erp_server/src/tenant/tenant_context.dart';
import 'package:school_erp_server/src/services/parent_service.dart';
import 'package:school_erp_server/src/services/rbac_service.dart';


class ParentRoutes {
  ParentRoutes({
    required this.service,
    required this.rbac,
    required this.resolveTenant,
    required this.writeJson,
  });

  final ParentService service;
  final RbacService rbac;
  final ResolveTenant resolveTenant;
  final WriteJson writeJson;

  Future<bool> handle(HttpRequest request) async {
    final path = request.uri.path;
    if (!path.startsWith('/api/v1/parent/') && path != '/api/v1/dashboard/parent') return false;

    final method = request.method.toUpperCase();
    final tenant = await resolveTenant(request);
    if (tenant == null) {
      writeJson(request.response, HttpStatus.unauthorized, {'error': 'Unauthorized'});
      return true;
    }
    if (!rbac.canAccessParent(tenant.activeRole)) {
      writeJson(request.response, HttpStatus.forbidden, {'error': 'Parent role required'});
      return true;
    }

    final userId = tenant.userId;
    final schoolId = tenant.activeSchoolId;

    if (path == '/api/v1/dashboard/parent' && method == 'GET') {
      writeJson(request.response, HttpStatus.ok, await service.legacyOverview(userId, schoolId: schoolId));
      return true;
    }

    if (path == '/api/v1/parent/dashboard' && method == 'GET') {
      final studentId = request.uri.queryParameters['studentId'];
      writeJson(
        request.response,
        HttpStatus.ok,
        await service.dashboardOverview(userId, studentId: studentId, schoolId: schoolId),
      );
      return true;
    }

    if (path == '/api/v1/parent/children' && method == 'GET') {
      writeJson(request.response, HttpStatus.ok, {'items': await service.listChildren(userId, schoolId: schoolId)});
      return true;
    }

    if (path == '/api/v1/parent/announcements' && method == 'GET') {
      writeJson(request.response, HttpStatus.ok, {'items': await service.announcements(userId, schoolId: schoolId)});
      return true;
    }

    if (path == '/api/v1/parent/messages' && method == 'GET') {
      writeJson(request.response, HttpStatus.ok, {'items': await service.messages(userId, schoolId: schoolId)});
      return true;
    }

    if (path == '/api/v1/parent/messages' && method == 'POST') {
      final data = await _readBody(request);
      try {
        final saved = await service.sendMessage(userId, data, schoolId: schoolId);
        writeJson(request.response, HttpStatus.created, saved);
      } on StateError catch (e) {
        writeJson(request.response, HttpStatus.badRequest, {'error': e.message});
      }
      return true;
    }

    if (path == '/api/v1/parent/events' && method == 'GET') {
      writeJson(request.response, HttpStatus.ok, {'items': await service.events(userId, schoolId: schoolId)});
      return true;
    }

    if (path == '/api/v1/parent/contact-update' && method == 'POST') {
      final data = await _readBody(request);
      writeJson(request.response, HttpStatus.created, await service.requestContactUpdate(userId, data, schoolId: schoolId));
      return true;
    }

    if (path == '/api/v1/parent/meeting-requests' && method == 'GET') {
      writeJson(
        request.response,
        HttpStatus.ok,
        {'items': await service.listMeetingRequests(userId, schoolId: schoolId)},
      );
      return true;
    }

    if (path == '/api/v1/parent/meeting-requests' && method == 'POST') {
      final data = await _readBody(request);
      writeJson(request.response, HttpStatus.created, await service.requestMeeting(userId, data, schoolId: schoolId));
      return true;
    }

    final childMatch = RegExp(r'^/api/v1/parent/children/([^/]+)(/.*)?$').firstMatch(path);
    if (childMatch != null) {
      final studentId = childMatch.group(1)!;
      final sub = childMatch.group(2) ?? '';

      try {
        if (sub.isEmpty && method == 'GET') {
          writeJson(request.response, HttpStatus.ok, await service.childProfile(userId, studentId, schoolId: schoolId));
          return true;
        }
        if (sub == '/attendance' && method == 'GET') {
          writeJson(request.response, HttpStatus.ok, await service.attendanceHistory(userId, studentId, schoolId: schoolId));
          return true;
        }
        if (sub == '/academics' && method == 'GET') {
          writeJson(request.response, HttpStatus.ok, await service.academics(userId, studentId, schoolId: schoolId));
          return true;
        }
        final reportCardExport = RegExp(r'^/report-cards/([^/]+)/export$').firstMatch(sub);
        if (reportCardExport != null && method == 'GET') {
          final reportCardId = reportCardExport.group(1)!;
          final format = request.uri.queryParameters['format'] ?? 'pdf';
          try {
            writeJson(
              request.response,
              HttpStatus.ok,
              await service.exportReportCard(
                userId,
                studentId,
                schoolId: schoolId,
                reportCardId: reportCardId,
                format: format,
              ),
            );
          } on StateError catch (e) {
            writeJson(request.response, HttpStatus.notFound, {'error': e.message});
          }
          return true;
        }
        if (sub == '/fees' && method == 'GET') {
          writeJson(request.response, HttpStatus.ok, await service.fees(userId, studentId, schoolId: schoolId));
          return true;
        }
        if (sub == '/health' && method == 'GET') {
          writeJson(request.response, HttpStatus.ok, await service.health(userId, studentId, schoolId: schoolId));
          return true;
        }
        if (sub == '/discipline' && method == 'GET') {
          writeJson(request.response, HttpStatus.ok, await service.discipline(userId, studentId, schoolId: schoolId));
          return true;
        }
        if (sub == '/transport' && method == 'GET') {
          writeJson(request.response, HttpStatus.ok, await service.transport(userId, studentId, schoolId: schoolId));
          return true;
        }
        if (sub == '/homework' && method == 'GET') {
          writeJson(request.response, HttpStatus.ok, await service.homework(userId, studentId, schoolId: schoolId));
          return true;
        }
        if (sub == '/boarding' && method == 'GET') {
          writeJson(request.response, HttpStatus.ok, await service.boarding(userId, studentId, schoolId: schoolId));
          return true;
        }
        if (sub == '/timetable' && method == 'GET') {
          writeJson(request.response, HttpStatus.ok, await service.childTimetable(userId, studentId, schoolId: schoolId));
          return true;
        }
      } on TenantAccessDenied catch (e) {
        writeJson(request.response, HttpStatus.forbidden, {'error': e.message});
        return true;
      } on StateError catch (e) {
        writeJson(request.response, HttpStatus.forbidden, {'error': e.message});
        return true;
      }
    }

    writeJson(request.response, HttpStatus.notFound, {'error': 'Not found'});
    return true;
  }

  Future<Map<String, dynamic>> _readBody(HttpRequest request) async {
    final raw = await utf8.decoder.bind(request).join();
    if (raw.isEmpty) return {};
    return jsonDecode(raw) as Map<String, dynamic>;
  }
}
