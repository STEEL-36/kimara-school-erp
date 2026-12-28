import 'dart:convert';
import 'dart:io';

import 'package:school_erp_server/src/tenant/resolve_tenant.dart';
import 'package:school_erp_server/src/tenant/tenant_context.dart';
import 'package:dotenv/dotenv.dart';
import 'package:school_erp_server/src/repositories/repository_factory.dart';
import 'package:school_erp_server/src/services/academic_structure_service.dart';
import 'package:school_erp_server/src/services/class_teacher_service.dart';
import 'package:school_erp_server/src/services/rbac_service.dart';
import 'package:school_erp_server/src/services/student_service.dart';


class ClassTeacherRoutes {
  ClassTeacherRoutes({
    required this.service,
    required this.rbac,
    required this.resolveTenant,
    required this.writeJson,
    required this.env,
    required this.studentService,
  });

  final ClassTeacherService service;
  final RbacService rbac;
  final ResolveTenant resolveTenant;
  final WriteJson writeJson;
  final DotEnv env;
  final StudentService studentService;

  Future<bool> handle(HttpRequest request) async {
    final path = request.uri.path;
    if (!path.startsWith('/api/v1/class-teacher')) return false;

    final method = request.method.toUpperCase();
    final tenant = await resolveTenant(request);
    if (tenant == null) {
      writeJson(request.response, HttpStatus.unauthorized, {'error': 'Unauthorized'});
      return true;
    }
    if (!rbac.canAccessClassTeacher(tenant.activeRole)) {
      writeJson(request.response, HttpStatus.forbidden, {'error': 'Class teacher role required'});
      return true;
    }
    if (path == '/api/v1/class-teacher/dashboard' && method == 'GET') {
      try {
        writeJson(request.response, HttpStatus.ok, await service.dashboardOverview(tenant));
      } on TenantAccessDenied catch (e) {
        writeJson(request.response, HttpStatus.forbidden, {'error': e.message});
      }
      return true;
    }
    if (path == '/api/v1/class-teacher/assignment' && method == 'GET') {
      final a = await service.getAssignmentForTenant(tenant);
      if (a == null) {
        writeJson(request.response, HttpStatus.notFound, {'error': 'No assignment'});
        return true;
      }
      writeJson(request.response, HttpStatus.ok, a.toJson());
      return true;
    }
    if (path == '/api/v1/class-teacher/students' && method == 'GET') {
      final a = await service.getAssignmentForTenant(tenant);
      if (a == null) {
        writeJson(request.response, HttpStatus.notFound, {'error': 'No assignment'});
        return true;
      }
      final students = await service.classStudents(tenant.activeSchoolId, a.className, a.streamName);
      writeJson(request.response, HttpStatus.ok, {'items': students.map((e) => e.toJson()).toList()});
      return true;
    }
    if (path == '/api/v1/class-teacher/attendance' && method == 'GET') {
      try {
        final marks = await service.todayAttendance(tenant);
        writeJson(request.response, HttpStatus.ok, {'marks': marks});
      } on TenantAccessDenied catch (e) {
        writeJson(request.response, HttpStatus.forbidden, {'error': e.message});
      }
      return true;
    }
    if (path == '/api/v1/class-teacher/attendance' && method == 'POST') {
      final data = await _readBody(request);
      try {
        await service.saveAttendance(tenant, data);
      } on TenantAccessDenied catch (e) {
        writeJson(request.response, HttpStatus.forbidden, {'error': e.message});
        return true;
      }
      writeJson(request.response, HttpStatus.ok, {'status': 'saved'});
      return true;
    }
    if (path == '/api/v1/class-teacher/discipline' && method == 'GET') {
      final items = await service.listDiscipline(tenant);
      writeJson(request.response, HttpStatus.ok, {'items': items.map((e) => e.toJson()).toList()});
      return true;
    }
    if (path == '/api/v1/class-teacher/discipline' && method == 'POST') {
      final data = await _readBody(request);
      try {
        final created = await service.createDiscipline(tenant, data);
        writeJson(request.response, HttpStatus.created, created.toJson());
      } on TenantAccessDenied catch (e) {
        writeJson(request.response, HttpStatus.forbidden, {'error': e.message});
      }
      return true;
    }
    if (path == '/api/v1/class-teacher/remarks' && method == 'GET') {
      final items = await service.listRemarks(tenant);
      writeJson(request.response, HttpStatus.ok, {'items': items.map((e) => e.toJson()).toList()});
      return true;
    }
    if (path == '/api/v1/class-teacher/remarks' && method == 'POST') {
      final data = await _readBody(request);
      final saved = await service.saveRemark(tenant, data);
      writeJson(request.response, HttpStatus.ok, saved.toJson());
      return true;
    }
    if (path == '/api/v1/class-teacher/remarks/submit' && method == 'POST') {
      try {
        final result = await service.submitRemarksForApproval(tenant);
        writeJson(request.response, HttpStatus.ok, result.toJson());
      } on StateError catch (e) {
        writeJson(request.response, HttpStatus.badRequest, {'error': e.message});
      }
      return true;
    }
    if (path == '/api/v1/class-teacher/promotions' && method == 'GET') {
      final items = await service.listPromotionRecommendations(tenant);
      writeJson(request.response, HttpStatus.ok, {'items': items.map((e) => e.toJson()).toList()});
      return true;
    }
    if (path == '/api/v1/class-teacher/promotions' && method == 'POST') {
      final data = await _readBody(request);
      final created = await service.createPromotionRecommendation(tenant, data);
      try {
        final assignment = await service.classAssignment(tenant);
        final student = await studentService.getStudent(created.studentId);
        if (student != null) {
          final academic = AcademicStructureService(
            buildAcademicStructureRepository(env, tenant.activeSchoolId),
            students: studentService,
          );
          await academic.ingestClassTeacherPromotion(
            recommendation: created,
            student: student,
            className: assignment.className,
            streamName: assignment.streamName,
          );
        }
      } catch (_) {}
      writeJson(request.response, HttpStatus.created, created.toJson());
      return true;
    }
    if (path == '/api/v1/class-teacher/notices' && method == 'GET') {
      final items = await service.listNotices(tenant);
      writeJson(request.response, HttpStatus.ok, {'items': items.map((e) => e.toJson()).toList()});
      return true;
    }
    if (path == '/api/v1/class-teacher/notices' && method == 'POST') {
      final data = await _readBody(request);
      final sent = await service.sendNotice(tenant, data);
      writeJson(request.response, HttpStatus.created, sent.toJson());
      return true;
    }
    if (path == '/api/v1/class-teacher/welfare' && method == 'GET') {
      final items = await service.listWelfare(tenant);
      writeJson(request.response, HttpStatus.ok, {'items': items.map((e) => e.toJson()).toList()});
      return true;
    }
    if (path == '/api/v1/class-teacher/welfare' && method == 'POST') {
      final data = await _readBody(request);
      final created = await service.createWelfareCase(tenant, data);
      writeJson(request.response, HttpStatus.created, created.toJson());
      return true;
    }
    if (path == '/api/v1/class-teacher/analytics' && method == 'GET') {
      writeJson(request.response, HttpStatus.ok, await service.classAnalytics(tenant));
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
