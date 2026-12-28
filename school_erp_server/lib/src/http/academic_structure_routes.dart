import 'dart:convert';
import 'dart:io';

import 'package:dotenv/dotenv.dart';
import 'package:school_erp_server/src/repositories/catalog_store.dart';
import 'package:school_erp_server/src/repositories/repository_factory.dart';
import 'package:school_erp_server/src/services/export_service.dart';
import 'package:school_erp_server/src/tenant/academic_unit_filter.dart';
import 'package:school_erp_server/src/tenant/resolve_tenant.dart';
import 'package:school_erp_server/src/tenant/tenant_context.dart';
import 'package:school_erp_server/src/models/school_structure_type.dart';
import 'package:school_erp_server/src/models/mark_sheet.dart';
import 'package:school_erp_server/src/services/academic_results_read_service.dart';
import 'package:school_erp_server/src/services/academic_structure_service.dart';
import 'package:school_erp_server/src/services/class_management_service.dart';
import 'package:school_erp_server/src/services/rbac_service.dart';
import 'package:school_erp_server/src/services/school_branding_service.dart';
import 'package:school_erp_server/src/services/student_service.dart';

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

class AcademicStructureRoutes {
  AcademicStructureRoutes({
    required this.env,
    required this.rbac,
    required this.resolveTenant,
    required this.writeJson,
    required this.auditRecorder,
    required this.studentService,
    required this.academicResultsRead,
    required this.catalogStore,
    ExportService? exportService,
    this.brandingService,
  }) : _exportService = exportService ?? ExportService();

  final DotEnv env;
  final RbacService rbac;
  final ResolveTenant resolveTenant;
  final WriteJson writeJson;
  final AuditRecorder auditRecorder;
  final StudentService studentService;
  final AcademicResultsReadService academicResultsRead;
  final CatalogStore catalogStore;
  final SchoolBrandingService? brandingService;
  final ExportService _exportService;

  Future<bool> handle(HttpRequest request) async {
    final path = request.uri.path;
    if (!path.startsWith('/api/v1/academics/')) return false;

    final method = request.method.toUpperCase();
    final tenant = await resolveTenant(request);
    if (tenant == null) {
      writeJson(request.response, HttpStatus.unauthorized, {'error': 'Unauthorized'});
      return true;
    }
    final service = AcademicStructureService(
      buildAcademicStructureRepository(env, tenant.activeSchoolId),
      qualifications: buildTeacherQualificationRepository(env),
      timetable: buildTimetableRepository(env),
      students: studentService,
      classTeacher: buildClassTeacherRepository(env, catalogStore),
      attendanceRecords: buildAttendanceRecordsRepository(env),
      headmaster: buildHeadmasterRepository(env, catalogStore),
      exportService: _exportService,
      brandingService: brandingService,
      schoolId: tenant.activeSchoolId,
    );
    final role = tenant.activeRole;

    // School structure configuration (System Owner)
    if (path.startsWith('/api/v1/academics/school-structure')) {
      if (!rbac.canManagePlatformSchools(role)) {
        writeJson(request.response, HttpStatus.forbidden, {'error': 'System owner access required'});
        return true;
      }

      if (path == '/api/v1/academics/school-structure/preview' && method == 'GET') {
        final type = SchoolStructureType.fromCode(request.uri.queryParameters['structureType']);
        if (type == null) {
          writeJson(request.response, HttpStatus.badRequest, {'error': 'structureType required'});
          return true;
        }
        final items = await service.generateAcademicLevelsPreview(type);
        writeJson(request.response, HttpStatus.ok, {'items': items});
        return true;
      }

      final levelsMatch = RegExp(r'^/api/v1/academics/school-structure/([^/]+)/levels$').firstMatch(path);
      if (levelsMatch != null && method == 'GET') {
        final items = await service.getAcademicLevelsForSchool(levelsMatch.group(1)!);
        writeJson(request.response, HttpStatus.ok, {'items': items});
        return true;
      }

      if (path == '/api/v1/academics/school-structure' && method == 'POST') {
        try {
          final data = await _readBody(request);
          final created = await service.createSchoolStructure(data);
          writeJson(request.response, HttpStatus.created, created);
        } catch (e) {
          writeJson(request.response, HttpStatus.badRequest, {'error': e.toString()});
        }
        return true;
      }

      final structureMatch = RegExp(r'^/api/v1/academics/school-structure/([^/]+)$').firstMatch(path);
      if (structureMatch != null && method == 'PUT') {
        try {
          final updated = await service.updateSchoolStructure(structureMatch.group(1)!, await _readBody(request));
          writeJson(request.response, HttpStatus.ok, updated);
        } catch (e) {
          writeJson(request.response, HttpStatus.badRequest, {'error': e.toString()});
        }
        return true;
      }
    }

    // Academic years
    if (path == '/api/v1/academics/academic-years/active' && method == 'GET') {
      if (!rbac.canAccessAcademics(role)) {
        writeJson(request.response, HttpStatus.forbidden, {'error': 'Insufficient role'});
        return true;
      }
      final active = await service.getActiveYear();
      writeJson(request.response, HttpStatus.ok, active?.toJson() ?? {});
      return true;
    }

    if (path == '/api/v1/academics/academic-years' && method == 'GET') {
      if (!rbac.canAccessAcademics(role)) {
        writeJson(request.response, HttpStatus.forbidden, {'error': 'Insufficient role'});
        return true;
      }
      final items = await service.listYears();
      writeJson(request.response, HttpStatus.ok, {'items': items.map((e) => e.toJson()).toList()});
      return true;
    }

    if (path == '/api/v1/academics/academic-years' && method == 'POST') {
      if (!rbac.canManageAcademics(role)) {
        writeJson(request.response, HttpStatus.forbidden, {'error': 'Insufficient role'});
        return true;
      }
      try {
        final data = await _readBody(request);
        final created = await service.createYear(data);
        await _audit(tenant, 'CREATE', 'academic_year', created.id, after: created.toJson(), path: path);
        writeJson(request.response, HttpStatus.created, created.toJson());
      } on ArgumentError catch (e) {
        writeJson(request.response, HttpStatus.badRequest, {'error': e.message});
      }
      return true;
    }

    if (path.startsWith('/api/v1/academics/academic-years/') && path.endsWith('/activate') && method == 'POST') {
      if (!rbac.canManageAcademics(role)) {
        writeJson(request.response, HttpStatus.forbidden, {'error': 'Insufficient role'});
        return true;
      }
      final id = _segmentBeforeAction(path, '/activate');
      final activated = await service.activateYear(id);
      if (activated == null) {
        writeJson(request.response, HttpStatus.notFound, {'error': 'Not found'});
        return true;
      }
      await _audit(tenant, 'ACTIVATE', 'academic_year', id, after: activated.toJson(), path: path);
      writeJson(request.response, HttpStatus.ok, activated.toJson());
      return true;
    }

    if (path.startsWith('/api/v1/academics/academic-years/') && path.endsWith('/terms') && method == 'POST') {
      if (!rbac.canManageAcademics(role)) {
        writeJson(request.response, HttpStatus.forbidden, {'error': 'Insufficient role'});
        return true;
      }
      final yearId = _segmentBeforeAction(path, '/terms');
      try {
        final data = await _readBody(request);
        final term = await service.createTerm(yearId, data);
        await _audit(tenant, 'CREATE', 'term', term.id, after: term.toJson(), path: path);
        writeJson(request.response, HttpStatus.created, term.toJson());
      } on StateError catch (e) {
        writeJson(request.response, HttpStatus.notFound, {'error': e.message});
      }
      return true;
    }

    if (path.startsWith('/api/v1/academics/academic-years/') && method == 'PUT') {
      if (!rbac.canManageAcademics(role)) {
        writeJson(request.response, HttpStatus.forbidden, {'error': 'Insufficient role'});
        return true;
      }
      final id = path.substring('/api/v1/academics/academic-years/'.length);
      if (id.contains('/')) return false;
      final data = await _readBody(request);
      final updated = await service.updateYear(id, data);
      if (updated == null) {
        writeJson(request.response, HttpStatus.notFound, {'error': 'Not found'});
        return true;
      }
      await _audit(tenant, 'UPDATE', 'academic_year', id, after: updated.toJson(), path: path);
      writeJson(request.response, HttpStatus.ok, updated.toJson());
      return true;
    }

    // Terms
    if (path.startsWith('/api/v1/academics/terms/') && method == 'PUT') {
      if (!rbac.canManageAcademics(role)) {
        writeJson(request.response, HttpStatus.forbidden, {'error': 'Insufficient role'});
        return true;
      }
      final id = path.substring('/api/v1/academics/terms/'.length);
      if (id.contains('/')) return false;
      final data = await _readBody(request);
      final updated = await service.updateTerm(id, data);
      if (updated == null) {
        writeJson(request.response, HttpStatus.notFound, {'error': 'Not found'});
        return true;
      }
      await _audit(tenant, 'UPDATE', 'term', id, after: updated.toJson(), path: path);
      writeJson(request.response, HttpStatus.ok, updated.toJson());
      return true;
    }

    for (final action in ['open', 'close', 'lock']) {
      if (path.startsWith('/api/v1/academics/terms/') && path.endsWith('/$action') && method == 'POST') {
        if (!rbac.canManageAcademics(role)) {
          writeJson(request.response, HttpStatus.forbidden, {'error': 'Insufficient role'});
          return true;
        }
        final id = _segmentBeforeAction(path, '/$action');
        final status = switch (action) {
          'open' => 'OPEN',
          'close' => 'CLOSED',
          _ => 'LOCKED',
        };
        final updated = await service.setTermStatus(id, status);
        if (updated == null) {
          writeJson(request.response, HttpStatus.notFound, {'error': 'Not found'});
          return true;
        }
        await _audit(tenant, action.toUpperCase(), 'term', id, after: updated.toJson(), path: path);
        writeJson(request.response, HttpStatus.ok, updated.toJson());
        return true;
      }
    }

    // Grading schemes
    if (path == '/api/v1/academics/grading-schemes' && method == 'GET') {
      if (!rbac.canAccessAcademics(role)) {
        writeJson(request.response, HttpStatus.forbidden, {'error': 'Insufficient role'});
        return true;
      }
      final items = await service.listGradingSchemes();
      writeJson(request.response, HttpStatus.ok, {'items': items.map((e) => e.toJson()).toList()});
      return true;
    }

    if (path == '/api/v1/academics/grading-schemes' && method == 'POST') {
      if (!rbac.canManageAcademics(role)) {
        writeJson(request.response, HttpStatus.forbidden, {'error': 'Insufficient role'});
        return true;
      }
      try {
        final data = await _readBody(request);
        final created = await service.createGradingScheme(data);
        await _audit(tenant, 'CREATE', 'grading_scheme', created.id, after: created.toJson(), path: path);
        writeJson(request.response, HttpStatus.created, created.toJson());
      } on ArgumentError catch (e) {
        writeJson(request.response, HttpStatus.badRequest, {'error': e.message});
      }
      return true;
    }

    if (path.startsWith('/api/v1/academics/grading-schemes/') && method == 'PUT') {
      if (!rbac.canManageAcademics(role)) {
        writeJson(request.response, HttpStatus.forbidden, {'error': 'Insufficient role'});
        return true;
      }
      final id = path.substring('/api/v1/academics/grading-schemes/'.length);
      final data = await _readBody(request);
      final updated = await service.updateGradingScheme(id, data);
      if (updated == null) {
        writeJson(request.response, HttpStatus.notFound, {'error': 'Not found'});
        return true;
      }
      await _audit(tenant, 'UPDATE', 'grading_scheme', id, after: updated.toJson(), path: path);
      writeJson(request.response, HttpStatus.ok, updated.toJson());
      return true;
    }

    if (path.startsWith('/api/v1/academics/grading-schemes/') && method == 'DELETE') {
      if (!rbac.canManageAcademics(role)) {
        writeJson(request.response, HttpStatus.forbidden, {'error': 'Insufficient role'});
        return true;
      }
      final id = path.substring('/api/v1/academics/grading-schemes/'.length);
      final deleted = await service.deleteGradingScheme(id);
      if (!deleted) {
        writeJson(request.response, HttpStatus.notFound, {'error': 'Not found'});
        return true;
      }
      await _audit(tenant, 'DELETE', 'grading_scheme', id, path: path);
      writeJson(request.response, HttpStatus.ok, {'status': 'deleted', 'id': id});
      return true;
    }

    if (path == '/api/v1/academics/streams' && method == 'GET') {
      if (!rbac.canAccessAcademics(role)) {
        writeJson(request.response, HttpStatus.forbidden, {'error': 'Insufficient role'});
        return true;
      }
      final items = await service.listStreams(schoolId: tenant.activeSchoolId);
      writeJson(request.response, HttpStatus.ok, {'items': items});
      return true;
    }

    final classMgmt = ClassManagementService(studentService, catalog: catalogStore);

    if (path == '/api/v1/academics/classes/statistics' && method == 'GET') {
      if (!rbac.canAccessAcademics(role)) {
        writeJson(request.response, HttpStatus.forbidden, {'error': 'Insufficient role'});
        return true;
      }
      final division = request.uri.queryParameters['division'];
      final unit = request.uri.queryParameters['academicUnit'];
      final items = await classMgmt.listClassStatistics(
        schoolId: tenant.activeSchoolId,
        division: division,
        academicUnit: unit,
      );
      writeJson(request.response, HttpStatus.ok, {'items': items});
      return true;
    }

    if (path == '/api/v1/academics/classes/detail' && method == 'GET') {
      if (!rbac.canAccessAcademics(role)) {
        writeJson(request.response, HttpStatus.forbidden, {'error': 'Insufficient role'});
        return true;
      }
      final className = request.uri.queryParameters['className'] ?? '';
      final streamName = request.uri.queryParameters['streamName'];
      if (className.isEmpty) {
        writeJson(request.response, HttpStatus.badRequest, {'error': 'className is required'});
        return true;
      }
      final detail = await classMgmt.classDetail(
        schoolId: tenant.activeSchoolId,
        className: className,
        streamName: streamName,
      );
      writeJson(request.response, HttpStatus.ok, detail);
      return true;
    }

    final movementMatch = RegExp(r'^/api/v1/academics/students/([^/]+)/movement-history$').firstMatch(path);
    if (movementMatch != null && method == 'GET') {
      if (!rbac.canAccessAcademics(role)) {
        writeJson(request.response, HttpStatus.forbidden, {'error': 'Insufficient role'});
        return true;
      }
      final studentId = movementMatch.group(1)!;
      final items = await studentService.listMovementHistory(studentId);
      writeJson(request.response, HttpStatus.ok, {'items': items});
      return true;
    }

    if (path == '/api/v1/academics/subject-groups' && method == 'GET') {
      if (!rbac.canManageAcademics(role)) {
        writeJson(request.response, HttpStatus.forbidden, {'error': 'Insufficient role'});
        return true;
      }
      final className = request.uri.queryParameters['className'];
      final unit = listFilterAcademicUnit(tenant);
      final items = filterByClassNameUnit(
        await service.listSubjectGroups(className: className),
        unit,
        (g) => g.className,
      );
      writeJson(request.response, HttpStatus.ok, {'items': items.map((g) => g.toJson()).toList()});
      return true;
    }

    if (path == '/api/v1/academics/subject-groups' && method == 'POST') {
      if (!rbac.canManageAcademics(role)) {
        writeJson(request.response, HttpStatus.forbidden, {'error': 'Insufficient role'});
        return true;
      }
      final body = await _readBody(request);
      final saved = await service.createSubjectGroup(body);
      await _audit(tenant, 'CREATE', 'subject_group', saved.id, after: saved.toJson(), path: path);
      writeJson(request.response, HttpStatus.created, saved.toJson());
      return true;
    }

    if (path.startsWith('/api/v1/academics/subject-groups/') && method == 'DELETE') {
      if (!rbac.canManageAcademics(role)) {
        writeJson(request.response, HttpStatus.forbidden, {'error': 'Insufficient role'});
        return true;
      }
      final id = path.substring('/api/v1/academics/subject-groups/'.length);
      final deleted = await service.deleteSubjectGroup(id);
      if (!deleted) {
        writeJson(request.response, HttpStatus.notFound, {'error': 'Not found'});
        return true;
      }
      await _audit(tenant, 'DELETE', 'subject_group', id, path: path);
      writeJson(request.response, HttpStatus.ok, {'status': 'deleted', 'id': id});
      return true;
    }

    if (path == '/api/v1/academics/alumni' && method == 'GET') {
      if (!rbac.canAccessAcademics(role)) {
        writeJson(request.response, HttpStatus.forbidden, {'error': 'Insufficient role'});
        return true;
      }
      final items = filterClassMaps(
        await service.listAlumni(schoolId: tenant.activeSchoolId),
        listFilterAcademicUnit(tenant),
      );
      writeJson(request.response, HttpStatus.ok, {'items': items});
      return true;
    }

    // Marks
    if (path == '/api/v1/academics/marks/pending-hod-approval' && method == 'GET') {
      if (!rbac.canApproveMarksAsHod(role)) {
        writeJson(request.response, HttpStatus.forbidden, {'error': 'Insufficient role'});
        return true;
      }
      final query = _markSheetQuery(request.uri.queryParameters);
      final items = filterMarkSheets(
        await service.listPendingHodMarkApprovals(query: query),
        listFilterAcademicUnit(tenant),
      );
      writeJson(request.response, HttpStatus.ok, {'items': items.map((e) => e.toJson()).toList()});
      return true;
    }

    if (path == '/api/v1/academics/marks/pending-approval' && method == 'GET') {
      if (!rbac.canManageAcademics(role)) {
        writeJson(request.response, HttpStatus.forbidden, {'error': 'Insufficient role'});
        return true;
      }
      final query = _markSheetQuery(request.uri.queryParameters);
      final items = filterMarkSheets(
        await service.listPendingMarkApprovals(query: query),
        listFilterAcademicUnit(tenant),
      );
      writeJson(request.response, HttpStatus.ok, {'items': items.map((e) => e.toJson()).toList()});
      return true;
    }

    if (path == '/api/v1/academics/marks' && method == 'GET') {
      if (!rbac.canAccessAcademics(role)) {
        writeJson(request.response, HttpStatus.forbidden, {'error': 'Insufficient role'});
        return true;
      }
      final params = request.uri.queryParameters;
      final status = params['status'];
      final query = _markSheetQuery(params);
      final items = filterMarkSheets(
        await service.listMarkSheets(status: status, query: query),
        listFilterAcademicUnit(tenant),
      );
      writeJson(request.response, HttpStatus.ok, {'items': items.map((e) => e.toJson()).toList()});
      return true;
    }

    if (path.startsWith('/api/v1/academics/marks/') && method == 'GET') {
      final suffix = path.substring('/api/v1/academics/marks/'.length);
      if (suffix == 'pending-approval' || suffix == 'pending-hod-approval') return false;
      if (!rbac.canAccessAcademics(role)) {
        writeJson(request.response, HttpStatus.forbidden, {'error': 'Insufficient role'});
        return true;
      }
      final sheet = await service.getMarkSheet(suffix);
      if (sheet == null) {
        writeJson(request.response, HttpStatus.notFound, {'error': 'Not found'});
        return true;
      }
      writeJson(request.response, HttpStatus.ok, sheet.toJson());
      return true;
    }

    for (final action in ['hod-approve', 'hod-reject', 'hod-return']) {
      if (path.startsWith('/api/v1/academics/marks/') && path.endsWith('/$action') && method == 'POST') {
        if (!rbac.canApproveMarksAsHod(role)) {
          writeJson(request.response, HttpStatus.forbidden, {'error': 'Insufficient role'});
          return true;
        }
        final id = _segmentBeforeAction(path, '/$action');
        try {
          final data = await _readBody(request);
          final updated = switch (action) {
            'hod-approve' => await service.hodApproveMarks(id, tenant.userId),
            'hod-reject' => await service.hodRejectMarks(
                id,
                data['reason'] as String? ?? '',
                tenant.userId,
              ),
            _ => await service.hodReturnMarksForCorrection(
                id,
                data['reason'] as String? ?? '',
                tenant.userId,
              ),
          };
          await _audit(tenant, action.toUpperCase(), 'mark_sheet', id, after: updated.toJson(), path: path);
          writeJson(request.response, HttpStatus.ok, updated.toJson());
        } on StateError catch (e) {
          writeJson(request.response, HttpStatus.badRequest, {'error': e.message});
        }
        return true;
      }
    }

    for (final action in ['approve', 'reject', 'return', 'publish', 'lock']) {
      if (path.startsWith('/api/v1/academics/marks/') && path.endsWith('/$action') && method == 'POST') {
        if (!rbac.canManageAcademics(role)) {
          writeJson(request.response, HttpStatus.forbidden, {'error': 'Insufficient role'});
          return true;
        }
        final id = _segmentBeforeAction(path, '/$action');
        try {
          final data = await _readBody(request);
          final updated = switch (action) {
            'approve' => await service.approveMarks(id, tenant.userId),
            'reject' => await service.rejectMarks(
                id,
                data['reason'] as String? ?? '',
                tenant.userId,
              ),
            'return' => await service.returnMarksForCorrection(
                id,
                data['reason'] as String? ?? '',
                tenant.userId,
              ),
            'publish' => await service.publishMarks(id, tenant.userId),
            _ => await service.lockMarks(id, tenant.userId),
          };
          await _audit(tenant, action.toUpperCase(), 'mark_sheet', id, after: updated.toJson(), path: path);
          writeJson(request.response, HttpStatus.ok, updated.toJson());
        } on StateError catch (e) {
          writeJson(request.response, HttpStatus.badRequest, {'error': e.message});
        }
        return true;
      }
    }

    final historyMatch = RegExp(r'^/api/v1/academics/students/([^/]+)/academic-history$').firstMatch(path);
    if (historyMatch != null && method == 'GET') {
      if (!rbac.canAccessAcademics(role)) {
        writeJson(request.response, HttpStatus.forbidden, {'error': 'Insufficient role'});
        return true;
      }
      final studentId = historyMatch.group(1)!;
      final items = await academicResultsRead.academicHistoryForStudent(
        schoolId: tenant.activeSchoolId,
        studentId: studentId,
      );
      writeJson(request.response, HttpStatus.ok, {'items': items});
      return true;
    }

    // Examinations (structured — not catalog)
    if (path == '/api/v1/academics/examinations-setup' && method == 'GET') {
      if (!rbac.canAccessAcademics(role)) {
        writeJson(request.response, HttpStatus.forbidden, {'error': 'Insufficient role'});
        return true;
      }
      final items = filterByClassNameUnit(
        await service.listExaminations(),
        listFilterAcademicUnit(tenant),
        (e) => e.className,
      );
      writeJson(request.response, HttpStatus.ok, {'items': items.map((e) => e.toJson()).toList()});
      return true;
    }
    if (path == '/api/v1/academics/examinations-setup' && method == 'POST') {
      if (!rbac.canManageAcademics(role)) {
        writeJson(request.response, HttpStatus.forbidden, {'error': 'Insufficient role'});
        return true;
      }
      try {
        final data = await _readBody(request);
        final created = await service.createExamination(data);
        writeJson(request.response, HttpStatus.created, created.toJson());
      } on ArgumentError catch (e) {
        writeJson(request.response, HttpStatus.badRequest, {'error': e.message});
      }
      return true;
    }
    if (path.startsWith('/api/v1/academics/examinations-setup/') && path.endsWith('/schedule') && method == 'POST') {
      if (!rbac.canManageAcademics(role)) {
        writeJson(request.response, HttpStatus.forbidden, {'error': 'Insufficient role'});
        return true;
      }
      final id = _segmentBeforeAction(path, '/schedule');
      try {
        final slots = await service.generateExamSchedule(id);
        writeJson(request.response, HttpStatus.ok, {'items': slots.map((s) => s.toJson()).toList()});
      } on StateError catch (e) {
        writeJson(request.response, HttpStatus.badRequest, {'error': e.message});
      }
      return true;
    }
    if (path.startsWith('/api/v1/academics/examinations-setup/') && method == 'GET') {
      final id = path.substring('/api/v1/academics/examinations-setup/'.length);
      if (id.contains('/')) return false;
      if (!rbac.canAccessAcademics(role)) {
        writeJson(request.response, HttpStatus.forbidden, {'error': 'Insufficient role'});
        return true;
      }
      final slots = await service.getExamSchedule(id);
      writeJson(request.response, HttpStatus.ok, {'items': slots.map((s) => s.toJson()).toList()});
      return true;
    }

    // Timetable builder
    if (path == '/api/v1/academics/timetable-slots' && method == 'GET') {
      if (!rbac.canAccessAcademics(role)) {
        writeJson(request.response, HttpStatus.forbidden, {'error': 'Insufficient role'});
        return true;
      }
      final status = request.uri.queryParameters['status'];
      final timetableRepo = buildTimetableRepository(env);
      final engineStatus = status == null || status.isEmpty || status == 'PUBLISHED' ? 'PUBLISHED' : status;
      final engineEntries = await timetableRepo.listEntriesForSchool(tenant.activeSchoolId, status: engineStatus);
      final unit = listFilterAcademicUnit(tenant);
      if (engineEntries.isNotEmpty) {
        final items = filterClassMaps(
          engineEntries
              .map(
                (e) => {
                  'id': e.id,
                  'className': e.classLabel,
                  'day': e.dayOfWeek,
                  'period': e.periodNumber,
                  'subject': e.subjectName,
                  'teacher': e.teacherName,
                  'room': e.roomName,
                  'status': engineStatus,
                  'source': 'timetable-engine',
                },
              )
              .toList(),
          unit,
        );
        writeJson(request.response, HttpStatus.ok, {'items': items, 'source': 'timetable-engine'});
        return true;
      }
      final items = filterTimetableSlots(
        await service.listTimetableSlots(status: status),
        unit,
      );
      writeJson(request.response, HttpStatus.ok, {'items': items.map((e) => e.toJson()).toList(), 'source': 'legacy'});
      return true;
    }
    if (path == '/api/v1/academics/timetable-slots' && method == 'POST') {
      if (!rbac.canManageAcademics(role)) {
        writeJson(request.response, HttpStatus.forbidden, {'error': 'Insufficient role'});
        return true;
      }
      final data = await _readBody(request);
      final created = await service.createTimetableSlot(data);
      writeJson(request.response, HttpStatus.created, created.toJson());
      return true;
    }
    if (path == '/api/v1/academics/timetable-slots/conflicts' && method == 'GET') {
      if (!rbac.canAccessAcademics(role)) {
        writeJson(request.response, HttpStatus.forbidden, {'error': 'Insufficient role'});
        return true;
      }
      final conflicts = await service.detectTimetableConflicts();
      writeJson(request.response, HttpStatus.ok, {'items': conflicts.map((c) => c.toJson()).toList()});
      return true;
    }
    if (path == '/api/v1/academics/timetable-slots/publish' && method == 'POST') {
      if (!rbac.canManageAcademics(role)) {
        writeJson(request.response, HttpStatus.forbidden, {'error': 'Insufficient role'});
        return true;
      }
      try {
        final published = await service.publishTimetable();
        writeJson(request.response, HttpStatus.ok, {'items': published.map((e) => e.toJson()).toList()});
      } on StateError catch (e) {
        writeJson(request.response, HttpStatus.badRequest, {'error': e.message});
      }
      return true;
    }
    if (path.startsWith('/api/v1/academics/timetable-slots/') && path.endsWith('/approve') && method == 'POST') {
      if (!rbac.canManageAcademics(role)) {
        writeJson(request.response, HttpStatus.forbidden, {'error': 'Insufficient role'});
        return true;
      }
      final id = _segmentBeforeAction(path, '/approve');
      try {
        final updated = await service.approveTimetableSlot(id);
        writeJson(request.response, HttpStatus.ok, updated.toJson());
      } on StateError catch (e) {
        writeJson(request.response, HttpStatus.badRequest, {'error': e.message});
      }
      return true;
    }

    // Results
    if (path == '/api/v1/academics/results' && method == 'GET') {
      if (!rbac.canAccessAcademics(role)) {
        writeJson(request.response, HttpStatus.forbidden, {'error': 'Insufficient role'});
        return true;
      }
      final className = request.uri.queryParameters['className'];
      final items = filterResultBundles(
        await service.listResults(className: className),
        listFilterAcademicUnit(tenant),
      );
      writeJson(request.response, HttpStatus.ok, {'items': items.map((e) => e.toJson()).toList()});
      return true;
    }
    if (path == '/api/v1/academics/results/generate' && method == 'POST') {
      if (!rbac.canManageAcademics(role)) {
        writeJson(request.response, HttpStatus.forbidden, {'error': 'Insufficient role'});
        return true;
      }
      try {
        final data = await _readBody(request);
        assertClassInAcademicUnit(tenant, data['className'] as String? ?? '');
        final bundle = await service.generateResults(
          examName: data['examName'] as String? ?? '',
          className: data['className'] as String? ?? '',
          term: data['term'] as String?,
          streamName: data['streamName'] as String?,
          examinationId: data['examinationId'] as String?,
          reportType: data['reportType'] as String? ?? 'TERM',
        );
        writeJson(request.response, HttpStatus.created, bundle.toJson());
      } on StateError catch (e) {
        writeJson(request.response, HttpStatus.badRequest, {'error': e.message});
      } on AcademicUnitAccessDenied catch (e) {
        writeJson(request.response, HttpStatus.forbidden, {'error': e.message});
      }
      return true;
    }

    // Promotions
    if (path == '/api/v1/academics/promotions/pending' && method == 'GET') {
      if (!rbac.canManageAcademics(role)) {
        writeJson(request.response, HttpStatus.forbidden, {'error': 'Insufficient role'});
        return true;
      }
      final items = filterPromotionCandidates(
        await service.listPendingPromotions(),
        listFilterAcademicUnit(tenant),
      );
      writeJson(request.response, HttpStatus.ok, {'items': items.map((e) => e.toJson()).toList()});
      return true;
    }
    if (path.startsWith('/api/v1/academics/promotions/') && path.endsWith('/approve') && method == 'POST') {
      if (!rbac.canManageAcademics(role)) {
        writeJson(request.response, HttpStatus.forbidden, {'error': 'Insufficient role'});
        return true;
      }
      final id = _segmentBeforeAction(path, '/approve');
      final updated = await service.approvePromotion(id, 'promote', approvedBy: tenant.userId);
      writeJson(request.response, HttpStatus.ok, updated.toJson());
      return true;
    }
    if (path.startsWith('/api/v1/academics/promotions/') && path.endsWith('/repeat') && method == 'POST') {
      if (!rbac.canManageAcademics(role)) {
        writeJson(request.response, HttpStatus.forbidden, {'error': 'Insufficient role'});
        return true;
      }
      final id = _segmentBeforeAction(path, '/repeat');
      final updated = await service.approvePromotion(id, 'repeat', approvedBy: tenant.userId);
      writeJson(request.response, HttpStatus.ok, updated.toJson());
      return true;
    }
    if (path.startsWith('/api/v1/academics/promotions/') && path.endsWith('/graduate') && method == 'POST') {
      if (!rbac.canManageAcademics(role)) {
        writeJson(request.response, HttpStatus.forbidden, {'error': 'Insufficient role'});
        return true;
      }
      final id = _segmentBeforeAction(path, '/graduate');
      final updated = await service.approvePromotion(id, 'graduate', approvedBy: tenant.userId);
      writeJson(request.response, HttpStatus.ok, updated.toJson());
      return true;
    }
    final alumniMatch = RegExp(r'^/api/v1/academics/students/([^/]+)/graduate-to-alumni$').firstMatch(path);
    if (alumniMatch != null && method == 'POST') {
      if (!rbac.canManageAcademics(role)) {
        writeJson(request.response, HttpStatus.forbidden, {'error': 'Insufficient role'});
        return true;
      }
      await service.graduateToAlumni(alumniMatch.group(1)!);
      writeJson(request.response, HttpStatus.ok, {'status': 'ALUMNI'});
      return true;
    }

    // Report cards
    if (path == '/api/v1/academics/report-cards' && method == 'GET') {
      if (!rbac.canAccessAcademics(role)) {
        writeJson(request.response, HttpStatus.forbidden, {'error': 'Insufficient role'});
        return true;
      }
      final className = request.uri.queryParameters['className'];
      final items = filterReportCards(
        await service.listReportCards(className: className),
        listFilterAcademicUnit(tenant),
      );
      writeJson(request.response, HttpStatus.ok, {'items': items.map((e) => e.toJson()).toList()});
      return true;
    }
    if (path == '/api/v1/academics/report-cards/generate' && method == 'POST') {
      if (!rbac.canManageAcademics(role)) {
        writeJson(request.response, HttpStatus.forbidden, {'error': 'Insufficient role'});
        return true;
      }
      try {
        final data = await _readBody(request);
        assertClassInAcademicUnit(tenant, data['className'] as String? ?? '');
        final cards = await service.generateReportCards(
          className: data['className'] as String? ?? '',
          term: data['term'] as String? ?? 'Term II',
          reportType: data['reportType'] as String? ?? 'TERM',
          streamName: data['streamName'] as String?,
          academicYear: data['academicYear'] as String?,
        );
        writeJson(request.response, HttpStatus.created, {'items': cards.map((e) => e.toJson()).toList()});
      } on StateError catch (e) {
        writeJson(request.response, HttpStatus.badRequest, {'error': e.message});
      } on AcademicUnitAccessDenied catch (e) {
        writeJson(request.response, HttpStatus.forbidden, {'error': e.message});
      }
      return true;
    }
    if (path == '/api/v1/academics/report-cards/export' && method == 'GET') {
      if (!rbac.canAccessAcademics(role)) {
        writeJson(request.response, HttpStatus.forbidden, {'error': 'Insufficient role'});
        return true;
      }
      final className = request.uri.queryParameters['className'] ?? '';
      final term = request.uri.queryParameters['term'];
      final streamName = request.uri.queryParameters['streamName'];
      final status = request.uri.queryParameters['status'];
      final format = request.uri.queryParameters['format'] ?? 'pdf';
      try {
        final payload = await service.exportClassReportCards(
          className: className,
          term: term,
          streamName: streamName,
          status: status,
          format: format,
        );
        writeJson(request.response, HttpStatus.ok, payload);
      } on ArgumentError catch (e) {
        writeJson(request.response, HttpStatus.badRequest, {'error': e.message});
      } on StateError catch (e) {
        writeJson(request.response, HttpStatus.notFound, {'error': e.message});
      }
      return true;
    }
    if (path.startsWith('/api/v1/academics/report-cards/') && path.endsWith('/export') && method == 'GET') {
      if (!rbac.canAccessAcademics(role)) {
        writeJson(request.response, HttpStatus.forbidden, {'error': 'Insufficient role'});
        return true;
      }
      final id = _segmentBeforeAction(path, '/export');
      final format = request.uri.queryParameters['format'] ?? 'pdf';
      try {
        final payload = await service.exportReportCard(id, format: format);
        writeJson(request.response, HttpStatus.ok, payload);
      } on StateError catch (e) {
        writeJson(request.response, HttpStatus.notFound, {'error': e.message});
      }
      return true;
    }
    if (path.startsWith('/api/v1/academics/report-cards/') && path.endsWith('/publish') && method == 'POST') {
      if (!rbac.canManageAcademics(role)) {
        writeJson(request.response, HttpStatus.forbidden, {'error': 'Insufficient role'});
        return true;
      }
      final id = _segmentBeforeAction(path, '/publish');
      try {
        final updated = await service.submitReportCardForRelease(
          id,
          requestedBy: tenant.user.fullName.isNotEmpty ? tenant.user.fullName : tenant.user.email,
        );
        await _audit(tenant, 'REPORT_CARD_SUBMIT', 'report_card', id, after: updated.toJson(), path: path);
        writeJson(request.response, HttpStatus.ok, updated.toJson());
      } on StateError catch (e) {
        writeJson(request.response, HttpStatus.badRequest, {'error': e.message});
      }
      return true;
    }
    if (path == '/api/v1/academics/report-cards/submit-all' && method == 'POST') {
      if (!rbac.canManageAcademics(role)) {
        writeJson(request.response, HttpStatus.forbidden, {'error': 'Insufficient role'});
        return true;
      }
      try {
        final data = await _readBody(request);
        final requestedBy = tenant.user.fullName.isNotEmpty ? tenant.user.fullName : tenant.user.email;
        final items = await service.submitAllDraftReportCardsForRelease(
          className: data['className'] as String?,
          term: data['term'] as String?,
          requestedBy: requestedBy,
        );
        await _audit(
          tenant,
          'REPORT_CARD_SUBMIT_ALL',
          'report_card',
          '',
          after: {'count': items.length},
          path: path,
        );
        writeJson(request.response, HttpStatus.ok, {'items': items.map((e) => e.toJson()).toList()});
      } on StateError catch (e) {
        writeJson(request.response, HttpStatus.badRequest, {'error': e.message});
      }
      return true;
    }
    if (path.startsWith('/api/v1/academics/report-cards/') && path.endsWith('/approve-release') && method == 'POST') {
      if (!rbac.canApproveReportCardRelease(role)) {
        writeJson(request.response, HttpStatus.forbidden, {'error': 'Headmaster approval required'});
        return true;
      }
      final id = _segmentBeforeAction(path, '/approve-release');
      try {
        final approvedBy = tenant.user.fullName.isNotEmpty ? tenant.user.fullName : tenant.user.email;
        final updated = await service.approveReportCardRelease(id, approvedBy: approvedBy);
        await _audit(tenant, 'REPORT_CARD_APPROVE', 'report_card', id, after: updated.toJson(), path: path);
        writeJson(request.response, HttpStatus.ok, updated.toJson());
      } on StateError catch (e) {
        writeJson(request.response, HttpStatus.badRequest, {'error': e.message});
      }
      return true;
    }

    // Announcements
    if (path == '/api/v1/academics/announcements' && method == 'GET') {
      if (!rbac.canAccessAcademics(role)) {
        writeJson(request.response, HttpStatus.forbidden, {'error': 'Insufficient role'});
        return true;
      }
      final items = await service.listAnnouncements();
      writeJson(request.response, HttpStatus.ok, {'items': items.map((e) => e.toJson()).toList()});
      return true;
    }
    if (path == '/api/v1/academics/announcements' && method == 'POST') {
      if (!rbac.canManageAcademics(role)) {
        writeJson(request.response, HttpStatus.forbidden, {'error': 'Insufficient role'});
        return true;
      }
      try {
        final data = await _readBody(request);
        final created = await service.createAnnouncement(data);
        writeJson(request.response, HttpStatus.created, created.toJson());
      } on ArgumentError catch (e) {
        writeJson(request.response, HttpStatus.badRequest, {'error': e.message});
      }
      return true;
    }
    if (path.startsWith('/api/v1/academics/announcements/') && path.endsWith('/send') && method == 'POST') {
      if (!rbac.canManageAcademics(role)) {
        writeJson(request.response, HttpStatus.forbidden, {'error': 'Insufficient role'});
        return true;
      }
      final id = _segmentBeforeAction(path, '/send');
      try {
        final sent = await service.sendAnnouncement(id);
        writeJson(request.response, HttpStatus.ok, sent.toJson());
      } on StateError catch (e) {
        writeJson(request.response, HttpStatus.badRequest, {'error': e.message});
      }
      return true;
    }

    // Curriculum
    if (path == '/api/v1/academics/curriculum/subjects' && method == 'GET') {
      if (!rbac.canAccessAcademics(role)) {
        writeJson(request.response, HttpStatus.forbidden, {'error': 'Insufficient role'});
        return true;
      }
      final items = await service.listCurriculumSubjects();
      writeJson(request.response, HttpStatus.ok, {'items': items.map((e) => e.toJson()).toList()});
      return true;
    }
    if (path == '/api/v1/academics/curriculum/subjects' && method == 'POST') {
      if (!rbac.canManageAcademics(role)) {
        writeJson(request.response, HttpStatus.forbidden, {'error': 'Insufficient role'});
        return true;
      }
      try {
        final data = await _readBody(request);
        final created = await service.createCurriculumSubject(data);
        writeJson(request.response, HttpStatus.created, created.toJson());
      } on ArgumentError catch (e) {
        writeJson(request.response, HttpStatus.badRequest, {'error': e.message});
      }
      return true;
    }
    if (path == '/api/v1/academics/curriculum/assignments' && method == 'GET') {
      if (!rbac.canAccessAcademics(role)) {
        writeJson(request.response, HttpStatus.forbidden, {'error': 'Insufficient role'});
        return true;
      }
      final className = request.uri.queryParameters['className'];
      final items = filterByClassNameUnit(
        await service.listSubjectAssignments(className: className),
        listFilterAcademicUnit(tenant),
        (a) => a.className,
      );
      writeJson(request.response, HttpStatus.ok, {'items': items.map((e) => e.toJson()).toList()});
      return true;
    }
    if (path == '/api/v1/academics/curriculum/assignments' && method == 'POST') {
      if (!rbac.canManageAcademics(role)) {
        writeJson(request.response, HttpStatus.forbidden, {'error': 'Insufficient role'});
        return true;
      }
      final data = await _readBody(request);
      final created = await service.createSubjectAssignment(data);
      writeJson(request.response, HttpStatus.created, created.toJson());
      return true;
    }
    if (path == '/api/v1/academics/curriculum/coverage' && method == 'GET') {
      if (!rbac.canAccessAcademics(role)) {
        writeJson(request.response, HttpStatus.forbidden, {'error': 'Insufficient role'});
        return true;
      }
      writeJson(request.response, HttpStatus.ok, await service.subjectCoverageReport());
      return true;
    }

    // Teacher allocation
    if (path == '/api/v1/academics/teachers/allocations' && method == 'GET') {
      if (!rbac.canAccessAcademics(role)) {
        writeJson(request.response, HttpStatus.forbidden, {'error': 'Insufficient role'});
        return true;
      }
      final q = request.uri.queryParameters;
      final items = filterByClassNameUnit(
        await service.listTeacherAllocations(
        teacherName: q['teacher'],
        subject: q['subject'],
        className: q['class'],
        stream: q['stream'],
        academicYear: q['academicYear'],
        term: q['term'],
      ),
        listFilterAcademicUnit(tenant),
        (a) => a.className,
      );
      writeJson(request.response, HttpStatus.ok, {'items': items.map((e) => e.toJson()).toList()});
      return true;
    }
    if (path == '/api/v1/academics/teachers/allocations/validate' && method == 'POST') {
      if (!rbac.canManageAcademics(role)) {
        writeJson(request.response, HttpStatus.forbidden, {'error': 'Insufficient role'});
        return true;
      }
      final data = await _readBody(request);
      writeJson(
        request.response,
        HttpStatus.ok,
        await service.validateAllocationQualification(
          schoolId: tenant.activeSchoolId,
          teacherId: data['teacherId'] as String? ?? '',
          subjectName: data['subjectName'] as String? ?? '',
          subjectId: data['subjectId'] as String?,
        ),
      );
      return true;
    }
    if (path.startsWith('/api/v1/academics/teachers/workload/') && method == 'GET') {
      if (!rbac.canAccessAcademics(role)) {
        writeJson(request.response, HttpStatus.forbidden, {'error': 'Insufficient role'});
        return true;
      }
      final teacherId = path.substring('/api/v1/academics/teachers/workload/'.length);
      final q = request.uri.queryParameters;
      writeJson(
        request.response,
        HttpStatus.ok,
        await service.teacherWorkload(
          teacherId: teacherId,
          teacherName: q['teacherName'],
          academicYear: q['academicYear'],
          term: q['term'],
        ),
      );
      return true;
    }
    if (path == '/api/v1/academics/teachers/allocation-analytics' && method == 'GET') {
      if (!rbac.canAccessAcademics(role)) {
        writeJson(request.response, HttpStatus.forbidden, {'error': 'Insufficient role'});
        return true;
      }
      writeJson(request.response, HttpStatus.ok, await service.allocationAnalytics());
      return true;
    }
    if (path == '/api/v1/academics/teachers/sync-timetable' && method == 'POST') {
      if (!rbac.canManageAcademics(role)) {
        writeJson(request.response, HttpStatus.forbidden, {'error': 'Insufficient role'});
        return true;
      }
      final data = await _readBody(request);
      final count = await service.syncTimetableFromAllocations(
        schoolId: tenant.activeSchoolId,
        timetableId: data['timetableId'] as String? ?? '',
        academicYear: data['academicYear'] as String?,
        term: data['term'] as String?,
      );
      writeJson(request.response, HttpStatus.ok, {'synced': count});
      return true;
    }
    if (path == '/api/v1/academics/teachers/timetable-conflicts' && method == 'GET') {
      if (!rbac.canAccessAcademics(role)) {
        writeJson(request.response, HttpStatus.forbidden, {'error': 'Insufficient role'});
        return true;
      }
      final timetableId = request.uri.queryParameters['timetableId'];
      writeJson(
        request.response,
        HttpStatus.ok,
        {
          'items': await service.timetableAllocationConflicts(
            schoolId: tenant.activeSchoolId,
            timetableId: timetableId,
          ),
        },
      );
      return true;
    }
    if (path == '/api/v1/academics/classes/subject-teachers' && method == 'GET') {
      if (!rbac.canAccessAcademics(role)) {
        writeJson(request.response, HttpStatus.forbidden, {'error': 'Insufficient role'});
        return true;
      }
      final q = request.uri.queryParameters;
      writeJson(
        request.response,
        HttpStatus.ok,
        {
          'items': await service.subjectTeachersForClass(
            className: q['className'] ?? '',
            streamName: q['streamName'] ?? '',
          ),
        },
      );
      return true;
    }
    if (path == '/api/v1/academics/teachers/allocations' && method == 'POST') {
      if (!rbac.canManageAcademics(role)) {
        writeJson(request.response, HttpStatus.forbidden, {'error': 'Insufficient role'});
        return true;
      }
      final data = await _readBody(request);
      try {
        final created = await service.createTeacherAllocation(
          data,
          schoolId: tenant.activeSchoolId,
          actorUserId: tenant.userId,
          forceOverride: data['forceOverride'] == true,
        );
        writeJson(request.response, HttpStatus.created, created.toJson());
      } on ArgumentError catch (e) {
        writeJson(request.response, HttpStatus.badRequest, {'error': e.message});
      }
      return true;
    }
    if (path.startsWith('/api/v1/academics/teachers/allocations/') && path.endsWith('/syllabus') && method == 'PUT') {
      if (!rbac.canManageAcademics(role)) {
        writeJson(request.response, HttpStatus.forbidden, {'error': 'Insufficient role'});
        return true;
      }
      final id = _segmentBeforeAction(path, '/syllabus');
      try {
        final data = await _readBody(request);
        final updated = await service.updateSyllabusProgress(id, (data['topicsCovered'] as num?)?.toInt() ?? 0);
        writeJson(request.response, HttpStatus.ok, updated.toJson());
      } on StateError catch (e) {
        writeJson(request.response, HttpStatus.badRequest, {'error': e.message});
      } on ArgumentError catch (e) {
        writeJson(request.response, HttpStatus.badRequest, {'error': e.message});
      }
      return true;
    }
    if (path == '/api/v1/academics/teachers/coverage' && method == 'GET') {
      if (!rbac.canAccessAcademics(role)) {
        writeJson(request.response, HttpStatus.forbidden, {'error': 'Insufficient role'});
        return true;
      }
      writeJson(request.response, HttpStatus.ok, await service.teacherCoverageReport());
      return true;
    }

    // Analytics
    if (path == '/api/v1/academics/analytics/overview' && method == 'GET') {
      if (!rbac.canAccessAcademics(role)) {
        writeJson(request.response, HttpStatus.forbidden, {'error': 'Insufficient role'});
        return true;
      }
      writeJson(request.response, HttpStatus.ok, await service.analyticsOverview(
        academicUnit: listFilterAcademicUnit(tenant),
      ));
      return true;
    }

    return false;
  }

  MarkSheetQuery? _markSheetQuery(Map<String, String> params) {
    final hasFilter = params.keys.any((k) =>
        {'academicYear', 'term', 'className', 'stream', 'streamName', 'subject', 'teacher', 'teacherName', 'studentId'}
            .contains(k));
    if (!hasFilter) return null;
    return MarkSheetQuery(
      academicYear: params['academicYear'],
      term: params['term'],
      className: params['className'],
      streamName: params['streamName'] ?? params['stream'],
      subject: params['subject'],
      teacherName: params['teacherName'] ?? params['teacher'],
      studentId: params['studentId'],
    );
  }

  String _segmentBeforeAction(String path, String actionSuffix) {
    final trimmed = path.substring(0, path.length - actionSuffix.length);
    return trimmed.substring(trimmed.lastIndexOf('/') + 1);
  }

  Future<Map<String, dynamic>> _readBody(HttpRequest request) async {
    final body = await utf8.decoder.bind(request).join();
    if (body.isEmpty) return <String, dynamic>{};
    return Map<String, dynamic>.from(jsonDecode(body) as Map);
  }

  Future<void> _audit(
    TenantContext tenant,
    String action,
    String resourceType,
    String resourceId, {
    Map<String, dynamic>? after,
    String? path,
  }) =>
      auditRecorder(
        actorUserId: tenant.userId,
        actorRole: tenant.activeRole.name,
        action: action,
        resourceType: resourceType,
        resourceId: resourceId.isEmpty ? null : resourceId,
        afterData: after,
        metadata: path == null ? null : {'path': path},
      );
}
