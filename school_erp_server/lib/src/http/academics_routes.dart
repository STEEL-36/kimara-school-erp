import 'dart:convert';
import 'dart:io';

import 'package:school_erp_server/src/tenant/resolve_tenant.dart';
import 'package:school_erp_server/src/tenant/tenant_context.dart';
import 'package:school_erp_server/src/models/erp_record.dart';
import 'package:school_erp_server/src/repositories/academic_structure_repository.dart';
import 'package:school_erp_server/src/repositories/attendance_records_repository.dart';
import 'package:school_erp_server/src/services/academic_term_guard.dart';
import 'package:school_erp_server/src/services/attendance_write_service.dart';
import 'package:school_erp_server/src/services/erp_modules_service.dart';
import 'package:school_erp_server/src/services/rbac_service.dart';
import 'package:school_erp_server/src/services/timetable_service.dart';

typedef AuditRecorder =
    Future<void> Function({
      required String actorUserId,
      required String actorRole,
      required String action,
      required String resourceType,
      String? resourceId,
      Map<String, dynamic>? beforeData,
      Map<String, dynamic>? afterData,
      Map<String, dynamic>? metadata,
    });

typedef AcademicStructureRepositoryFactory = AcademicStructureRepository Function(String schoolId);

class AcademicsRoutes {
  AcademicsRoutes({
    required this.modules,
    required this.rbac,
    required this.resolveTenant,
    required this.writeJson,
    required this.auditRecorder,
    AttendanceRecordsRepository? attendanceRecords,
    AcademicStructureRepositoryFactory? academicRepoFactory,
    TimetableService? timetableService,
  })  : _attendanceRecords = attendanceRecords,
        _attendanceWrite = attendanceRecords != null ? AttendanceWriteService(attendanceRecords) : null,
        _attendanceRead = attendanceRecords != null ? AttendanceReadService(attendanceRecords) : null,
        _academicRepoFactory = academicRepoFactory,
        _timetableService = timetableService;

  final ErpModulesService modules;
  final RbacService rbac;
  final ResolveTenant resolveTenant;
  final WriteJson writeJson;
  final AuditRecorder auditRecorder;
  final AttendanceRecordsRepository? _attendanceRecords;
  final AttendanceWriteService? _attendanceWrite;
  final AttendanceReadService? _attendanceRead;
  final AcademicStructureRepositoryFactory? _academicRepoFactory;
  final TimetableService? _timetableService;

  static const _resourcePaths = {
    'classes': 'classes',
    'subjects': 'subjects',
    'timetables': 'timetables',
    'exams': 'exams',
  };

  Future<bool> handle(HttpRequest request) async {
    final path = request.uri.path;
    if (!path.startsWith('/api/v1/academics')) return false;

    final method = request.method.toUpperCase();
    final tenant = await resolveTenant(request);
    if (tenant == null) {
      writeJson(request.response, HttpStatus.unauthorized, {'error': 'Unauthorized'});
      return true;
    }
    final role = tenant.activeRole;

    if (path == '/api/v1/academics/attendance/mark' && method == 'POST') {
      if (!rbac.canMarkAttendance(role)) {
        writeJson(request.response, HttpStatus.forbidden, {'error': 'Insufficient role'});
        return true;
      }
      final data = await _readBody(request);
      final className = data['className'] as String? ?? '';
      final date = data['date'] as String? ?? DateTime.now().toIso8601String().substring(0, 10);
      if (className.isEmpty) {
        writeJson(request.response, HttpStatus.badRequest, {'error': 'className is required'});
        return true;
      }
      try {
        final factory = _academicRepoFactory;
        if (factory != null) {
          await AcademicTermGuard(factory(tenant.activeSchoolId)).assertTermWritable();
        }
      } on StateError catch (e) {
        writeJson(request.response, HttpStatus.badRequest, {'error': e.message});
        return true;
      }

      final rawMarks = data['marks'];
      Map<String, String>? marks;
      if (rawMarks is Map) {
        marks = rawMarks.map((k, v) => MapEntry(k.toString(), v.toString()));
      }

      var present = (data['present'] as num?)?.toInt() ?? 0;
      var absent = (data['absent'] as num?)?.toInt() ?? 0;
      var late = (data['late'] as num?)?.toInt() ?? 0;
      if (marks != null && marks.isNotEmpty) {
        present = marks.values.where((m) => m.toUpperCase() == 'PRESENT').length;
        absent = marks.values.where((m) => m.toUpperCase() == 'ABSENT').length;
        late = marks.values.where((m) => m.toUpperCase() == 'LATE').length;
      }

      ErpRecord record;
      if (marks != null && marks.isNotEmpty && _attendanceWrite != null) {
        await _attendanceWrite.recordDaily(
          className: className,
          marks: marks,
          markedByUserId: tenant.userId,
          date: date,
          source: 'AM_REGISTER',
        );
        record = ErpRecord(
          id: 'att-$className-$date',
          fields: {
            'className': className,
            'date': date,
            'present': present,
            'absent': absent,
            'late': late,
            'source': 'attendance_records',
          },
        );
      } else {
        record = await modules.markAttendance(
          className: className,
          date: date,
          present: present,
          absent: absent,
          late: late,
        );
      }

      final attendanceRepo = _attendanceRecords;
      if (marks != null && marks.isNotEmpty && attendanceRepo != null && _attendanceWrite == null) {
        await attendanceRepo.upsertDailyRecords(
          className: className,
          marks: marks,
          markedByUserId: tenant.userId,
          date: date,
          source: 'AM_REGISTER',
        );
      }

      await auditRecorder(
        actorUserId: tenant.userId,
        actorRole: role.name,
        action: 'ATTENDANCE_MARK',
        resourceType: 'attendance',
        resourceId: record.id,
        afterData: record.toJson(),
        metadata: {'path': path, 'perStudent': marks?.length ?? 0},
      );
      writeJson(request.response, HttpStatus.ok, record.toJson());
      return true;
    }

    for (final entry in _resourcePaths.entries) {
      final segment = entry.key;
      final resource = entry.value;
      final base = '/api/v1/academics/$segment';

      if (path == base && method == 'GET') {
        if (!rbac.canAccessAcademics(role)) {
          writeJson(request.response, HttpStatus.forbidden, {'error': 'Insufficient role'});
          return true;
        }
        final items = await _listForResource(resource, tenant);
        writeJson(request.response, HttpStatus.ok, {'items': items.map((e) => e.toJson()).toList()});
        return true;
      }

      if (path == base && method == 'POST') {
        if (!rbac.canManageAcademics(role)) {
          writeJson(request.response, HttpStatus.forbidden, {'error': 'Insufficient role'});
          return true;
        }
        final data = await _readBody(request);
        final record = await modules.createAcademic(resource, data);
        await auditRecorder(
          actorUserId: tenant.userId,
          actorRole: role.name,
          action: 'CREATE',
          resourceType: resource,
          resourceId: record.id,
          afterData: record.toJson(),
          metadata: {'path': path},
        );
        writeJson(request.response, HttpStatus.created, record.toJson());
        return true;
      }

      if (path.startsWith('$base/') && path.length > base.length + 1) {
        final id = path.substring(base.length + 1);
        if (method == 'PUT') {
          if (!rbac.canManageAcademics(role)) {
            writeJson(request.response, HttpStatus.forbidden, {'error': 'Insufficient role'});
            return true;
          }
          final data = await _readBody(request);
          final before = await _findById(resource, id, tenant);
          final updated = await modules.updateAcademic(resource, id, data);
          if (updated == null) {
            writeJson(request.response, HttpStatus.notFound, {'error': 'Not found'});
            return true;
          }
          await auditRecorder(
            actorUserId: tenant.userId,
            actorRole: role.name,
            action: 'UPDATE',
            resourceType: resource,
            resourceId: id,
            beforeData: before?.toJson(),
            afterData: updated.toJson(),
            metadata: {'path': path},
          );
          writeJson(request.response, HttpStatus.ok, updated.toJson());
          return true;
        }
        if (method == 'DELETE') {
          if (!rbac.canManageAcademics(role)) {
            writeJson(request.response, HttpStatus.forbidden, {'error': 'Insufficient role'});
            return true;
          }
          final before = await _findById(resource, id, tenant);
          final deleted = await modules.deleteAcademic(resource, id);
          if (!deleted) {
            writeJson(request.response, HttpStatus.notFound, {'error': 'Not found'});
            return true;
          }
          await auditRecorder(
            actorUserId: tenant.userId,
            actorRole: role.name,
            action: 'DELETE',
            resourceType: resource,
            resourceId: id,
            beforeData: before?.toJson(),
            metadata: {'path': path},
          );
          writeJson(request.response, HttpStatus.ok, {'status': 'deleted', 'id': id});
          return true;
        }
      }
    }

    if (path == '/api/v1/academics/attendance' && method == 'GET') {
      if (!rbac.canAccessAcademics(role)) {
        writeJson(request.response, HttpStatus.forbidden, {'error': 'Insufficient role'});
        return true;
      }
      final readService = _attendanceRead;
      if (readService != null) {
        final fromRecords = await readService.dailyAggregates();
        if (fromRecords.isNotEmpty) {
          writeJson(request.response, HttpStatus.ok, {'items': fromRecords.map((e) => e.toJson()).toList()});
          return true;
        }
      }
      final items = await modules.academicsAttendance();
      writeJson(request.response, HttpStatus.ok, {'items': items.map((e) => e.toJson()).toList()});
      return true;
    }

    return false;
  }

  Future<List<ErpRecord>> _listForResource(String resource, TenantContext tenant) async {
    if (resource == 'timetables') {
      final timetable = _timetableService;
      if (timetable != null && tenant.activeSchoolId.isNotEmpty) {
        final slots = await timetable.listPublishedEntryMaps(tenant.activeSchoolId);
        return slots
            .map(
              (s) => ErpRecord(
                id: s['id'] as String? ?? '',
                fields: Map<String, dynamic>.from(s),
              ),
            )
            .toList();
      }
    }
    return switch (resource) {
      'classes' => modules.academicsClasses(),
      'subjects' => modules.academicsSubjects(),
      'timetables' => modules.academicsTimetables(),
      'exams' => modules.academicsExams(),
      _ => Future<List<ErpRecord>>.value([]),
    };
  }

  Future<Map<String, dynamic>> _readBody(HttpRequest request) async {
    final body = await utf8.decoder.bind(request).join();
    if (body.isEmpty) return <String, dynamic>{};
    return Map<String, dynamic>.from(jsonDecode(body) as Map);
  }

  Future<ErpRecord?> _findById(String resource, String id, TenantContext tenant) async {
    final items = await _listForResource(resource, tenant);
    for (final item in items) {
      if (item.id == id) return item;
    }
    return null;
  }
}
