import 'dart:convert';
import 'dart:io';

import 'package:school_erp_server/src/services/hr_permissions.dart';
import 'package:school_erp_server/src/services/hr_service.dart';
import 'package:school_erp_server/src/services/hr_staff_batch_service.dart';
import 'package:school_erp_server/src/services/rbac_service.dart';
import 'package:school_erp_server/src/tenant/resolve_tenant.dart';

typedef WriteHrBytes = void Function(
  HttpResponse response,
  int statusCode,
  List<int> bytes, {
  required String contentType,
  String? filename,
});

class HrRoutes {
  HrRoutes({
    required this.service,
    required this.rbac,
    required this.resolveTenant,
    required this.writeJson,
    this.writeBytes,
    this.staffBatch,
    this.syncEmployeeRecords,
  });

  final HrService service;
  final RbacService rbac;
  final ResolveTenant resolveTenant;
  final WriteJson writeJson;
  final WriteHrBytes? writeBytes;
  final HrStaffBatchService? staffBatch;
  final Future<void> Function(String schoolId)? syncEmployeeRecords;

  late final HrPermissions _perms = HrPermissions(rbac);

  Future<bool> handle(HttpRequest request) async {
    final path = request.uri.path;
    if (!path.startsWith('/api/v1/hr')) return false;

    final method = request.method.toUpperCase();
    final tenant = await resolveTenant(request);
    if (tenant == null) {
      writeJson(request.response, HttpStatus.unauthorized, {'error': 'Unauthorized'});
      return true;
    }
    if (!_perms.canAccess(tenant.activeRole)) {
      writeJson(request.response, HttpStatus.forbidden, {'error': 'HR access required'});
      return true;
    }

    final schoolId = tenant.activeSchoolId;
    if (schoolId.isEmpty) {
      writeJson(request.response, HttpStatus.badRequest, {'error': 'Active school context required'});
      return true;
    }

    if (path == '/api/v1/hr/dashboard' && method == 'GET') {
      await syncEmployeeRecords?.call(schoolId);
      writeJson(request.response, HttpStatus.ok, await service.hrDashboard(schoolId));
      return true;
    }

    if (path == '/api/v1/hr/permissions' && method == 'GET') {
      writeJson(request.response, HttpStatus.ok, service.permissionsFor(tenant.activeRole));
      return true;
    }

    if (path == '/api/v1/hr/employees' && method == 'GET') {
      await syncEmployeeRecords?.call(schoolId);
      final q = request.uri.queryParameters;
      writeJson(
        request.response,
        HttpStatus.ok,
        {
          'items': await service.listEmployees(
            schoolId,
            status: q['status'],
            departmentId: q['departmentId'],
          ),
        },
      );
      return true;
    }

    if (path == '/api/v1/hr/employees/next-number' && method == 'GET') {
      if (!_perms.canManageEmployees(tenant.activeRole)) {
        writeJson(request.response, HttpStatus.forbidden, {'error': 'Insufficient role'});
        return true;
      }
      writeJson(request.response, HttpStatus.ok, {'employeeNumber': await service.nextEmployeeNumber(schoolId)});
      return true;
    }

    if (path == '/api/v1/hr/employees/batch-register/template' && method == 'GET') {
      if (!_perms.canManageEmployees(tenant.activeRole)) {
        writeJson(request.response, HttpStatus.forbidden, {'error': 'Insufficient role'});
        return true;
      }
      final batch = staffBatch;
      final byteWriter = writeBytes;
      if (batch == null || byteWriter == null) {
        writeJson(request.response, HttpStatus.serviceUnavailable, {'error': 'HR batch upload service unavailable'});
        return true;
      }
      final bytes = await batch.generateTemplateBytesForSchool(schoolId: schoolId);
      byteWriter(
        request.response,
        HttpStatus.ok,
        bytes,
        contentType: 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
        filename: HrStaffBatchService.templateFileName,
      );
      return true;
    }

    if (path == '/api/v1/hr/employees/batch-register' && method == 'POST') {
      if (!_perms.canManageEmployees(tenant.activeRole)) {
        writeJson(request.response, HttpStatus.forbidden, {'error': 'Insufficient role'});
        return true;
      }
      final batch = staffBatch;
      if (batch == null) {
        writeJson(request.response, HttpStatus.serviceUnavailable, {'error': 'HR batch upload service unavailable'});
        return true;
      }
      final data = await _readBody(request);
      final fileBase64 = data['fileBase64'] as String? ?? '';
      try {
        final result = await batch.registerFromBase64(
          fileBase64,
          schoolId: schoolId,
          actorUserId: tenant.userId,
          actorRole: tenant.activeRole.name,
        );
        writeJson(request.response, HttpStatus.ok, result.toJson());
      } catch (e) {
        writeJson(request.response, HttpStatus.badRequest, {'error': _errorMessage(e)});
      }
      return true;
    }

    if (path == '/api/v1/hr/employees' && method == 'POST') {
      if (!_perms.canManageEmployees(tenant.activeRole)) {
        writeJson(request.response, HttpStatus.forbidden, {'error': 'Insufficient role'});
        return true;
      }
      try {
        final body = await _readBody(request);
        writeJson(
          request.response,
          HttpStatus.created,
          await service.createEmployee(schoolId, {
            ...body,
            'actorUserId': tenant.userId,
            'actorRole': tenant.activeRole.name,
          }),
        );
      } catch (e) {
        writeJson(request.response, HttpStatus.badRequest, {'error': _errorMessage(e)});
      }
      return true;
    }

    if (path == '/api/v1/hr/employees/export' && (method == 'GET' || method == 'POST')) {
      final q = request.uri.queryParameters;
      final body = method == 'POST' ? await _readBody(request) : q;
      final format = body['format'] as String? ?? q['format'] ?? 'pdf';
      final ids = body['employeeIds'] is List
          ? (body['employeeIds'] as List).map((e) => e.toString()).toList()
          : null;
      writeJson(
        request.response,
        HttpStatus.ok,
        await service.exportEmployees(schoolId: schoolId, employeeIds: ids, format: format),
      );
      return true;
    }

    final employeeMatch = RegExp(r'^/api/v1/hr/employees/([^/]+)$').firstMatch(path);
    if (employeeMatch != null && method == 'GET') {
      writeJson(request.response, HttpStatus.ok, await service.getEmployee(employeeMatch.group(1)!));
      return true;
    }
    if (employeeMatch != null && method == 'PATCH') {
      if (!_perms.canManageEmployees(tenant.activeRole)) {
        writeJson(request.response, HttpStatus.forbidden, {'error': 'Insufficient role'});
        return true;
      }
      try {
        writeJson(
          request.response,
          HttpStatus.ok,
          await service.updateEmployee(employeeMatch.group(1)!, await _readBody(request)),
        );
      } catch (e) {
        writeJson(request.response, HttpStatus.badRequest, {'error': _errorMessage(e)});
      }
      return true;
    }

    final teacherQualMatch = RegExp(r'^/api/v1/hr/employees/([^/]+)/teacher-qualifications$').firstMatch(path);
    if (teacherQualMatch != null && method == 'GET') {
      if (!_perms.canManageEmployees(tenant.activeRole) && !_perms.canAccess(tenant.activeRole)) {
        writeJson(request.response, HttpStatus.forbidden, {'error': 'Insufficient role'});
        return true;
      }
      try {
        writeJson(request.response, HttpStatus.ok, await service.getTeacherQualifications(teacherQualMatch.group(1)!));
      } on StateError catch (e) {
        writeJson(request.response, HttpStatus.notFound, {'error': e.message});
      }
      return true;
    }
    if (teacherQualMatch != null && method == 'POST') {
      if (!_perms.canManageEmployees(tenant.activeRole)) {
        writeJson(request.response, HttpStatus.forbidden, {'error': 'Insufficient role'});
        return true;
      }
      try {
        final data = await _readBody(request);
        if (data.containsKey('subjectName')) {
          final created = await service.addTeacherSubjectQualification(teacherQualMatch.group(1)!, data);
          writeJson(request.response, HttpStatus.created, created);
        } else {
          final updated = await service.updateTeacherQualificationProfile(teacherQualMatch.group(1)!, data);
          writeJson(request.response, HttpStatus.ok, updated);
        }
      } on StateError catch (e) {
        writeJson(request.response, HttpStatus.notFound, {'error': e.message});
      } on ArgumentError catch (e) {
        writeJson(request.response, HttpStatus.badRequest, {'error': e.message});
      }
      return true;
    }
    final teacherQualIdMatch = RegExp(r'^/api/v1/hr/employees/([^/]+)/teacher-qualifications/([^/]+)$').firstMatch(path);
    if (teacherQualIdMatch != null && method == 'DELETE') {
      if (!_perms.canManageEmployees(tenant.activeRole)) {
        writeJson(request.response, HttpStatus.forbidden, {'error': 'Insufficient role'});
        return true;
      }
      final removed = await service.removeTeacherSubjectQualification(
        teacherQualIdMatch.group(1)!,
        teacherQualIdMatch.group(2)!,
      );
      writeJson(request.response, removed ? HttpStatus.ok : HttpStatus.notFound, {'status': removed ? 'deleted' : 'not_found'});
      return true;
    }

    final enrollmentConfirmMatch = RegExp(r'^/api/v1/hr/employees/([^/]+)/enrollment-confirmation$').firstMatch(path);
    if (enrollmentConfirmMatch != null && method == 'GET') {
      try {
        writeJson(
          request.response,
          HttpStatus.ok,
          await service.exportEnrollmentConfirmation(enrollmentConfirmMatch.group(1)!),
        );
      } on StateError catch (e) {
        writeJson(request.response, HttpStatus.notFound, {'error': e.message});
      }
      return true;
    }

    final employeeExportMatch = RegExp(r'^/api/v1/hr/employees/([^/]+)/export$').firstMatch(path);
    if (employeeExportMatch != null && method == 'GET') {
      final format = request.uri.queryParameters['format'] ?? 'pdf';
      writeJson(
        request.response,
        HttpStatus.ok,
        await service.exportEmployee(employeeExportMatch.group(1)!, format: format),
      );
      return true;
    }

    if (path == '/api/v1/hr/departments' && method == 'GET') {
      writeJson(request.response, HttpStatus.ok, {'items': await service.listDepartments(schoolId)});
      return true;
    }

    if (path == '/api/v1/hr/leave' && method == 'GET') {
      final q = request.uri.queryParameters;
      writeJson(
        request.response,
        HttpStatus.ok,
        {'items': await service.listLeave(schoolId, status: q['status'], employeeId: q['employeeId'])},
      );
      return true;
    }

    if (path == '/api/v1/hr/leave' && method == 'POST') {
      final body = await _readBody(request);
      writeJson(
        request.response,
        HttpStatus.created,
        await service.requestLeave(
          schoolId: schoolId,
          employeeId: body['employeeId'] as String? ?? '',
          body: body,
        ),
      );
      return true;
    }

    final leaveReviewMatch = RegExp(r'^/api/v1/hr/leave/([^/]+)/review$').firstMatch(path);
    if (leaveReviewMatch != null && method == 'POST') {
      if (!_perms.canApproveStaffLeave(tenant.activeRole)) {
        writeJson(request.response, HttpStatus.forbidden, {'error': 'Insufficient role'});
        return true;
      }
      try {
        writeJson(
          request.response,
          HttpStatus.ok,
          await service.reviewLeave(
            leaveId: leaveReviewMatch.group(1)!,
            actorRole: tenant.activeRole,
            actorUserId: tenant.userId,
            body: await _readBody(request),
          ),
        );
      } catch (e) {
        writeJson(request.response, HttpStatus.badRequest, {'error': _errorMessage(e)});
      }
      return true;
    }

    if (path == '/api/v1/hr/payroll/runs' && method == 'GET') {
      if (!_perms.canProcessPayroll(tenant.activeRole)) {
        writeJson(request.response, HttpStatus.forbidden, {'error': 'Payroll authorization required'});
        return true;
      }
      writeJson(request.response, HttpStatus.ok, {'items': await service.listPayrollRuns(schoolId)});
      return true;
    }

    if (path == '/api/v1/hr/payroll/runs' && method == 'POST') {
      if (!_perms.canProcessPayroll(tenant.activeRole)) {
        writeJson(request.response, HttpStatus.forbidden, {'error': 'Insufficient role'});
        return true;
      }
      writeJson(
        request.response,
        HttpStatus.created,
        await service.createPayrollRun(schoolId, await _readBody(request)),
      );
      return true;
    }

    if (path == '/api/v1/hr/payroll/payslips' && method == 'GET') {
      if (!_perms.canProcessPayroll(tenant.activeRole)) {
        writeJson(request.response, HttpStatus.forbidden, {'error': 'Payroll authorization required'});
        return true;
      }
      final runId = request.uri.queryParameters['payrollRunId'];
      writeJson(
        request.response,
        HttpStatus.ok,
        {'items': await service.listPayslips(payrollRunId: runId)},
      );
      return true;
    }

    final payslipMatch = RegExp(r'^/api/v1/hr/payslips/([^/]+)$').firstMatch(path);
    if (payslipMatch != null && method == 'GET') {
      if (!_perms.canProcessPayroll(tenant.activeRole)) {
        writeJson(request.response, HttpStatus.forbidden, {'error': 'Payroll authorization required'});
        return true;
      }
      writeJson(request.response, HttpStatus.ok, await service.getPayslip(payslipMatch.group(1)!));
      return true;
    }

    final payslipExportMatch = RegExp(r'^/api/v1/hr/payslips/([^/]+)/export$').firstMatch(path);
    if (payslipExportMatch != null && method == 'GET') {
      if (!_perms.canProcessPayroll(tenant.activeRole)) {
        writeJson(request.response, HttpStatus.forbidden, {'error': 'Payroll authorization required'});
        return true;
      }
      final format = request.uri.queryParameters['format'] ?? 'pdf';
      writeJson(
        request.response,
        HttpStatus.ok,
        await service.exportPayslip(payslipExportMatch.group(1)!, format: format),
      );
      return true;
    }

    if (path == '/api/v1/hr/self-service' && method == 'GET') {
      writeJson(request.response, HttpStatus.ok, await service.selfService(tenant.userId, schoolId));
      return true;
    }

    if (path == '/api/v1/hr/reports' && method == 'GET') {
      final type = request.uri.queryParameters['type'] ?? 'headcount';
      writeJson(request.response, HttpStatus.ok, await service.reports(schoolId, type: type));
      return true;
    }

    if (path == '/api/v1/hr/reports/export' && method == 'GET') {
      final q = request.uri.queryParameters;
      writeJson(
        request.response,
        HttpStatus.ok,
        await service.exportReport(
          schoolId: schoolId,
          type: q['type'] ?? 'headcount',
          format: q['format'] ?? 'pdf',
        ),
      );
      return true;
    }

    if (path == '/api/v1/hr/attendance' && method == 'GET') {
      final q = request.uri.queryParameters;
      writeJson(
        request.response,
        HttpStatus.ok,
        {'items': await service.listAttendance(schoolId, employeeId: q['employeeId'], date: q['date'])},
      );
      return true;
    }

    if (path == '/api/v1/hr/attendance' && method == 'POST') {
      final body = await _readBody(request);
      body['schoolId'] = schoolId;
      writeJson(request.response, HttpStatus.created, await service.saveAttendance(body));
      return true;
    }

    if (path == '/api/v1/hr/reviews' && method == 'GET') {
      final q = request.uri.queryParameters;
      writeJson(
        request.response,
        HttpStatus.ok,
        {'items': await service.listReviews(schoolId, employeeId: q['employeeId'])},
      );
      return true;
    }

    if (path == '/api/v1/hr/reviews' && method == 'POST') {
      final body = await _readBody(request);
      body['schoolId'] = schoolId;
      writeJson(request.response, HttpStatus.created, await service.saveReview(body));
      return true;
    }

    if (path == '/api/v1/hr/disciplinary' && method == 'GET') {
      final q = request.uri.queryParameters;
      writeJson(
        request.response,
        HttpStatus.ok,
        {'items': await service.listDisciplinary(schoolId, employeeId: q['employeeId'])},
      );
      return true;
    }

    if (path == '/api/v1/hr/disciplinary' && method == 'POST') {
      final body = await _readBody(request);
      body['schoolId'] = schoolId;
      writeJson(request.response, HttpStatus.created, await service.saveDisciplinary(body));
      return true;
    }

    if (path == '/api/v1/hr/training' && method == 'GET') {
      final q = request.uri.queryParameters;
      writeJson(
        request.response,
        HttpStatus.ok,
        {'items': await service.listTraining(schoolId, employeeId: q['employeeId'])},
      );
      return true;
    }

    if (path == '/api/v1/hr/training' && method == 'POST') {
      final body = await _readBody(request);
      body['schoolId'] = schoolId;
      writeJson(request.response, HttpStatus.created, await service.saveTraining(body));
      return true;
    }

    final docDetail = RegExp(r'^/api/v1/hr/documents/([^/]+)$').firstMatch(path);
    if (docDetail != null && method == 'GET') {
      final doc = await service.getDocument(docDetail.group(1)!);
      if (doc == null) {
        writeJson(request.response, HttpStatus.notFound, {'error': 'Document not found'});
      } else {
        writeJson(request.response, HttpStatus.ok, doc.toJson());
      }
      return true;
    }

    if (path == '/api/v1/hr/documents' && method == 'POST') {
      if (!_perms.canManageEmployees(tenant.activeRole)) {
        writeJson(request.response, HttpStatus.forbidden, {'error': 'Insufficient role'});
        return true;
      }
      try {
        final body = await _readBody(request);
        body['schoolId'] = schoolId;
        final saved = await service.uploadDocument(body);
        saved.remove('fileContent');
        writeJson(request.response, HttpStatus.created, saved);
      } on StateError catch (e) {
        writeJson(request.response, HttpStatus.badRequest, {'error': e.message});
      } catch (e) {
        writeJson(request.response, HttpStatus.badRequest, {'error': _errorMessage(e)});
      }
      return true;
    }

    if (path == '/api/v1/hr/loans' && method == 'GET') {
      final q = request.uri.queryParameters;
      writeJson(
        request.response,
        HttpStatus.ok,
        {
          'items': await service.listLoans(
            schoolId,
            employeeId: q['employeeId'],
            status: q['status'],
          ),
        },
      );
      return true;
    }

    if (path == '/api/v1/hr/loans' && method == 'POST') {
      if (!_perms.canManageEmployees(tenant.activeRole)) {
        writeJson(request.response, HttpStatus.forbidden, {'error': 'Insufficient role'});
        return true;
      }
      writeJson(
        request.response,
        HttpStatus.created,
        await service.saveLoan(schoolId, await _readBody(request)),
      );
      return true;
    }

    if (path == '/api/v1/hr/promotions' && method == 'GET') {
      final q = request.uri.queryParameters;
      writeJson(
        request.response,
        HttpStatus.ok,
        {
          'items': await service.listPromotions(
            schoolId,
            employeeId: q['employeeId'],
          ),
        },
      );
      return true;
    }

    if (path == '/api/v1/hr/promotions' && method == 'POST') {
      if (!_perms.canManageEmployees(tenant.activeRole)) {
        writeJson(request.response, HttpStatus.forbidden, {'error': 'Insufficient role'});
        return true;
      }
      writeJson(
        request.response,
        HttpStatus.created,
        await service.savePromotion(schoolId, await _readBody(request)),
      );
      return true;
    }

    writeJson(request.response, HttpStatus.notFound, {'error': 'Not found'});
    return true;
  }

  Future<Map<String, dynamic>> _readBody(HttpRequest request) async {
    final raw = await utf8.decoder.bind(request).join();
    if (raw.isEmpty) return {};
    return Map<String, dynamic>.from(jsonDecode(raw) as Map);
  }
}

String _errorMessage(Object error) {
  if (error is ArgumentError) return error.message ?? error.toString();
  final text = error.toString();
  if (text.startsWith('Invalid argument(s): ')) return text.substring('Invalid argument(s): '.length);
  if (text.startsWith('StateError: ')) return text.substring('StateError: '.length);
  return text;
}
