import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/services/network/dio_provider.dart';

class HrRepository {
  const HrRepository(this._dio);
  final Dio _dio;

  Future<Map<String, dynamic>> loadDashboard() async {
    final r = await _dio.get<Map<String, dynamic>>('/api/v1/hr/dashboard');
    return r.data ?? {};
  }

  Future<Map<String, dynamic>> loadPermissions() async {
    final r = await _dio.get<Map<String, dynamic>>('/api/v1/hr/permissions');
    return r.data ?? {};
  }

  Future<List<Map<String, dynamic>>> listEmployees() async {
    final r = await _dio.get<Map<String, dynamic>>('/api/v1/hr/employees');
    final raw = r.data?['items'] as List<dynamic>? ?? [];
    return raw.map((e) => Map<String, dynamic>.from(e as Map)).toList();
  }

  Future<Map<String, dynamic>> getEmployee(String employeeId) async {
    final r = await _dio.get<Map<String, dynamic>>('/api/v1/hr/employees/$employeeId');
    return r.data ?? {};
  }

  Future<String> nextEmployeeNumber() async {
    final r = await _dio.get<Map<String, dynamic>>('/api/v1/hr/employees/next-number');
    return r.data?['employeeNumber'] as String? ?? '';
  }

  Future<Map<String, dynamic>> createEmployee(Map<String, dynamic> body) async {
    final r = await _dio.post<Map<String, dynamic>>('/api/v1/hr/employees', data: body);
    return r.data ?? {};
  }

  Future<Map<String, dynamic>> updateEmployee(String employeeId, Map<String, dynamic> body) async {
    final r = await _dio.patch<Map<String, dynamic>>('/api/v1/hr/employees/$employeeId', data: body);
    return r.data ?? {};
  }

  Future<List<int>> downloadBatchRegistrationTemplate() async {
    final response = await _dio.get<List<int>>(
      '/api/v1/hr/employees/batch-register/template',
      options: Options(responseType: ResponseType.bytes),
    );
    return response.data ?? <int>[];
  }

  Future<Map<String, dynamic>> uploadBatchRegistration({
    required String fileBase64,
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/api/v1/hr/employees/batch-register',
      data: {'fileBase64': fileBase64},
    );
    return response.data ?? <String, dynamic>{};
  }

  Future<Map<String, dynamic>> getTeacherQualifications(String employeeId) async {
    final r = await _dio.get<Map<String, dynamic>>('/api/v1/hr/employees/$employeeId/teacher-qualifications');
    return r.data ?? {};
  }

  Future<Map<String, dynamic>> updateTeacherQualificationProfile(String employeeId, Map<String, dynamic> body) async {
    final r = await _dio.post<Map<String, dynamic>>('/api/v1/hr/employees/$employeeId/teacher-qualifications', data: body);
    return r.data ?? {};
  }

  Future<Map<String, dynamic>> addTeacherSubjectQualification(String employeeId, Map<String, dynamic> body) async {
    final r = await _dio.post<Map<String, dynamic>>('/api/v1/hr/employees/$employeeId/teacher-qualifications', data: body);
    return r.data ?? {};
  }

  Future<void> removeTeacherSubjectQualification(String employeeId, String qualificationId) async {
    await _dio.delete('/api/v1/hr/employees/$employeeId/teacher-qualifications/$qualificationId');
  }

  Future<List<Map<String, dynamic>>> listDepartments() async {
    final r = await _dio.get<Map<String, dynamic>>('/api/v1/hr/departments');
    final raw = r.data?['items'] as List<dynamic>? ?? [];
    return raw.map((e) => Map<String, dynamic>.from(e as Map)).toList();
  }

  Future<List<Map<String, dynamic>>> listLeave() async {
    final r = await _dio.get<Map<String, dynamic>>('/api/v1/hr/leave');
    final raw = r.data?['items'] as List<dynamic>? ?? [];
    return raw.map((e) => Map<String, dynamic>.from(e as Map)).toList();
  }

  Future<Map<String, dynamic>> createLeave(Map<String, dynamic> body) async {
    final r = await _dio.post<Map<String, dynamic>>('/api/v1/hr/leave', data: body);
    return r.data ?? {};
  }

  Future<Map<String, dynamic>> reviewLeave(String leaveId, Map<String, dynamic> body) async {
    final r = await _dio.post<Map<String, dynamic>>('/api/v1/hr/leave/$leaveId/review', data: body);
    return r.data ?? {};
  }

  Future<List<Map<String, dynamic>>> listPayrollRuns() async {
    final r = await _dio.get<Map<String, dynamic>>('/api/v1/hr/payroll/runs');
    final raw = r.data?['items'] as List<dynamic>? ?? [];
    return raw.map((e) => Map<String, dynamic>.from(e as Map)).toList();
  }

  Future<Map<String, dynamic>> createPayrollRun(Map<String, dynamic> body) async {
    final r = await _dio.post<Map<String, dynamic>>('/api/v1/hr/payroll/runs', data: body);
    return r.data ?? {};
  }

  Future<List<Map<String, dynamic>>> listPayslips(String payrollRunId) async {
    final r = await _dio.get<Map<String, dynamic>>(
      '/api/v1/hr/payroll/payslips',
      queryParameters: {'payrollRunId': payrollRunId},
    );
    return (r.data?['items'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();
  }

  Future<Map<String, dynamic>> getPayslip(String payslipId) async {
    final r = await _dio.get<Map<String, dynamic>>('/api/v1/hr/payslips/$payslipId');
    return r.data ?? {};
  }

  Future<Map<String, dynamic>> exportPayslip(String payslipId, {String format = 'pdf'}) async {
    final r = await _dio.get<Map<String, dynamic>>(
      '/api/v1/hr/payslips/$payslipId/export',
      queryParameters: {'format': format},
    );
    return r.data ?? {};
  }

  Future<Map<String, dynamic>> loadSelfService() async {
    final r = await _dio.get<dynamic>('/api/v1/hr/self-service');
    final data = r.data;
    if (data is Map<String, dynamic>) return data;
    if (data is Map) return Map<String, dynamic>.from(data);
    return {};
  }

  Future<Map<String, dynamic>> loadReports({required String type}) async {
    final r = await _dio.get<Map<String, dynamic>>(
      '/api/v1/hr/reports',
      queryParameters: {'type': type},
    );
    return r.data ?? {};
  }

  Future<Map<String, dynamic>> exportReport({required String type, required String format}) async {
    final r = await _dio.get<Map<String, dynamic>>(
      '/api/v1/hr/reports/export',
      queryParameters: {'type': type, 'format': format},
    );
    return r.data ?? {};
  }

  Future<Map<String, dynamic>> exportEmployee(String employeeId, {required String format}) async {
    final r = await _dio.get<Map<String, dynamic>>(
      '/api/v1/hr/employees/$employeeId/export',
      queryParameters: {'format': format},
    );
    return r.data ?? {};
  }

  Future<Map<String, dynamic>> exportEnrollmentConfirmation(String employeeId) async {
    final r = await _dio.get<Map<String, dynamic>>(
      '/api/v1/hr/employees/$employeeId/enrollment-confirmation',
    );
    return r.data ?? {};
  }

  Future<Map<String, dynamic>> exportEmployees({required String format, List<String>? employeeIds}) async {
    if (employeeIds != null && employeeIds.isNotEmpty) {
      final r = await _dio.post<Map<String, dynamic>>(
        '/api/v1/hr/employees/export',
        data: {'format': format, 'employeeIds': employeeIds},
      );
      return r.data ?? {};
    }
    final r = await _dio.get<Map<String, dynamic>>(
      '/api/v1/hr/employees/export',
      queryParameters: {'format': format},
    );
    return r.data ?? {};
  }

  Future<List<Map<String, dynamic>>> listAttendance() async {
    final r = await _dio.get<Map<String, dynamic>>('/api/v1/hr/attendance');
    return (r.data?['items'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();
  }

  Future<Map<String, dynamic>> recordAttendance(Map<String, dynamic> body) async {
    final r = await _dio.post<Map<String, dynamic>>('/api/v1/hr/attendance', data: body);
    return r.data ?? {};
  }

  Future<List<Map<String, dynamic>>> listReviews() async {
    final r = await _dio.get<Map<String, dynamic>>('/api/v1/hr/reviews');
    return (r.data?['items'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();
  }

  Future<Map<String, dynamic>> createReview(Map<String, dynamic> body) async {
    final r = await _dio.post<Map<String, dynamic>>('/api/v1/hr/reviews', data: body);
    return r.data ?? {};
  }

  Future<List<Map<String, dynamic>>> listDisciplinary() async {
    final r = await _dio.get<Map<String, dynamic>>('/api/v1/hr/disciplinary');
    return (r.data?['items'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();
  }

  Future<Map<String, dynamic>> createDisciplinary(Map<String, dynamic> body) async {
    final r = await _dio.post<Map<String, dynamic>>('/api/v1/hr/disciplinary', data: body);
    return r.data ?? {};
  }

  Future<List<Map<String, dynamic>>> listTraining() async {
    final r = await _dio.get<Map<String, dynamic>>('/api/v1/hr/training');
    return (r.data?['items'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();
  }

  Future<Map<String, dynamic>> createTraining(Map<String, dynamic> body) async {
    final r = await _dio.post<Map<String, dynamic>>('/api/v1/hr/training', data: body);
    return r.data ?? {};
  }

  Future<Map<String, dynamic>> uploadDocument(Map<String, dynamic> body) async {
    final r = await _dio.post<Map<String, dynamic>>('/api/v1/hr/documents', data: body);
    return r.data ?? {};
  }

  Future<Map<String, dynamic>> getDocument(String documentId) async {
    final r = await _dio.get<Map<String, dynamic>>('/api/v1/hr/documents/$documentId');
    return r.data ?? {};
  }

  Future<List<Map<String, dynamic>>> listLoans({String? employeeId, String? status}) async {
    final r = await _dio.get<Map<String, dynamic>>(
      '/api/v1/hr/loans',
      queryParameters: {
        if (employeeId != null) 'employeeId': employeeId,
        if (status != null) 'status': status,
      },
    );
    return (r.data?['items'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();
  }

  Future<Map<String, dynamic>> createLoan(Map<String, dynamic> body) async {
    final r = await _dio.post<Map<String, dynamic>>('/api/v1/hr/loans', data: body);
    return r.data ?? {};
  }

  Future<List<Map<String, dynamic>>> listPromotions({String? employeeId}) async {
    final r = await _dio.get<Map<String, dynamic>>(
      '/api/v1/hr/promotions',
      queryParameters: employeeId == null ? null : {'employeeId': employeeId},
    );
    return (r.data?['items'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();
  }

  Future<Map<String, dynamic>> createPromotion(Map<String, dynamic> body) async {
    final r = await _dio.post<Map<String, dynamic>>('/api/v1/hr/promotions', data: body);
    return r.data ?? {};
  }
}

final hrRepositoryProvider = Provider<HrRepository>(
  (ref) => HrRepository(ref.watch(dioProvider)),
);
