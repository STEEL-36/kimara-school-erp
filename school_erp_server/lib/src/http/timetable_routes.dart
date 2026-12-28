import 'dart:convert';
import 'dart:io';

import 'package:school_erp_server/src/tenant/resolve_tenant.dart';
import 'package:school_erp_server/src/models/erp_role.dart';
import 'package:school_erp_server/src/services/rbac_service.dart';
import 'package:school_erp_server/src/services/timetable_service.dart';


class TimetableRoutes {
  TimetableRoutes({
    required this.service,
    required this.rbac,
    required this.resolveTenant,
    required this.writeJson,
  });

  final TimetableService service;
  final RbacService rbac;
  final ResolveTenant resolveTenant;
  final WriteJson writeJson;

  

  bool _canManage(ErpRole role) => rbac.canManageAcademics(role) || role == ErpRole.headmaster;

  Future<bool> handle(HttpRequest request) async {
    final path = request.uri.path;
    if (!path.startsWith('/api/v1/timetables')) return false;

    final method = request.method.toUpperCase();
    final tenant = await resolveTenant(request);
    if (tenant == null) {
      writeJson(request.response, HttpStatus.unauthorized, {'error': 'Unauthorized'});
      return true;
    }

    final schoolId = tenant.activeSchoolId;

    if (path == '/api/v1/timetables/dashboard' && method == 'GET') {
      writeJson(request.response, HttpStatus.ok, await service.dashboard(schoolId: schoolId, role: tenant.activeRole));
      return true;
    }

    if (path == '/api/v1/timetables/config' && method == 'GET') {
      writeJson(request.response, HttpStatus.ok, {'config': (await service.getConfig(schoolId))?.toJson()});
      return true;
    }

    if (path == '/api/v1/timetables/config' && method == 'POST') {
      if (!_canManage(tenant.activeRole)) {
        writeJson(request.response, HttpStatus.forbidden, {'error': 'Insufficient role'});
        return true;
      }
      final body = await _readBody(request);
      writeJson(request.response, HttpStatus.ok, {'config': (await service.saveConfig(schoolId, body)).toJson()});
      return true;
    }

    if (path == '/api/v1/timetables/classrooms' && method == 'GET') {
      writeJson(request.response, HttpStatus.ok, {'items': await service.listClassrooms(schoolId)});
      return true;
    }

    if (path == '/api/v1/timetables/classrooms' && method == 'POST') {
      if (!_canManage(tenant.activeRole)) {
        writeJson(request.response, HttpStatus.forbidden, {'error': 'Insufficient role'});
        return true;
      }
      writeJson(request.response, HttpStatus.created, await service.createClassroom(schoolId, await _readBody(request)));
      return true;
    }

    if (path == '/api/v1/timetables' && method == 'GET') {
      writeJson(
        request.response,
        HttpStatus.ok,
        {'items': await service.listTimetables(schoolId, status: request.uri.queryParameters['status'])},
      );
      return true;
    }

    if (path == '/api/v1/timetables' && method == 'POST') {
      if (!_canManage(tenant.activeRole)) {
        writeJson(request.response, HttpStatus.forbidden, {'error': 'Insufficient role'});
        return true;
      }
      writeJson(request.response, HttpStatus.created, await service.createTimetable(schoolId, await _readBody(request)));
      return true;
    }

    if (path == '/api/v1/timetables/reports' && method == 'GET') {
      writeJson(
        request.response,
        HttpStatus.ok,
        await service.reports(
          schoolId: schoolId,
          reportType: request.uri.queryParameters['type'] ?? 'class',
          timetableId: request.uri.queryParameters['timetableId'],
          teacherId: request.uri.queryParameters['teacherId'],
          classId: request.uri.queryParameters['classId'],
        ),
      );
      return true;
    }

    if (path == '/api/v1/timetables/audit' && method == 'GET') {
      writeJson(request.response, HttpStatus.ok, {'items': await service.auditLog(schoolId)});
      return true;
    }

    if (path == '/api/v1/timetables/attendance-context' && method == 'GET') {
      final q = request.uri.queryParameters;
      writeJson(
        request.response,
        HttpStatus.ok,
        {
          'context': await service.attendanceContext(
            schoolId: schoolId,
            classId: q['classId'] ?? '',
            streamId: q['streamId'],
            dayOfWeek: q['dayOfWeek'] ?? '',
            periodNumber: int.tryParse(q['periodNumber'] ?? ''),
          ),
        },
      );
      return true;
    }

    if (path == '/api/v1/timetables/teacher-schedule' && method == 'GET') {
      final q = request.uri.queryParameters;
      writeJson(
        request.response,
        HttpStatus.ok,
        await service.teacherTimetable(
          schoolId: schoolId,
          teacherId: q['teacherId'] ?? tenant.userId,
          teacherName: q['teacherName'],
        ),
      );
      return true;
    }

    if (path == '/api/v1/timetables/class-schedule' && method == 'GET') {
      final q = request.uri.queryParameters;
      writeJson(
        request.response,
        HttpStatus.ok,
        await service.classTimetable(
          schoolId: schoolId,
          classId: q['classId'] ?? '',
          streamId: q['streamId'],
          combinationCode: q['combinationCode'],
        ),
      );
      return true;
    }

    if (path == '/api/v1/timetables/substitutions' && method == 'GET') {
      writeJson(
        request.response,
        HttpStatus.ok,
        {'items': await service.listSubstitutions(schoolId, date: request.uri.queryParameters['date'])},
      );
      return true;
    }

    if (path == '/api/v1/timetables/substitutions' && method == 'POST') {
      if (!_canManage(tenant.activeRole)) {
        writeJson(request.response, HttpStatus.forbidden, {'error': 'Insufficient role'});
        return true;
      }
      writeJson(
        request.response,
        HttpStatus.created,
        await service.assignSubstitution(
          schoolId: schoolId,
          body: await _readBody(request),
          actorUserId: tenant.userId,
          actorRole: tenant.activeRole.name,
        ),
      );
      return true;
    }

    if (path == '/api/v1/timetables/exam-entries' && method == 'GET') {
      writeJson(
        request.response,
        HttpStatus.ok,
        {
          'items': await service.listExamTimetable(
            schoolId,
            request.uri.queryParameters['examinationId'] ?? '',
          ),
        },
      );
      return true;
    }

    if (path == '/api/v1/timetables/exam-entries' && method == 'POST') {
      if (!_canManage(tenant.activeRole)) {
        writeJson(request.response, HttpStatus.forbidden, {'error': 'Insufficient role'});
        return true;
      }
      final saved = await service.saveExamEntry(schoolId, await _readBody(request));
      writeJson(request.response, HttpStatus.created, saved.first);
      return true;
    }

    final idMatch = RegExp(r'^/api/v1/timetables/([^/]+)(/.*)?$').firstMatch(path);
    if (idMatch != null) {
      final timetableId = idMatch.group(1)!;
      final sub = idMatch.group(2) ?? '';

      if (sub.isEmpty && method == 'GET') {
        writeJson(request.response, HttpStatus.ok, await service.getTimetableDetail(timetableId));
        return true;
      }

      if (sub == '/entries' && method == 'POST') {
        try {
          writeJson(request.response, HttpStatus.created, await service.saveEntry(timetableId, await _readBody(request)));
        } on StateError catch (e) {
          writeJson(request.response, HttpStatus.conflict, {'error': e.message});
        }
        return true;
      }

      if (sub == '/clashes' && method == 'GET') {
        writeJson(request.response, HttpStatus.ok, {'items': await service.detectClashes(timetableId)});
        return true;
      }

      if (sub == '/generate' && method == 'POST') {
        try {
          writeJson(request.response, HttpStatus.ok, {'items': await service.generateTimetable(schoolId, timetableId)});
        } on StateError catch (e) {
          writeJson(request.response, HttpStatus.badRequest, {'error': e.message});
        }
        return true;
      }

      if (sub == '/submit-review' && method == 'POST') {
        try {
          writeJson(
            request.response,
            HttpStatus.ok,
            await service.submitForReview(
              timetableId: timetableId,
              actorUserId: tenant.userId,
              actorRole: tenant.activeRole.name,
              schoolId: schoolId,
            ),
          );
        } on StateError catch (e) {
          writeJson(request.response, HttpStatus.conflict, {'error': e.message});
        }
        return true;
      }

      if (sub == '/approve' && method == 'POST') {
        writeJson(
          request.response,
          HttpStatus.ok,
          await service.headmasterApprove(
            timetableId: timetableId,
            actorUserId: tenant.userId,
            actorRole: tenant.activeRole.name,
            schoolId: schoolId,
          ),
        );
        return true;
      }

      if (sub == '/publish' && method == 'POST') {
        try {
          writeJson(
            request.response,
            HttpStatus.ok,
            await service.publish(
              timetableId: timetableId,
              actorUserId: tenant.userId,
              actorRole: tenant.activeRole.name,
              schoolId: schoolId,
            ),
          );
        } on StateError catch (e) {
          writeJson(request.response, HttpStatus.conflict, {'error': e.message});
        }
        return true;
      }

      final entryMatch = RegExp(r'^/entries/([^/]+)$').firstMatch(sub);
      if (entryMatch != null && method == 'DELETE') {
        await service.deleteEntry(entryMatch.group(1)!);
        writeJson(request.response, HttpStatus.ok, {'ok': true});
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
