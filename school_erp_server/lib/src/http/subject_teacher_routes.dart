import 'dart:convert';
import 'dart:io';

import 'package:school_erp_server/src/tenant/academic_unit_filter.dart';
import 'package:school_erp_server/src/tenant/resolve_tenant.dart';
import 'package:school_erp_server/src/tenant/tenant_context.dart';
import 'package:school_erp_server/src/services/rbac_service.dart';
import 'package:school_erp_server/src/services/subject_teacher_service.dart';


class SubjectTeacherRoutes {
  SubjectTeacherRoutes({
    required this.service,
    required this.rbac,
    required this.resolveTenant,
    required this.writeJson,
  });

  final SubjectTeacherService service;
  final RbacService rbac;
  final ResolveTenant resolveTenant;
  final WriteJson writeJson;

  Future<bool> handle(HttpRequest request) async {
    final path = request.uri.path;
    if (!path.startsWith('/api/v1/subject-teacher')) return false;

    final method = request.method.toUpperCase();
    final tenant = await resolveTenant(request);
    if (tenant == null) {
      writeJson(request.response, HttpStatus.unauthorized, {'error': 'Unauthorized'});
      return true;
    }
    if (!rbac.canAccessSubjectTeacher(tenant.activeRole)) {
      writeJson(request.response, HttpStatus.forbidden, {'error': 'Subject teacher role required'});
      return true;
    }
    final userId = tenant.userId;

    if (path == '/api/v1/subject-teacher/dashboard' && method == 'GET') {
      writeJson(request.response, HttpStatus.ok, await service.dashboardOverview(tenant));
      return true;
    }
    if (path == '/api/v1/subject-teacher/assignments' && method == 'GET') {
      final items = filterSubjectAssignments(
        await service.getAssignments(userId),
        listFilterAcademicUnit(tenant),
      );
      writeJson(request.response, HttpStatus.ok, {'items': items.map((e) => e.toJson()).toList()});
      return true;
    }
    if (path == '/api/v1/subject-teacher/timetable' && method == 'GET') {
      final items = await service.getTimetable(userId);
      writeJson(request.response, HttpStatus.ok, {'items': items.map((e) => e.toJson()).toList()});
      return true;
    }
    if (path == '/api/v1/subject-teacher/students' && method == 'GET') {
      final className = request.uri.queryParameters['className'] ?? '';
      final streamName = request.uri.queryParameters['streamName'] ?? '';
      try {
        assertClassInAcademicUnit(tenant, className);
      } on AcademicUnitAccessDenied catch (e) {
        writeJson(request.response, HttpStatus.forbidden, {'error': e.message});
        return true;
      }
      final students = await service.classStudents(tenant.activeSchoolId, className, streamName);
      writeJson(request.response, HttpStatus.ok, {'items': students.map((e) => e.toJson()).toList()});
      return true;
    }
    if (path == '/api/v1/subject-teacher/scheme-of-work' && method == 'GET') {
      final items = await service.listScheme(userId);
      writeJson(request.response, HttpStatus.ok, {'items': items.map((e) => e.toJson()).toList()});
      return true;
    }
    if (path == '/api/v1/subject-teacher/scheme-of-work' && method == 'POST') {
      final data = await _readBody(request);
      final saved = await service.saveScheme(userId, data);
      writeJson(request.response, HttpStatus.ok, saved.toJson());
      return true;
    }
    if (path == '/api/v1/subject-teacher/lesson-plans' && method == 'GET') {
      final items = await service.listLessonPlans(userId);
      writeJson(request.response, HttpStatus.ok, {'items': items.map((e) => e.toJson()).toList()});
      return true;
    }
    if (path == '/api/v1/subject-teacher/lesson-plans' && method == 'POST') {
      final data = await _readBody(request);
      final saved = await service.saveLessonPlan(userId, data);
      writeJson(request.response, HttpStatus.ok, saved.toJson());
      return true;
    }
    if (path == '/api/v1/subject-teacher/syllabus-coverage' && method == 'GET') {
      final items = await service.listCoverage(userId);
      final report = await service.coverageReport(userId);
      writeJson(request.response, HttpStatus.ok, {'items': items.map((e) => e.toJson()).toList(), 'report': report});
      return true;
    }
    if (path == '/api/v1/subject-teacher/syllabus-coverage' && method == 'POST') {
      final data = await _readBody(request);
      final saved = await service.saveCoverage(userId, data);
      writeJson(request.response, HttpStatus.ok, saved.toJson());
      return true;
    }
    if (path == '/api/v1/subject-teacher/attendance' && method == 'GET') {
      final className = request.uri.queryParameters['className'] ?? '';
      final streamName = request.uri.queryParameters['streamName'] ?? '';
      final date = request.uri.queryParameters['date'] ??
          DateTime.now().toIso8601String().split('T').first;
      final marks = await service.loadSubjectAttendance(userId, className, streamName, date);
      writeJson(request.response, HttpStatus.ok, {'marks': marks});
      return true;
    }
    if (path == '/api/v1/subject-teacher/attendance' && method == 'POST') {
      final data = await _readBody(request);
      try {
        await service.saveSubjectAttendance(userId, data);
        writeJson(request.response, HttpStatus.ok, {'status': 'saved'});
      } on StateError catch (e) {
        writeJson(request.response, HttpStatus.badRequest, {'error': e.message});
      }
      return true;
    }
    if (path == '/api/v1/subject-teacher/assignments-tasks' && method == 'GET') {
      final items = await service.listAssignments(userId);
      writeJson(request.response, HttpStatus.ok, {'items': items.map((e) => e.toJson()).toList()});
      return true;
    }
    if (path == '/api/v1/subject-teacher/assignments-tasks' && method == 'POST') {
      final data = await _readBody(request);
      final saved = await service.saveAssignment(userId, data);
      writeJson(request.response, HttpStatus.created, saved.toJson());
      return true;
    }
    if (path == '/api/v1/subject-teacher/assessments' && method == 'GET') {
      final items = await service.listAssessments(userId);
      writeJson(request.response, HttpStatus.ok, {'items': items.map((e) => e.toJson()).toList()});
      return true;
    }
    if (path == '/api/v1/subject-teacher/assessments' && method == 'POST') {
      final data = await _readBody(request);
      final saved = await service.saveAssessment(userId, data);
      writeJson(request.response, HttpStatus.created, saved.toJson());
      return true;
    }
    if (path == '/api/v1/subject-teacher/marks' && method == 'GET') {
      final assessmentId = request.uri.queryParameters['assessmentId'];
      final items = await service.listMarks(userId, assessmentId: assessmentId);
      writeJson(request.response, HttpStatus.ok, {'items': items.map((e) => e.toJson()).toList()});
      return true;
    }
    if (path == '/api/v1/subject-teacher/marks' && method == 'POST') {
      final data = await _readBody(request);
      try {
        final saved = await service.saveMark(tenant, userId, data);
        writeJson(request.response, HttpStatus.ok, saved.toJson());
      } on StateError catch (e) {
        writeJson(request.response, HttpStatus.badRequest, {'error': e.message});
      }
      return true;
    }
    if (path.startsWith('/api/v1/subject-teacher/marks/') && path.endsWith('/submit') && method == 'POST') {
      final assessmentId = path.split('/')[5];
      try {
        await service.submitMarks(tenant, userId, assessmentId);
        writeJson(request.response, HttpStatus.ok, {'status': 'submitted'});
      } on StateError catch (e) {
        writeJson(request.response, HttpStatus.badRequest, {'error': e.message});
      }
      return true;
    }
    if (path == '/api/v1/subject-teacher/analytics' && method == 'GET') {
      writeJson(request.response, HttpStatus.ok, await service.analytics(userId));
      return true;
    }
    if (path == '/api/v1/subject-teacher/exams' && method == 'GET') {
      writeJson(request.response, HttpStatus.ok, await service.examOverview(userId));
      return true;
    }
    if (path.startsWith('/api/v1/subject-teacher/materials/') && method == 'GET') {
      final materialId = path.split('/').last;
      final item = await service.getMaterial(userId, materialId);
      if (item == null) {
        writeJson(request.response, HttpStatus.notFound, {'error': 'Material not found'});
        return true;
      }
      writeJson(request.response, HttpStatus.ok, item.toJson());
      return true;
    }
    if (path == '/api/v1/subject-teacher/materials' && method == 'GET') {
      final items = await service.listMaterials(userId);
      writeJson(request.response, HttpStatus.ok, {'items': items.map((e) => e.toSummaryJson()).toList()});
      return true;
    }
    if (path == '/api/v1/subject-teacher/materials' && method == 'POST') {
      final data = await _readBody(request);
      try {
        final saved = await service.saveMaterial(userId, data);
        writeJson(request.response, HttpStatus.created, saved.toSummaryJson());
      } on StateError catch (e) {
        writeJson(request.response, HttpStatus.badRequest, {'error': e.message});
      }
      return true;
    }
    if (path == '/api/v1/subject-teacher/remarks' && method == 'GET') {
      final items = await service.listRemarks(userId);
      writeJson(request.response, HttpStatus.ok, {'items': items.map((e) => e.toJson()).toList()});
      return true;
    }
    if (path == '/api/v1/subject-teacher/remarks' && method == 'POST') {
      final data = await _readBody(request);
      final saved = await service.saveRemark(userId, data);
      writeJson(request.response, HttpStatus.ok, saved.toJson());
      return true;
    }
    if (path == '/api/v1/subject-teacher/remarks/submit' && method == 'POST') {
      try {
        writeJson(request.response, HttpStatus.ok, await service.submitRemarksForApproval(userId));
      } on StateError catch (e) {
        writeJson(request.response, HttpStatus.badRequest, {'error': e.message});
      }
      return true;
    }
    if (path == '/api/v1/subject-teacher/discipline' && method == 'GET') {
      final items = await service.listDisciplineReferrals(userId);
      writeJson(request.response, HttpStatus.ok, {'items': items.map((e) => e.toJson()).toList()});
      return true;
    }
    if (path == '/api/v1/subject-teacher/discipline' && method == 'POST') {
      final data = await _readBody(request);
      try {
        final created = await service.createDisciplineReferral(userId, data);
        writeJson(request.response, HttpStatus.created, created.toJson());
      } on StateError catch (e) {
        writeJson(request.response, HttpStatus.badRequest, {'error': e.message});
      }
      return true;
    }
    if (path == '/api/v1/subject-teacher/diary' && method == 'GET') {
      final items = await service.listDiaryEntries(userId);
      writeJson(request.response, HttpStatus.ok, {'items': items.map((e) => e.toJson()).toList()});
      return true;
    }
    if (path == '/api/v1/subject-teacher/diary' && method == 'POST') {
      final data = await _readBody(request);
      try {
        final saved = await service.saveDiaryEntry(userId, data);
        writeJson(request.response, HttpStatus.ok, saved.toJson());
      } on StateError catch (e) {
        writeJson(request.response, HttpStatus.badRequest, {'error': e.message});
      }
      return true;
    }
    if (path == '/api/v1/subject-teacher/student-leave' && method == 'GET') {
      final items = await service.listStudentLeaveForTeacher(tenant, userId);
      writeJson(request.response, HttpStatus.ok, {'items': items});
      return true;
    }
    if (path == '/api/v1/subject-teacher/notices' && method == 'GET') {
      final items = await service.listNotices(userId);
      writeJson(request.response, HttpStatus.ok, {'items': items.map((e) => e.toJson()).toList()});
      return true;
    }
    if (path == '/api/v1/subject-teacher/notices' && method == 'POST') {
      final data = await _readBody(request);
      final sent = await service.sendNotice(userId, data);
      writeJson(request.response, HttpStatus.created, sent.toJson());
      return true;
    }
    if (path == '/api/v1/subject-teacher/reports' && method == 'GET') {
      writeJson(request.response, HttpStatus.ok, await service.reports(userId));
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
