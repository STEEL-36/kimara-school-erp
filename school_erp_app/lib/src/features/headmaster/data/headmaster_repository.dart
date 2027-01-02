import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/services/network/dio_provider.dart';

class HeadmasterRepository {
  const HeadmasterRepository(this._dio);
  final Dio _dio;

  Future<Map<String, dynamic>> loadDashboard() async {
    final r = await _dio.get<Map<String, dynamic>>('/api/v1/headmaster/dashboard');
    return r.data ?? {};
  }

  Future<Map<String, dynamic>> loadStatistics() async {
    final r = await _dio.get<Map<String, dynamic>>('/api/v1/headmaster/statistics');
    return r.data ?? {};
  }

  Future<List<Map<String, dynamic>>> listAdmissions() async => _items('/api/v1/headmaster/admissions');

  Future<Map<String, dynamic>> registerStudent(Map<String, dynamic> body) async {
    final r = await _dio.post<Map<String, dynamic>>('/api/v1/headmaster/admissions/register', data: body);
    return r.data ?? {};
  }

  Future<Map<String, dynamic>> reviewAdmission(Map<String, dynamic> body) async {
    final r = await _dio.post<Map<String, dynamic>>('/api/v1/headmaster/admissions/review', data: body);
    return r.data ?? {};
  }

  Future<List<Map<String, dynamic>>> listStudents({String? className, String? stream, String? status}) async {
    final q = <String, dynamic>{};
    if (className != null && className.isNotEmpty) q['class'] = className;
    if (stream != null && stream.isNotEmpty) q['stream'] = stream;
    if (status != null && status.isNotEmpty) q['status'] = status;
    final r = await _dio.get<Map<String, dynamic>>('/api/v1/headmaster/students', queryParameters: q.isEmpty ? null : q);
    return (r.data?['items'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();
  }

  Future<Map<String, dynamic>> studentAction(Map<String, dynamic> body) async {
    final r = await _dio.post<Map<String, dynamic>>('/api/v1/headmaster/students/action', data: body);
    return r.data ?? {};
  }

  Future<Map<String, dynamic>> loadAcademics() async {
    final r = await _dio.get<Map<String, dynamic>>('/api/v1/headmaster/academics');
    return r.data ?? {};
  }

  Future<Map<String, dynamic>> loadStaff() async {
    final r = await _dio.get<Map<String, dynamic>>('/api/v1/headmaster/staff');
    return r.data ?? {};
  }

  Future<Map<String, dynamic>> loadDiscipline() async {
    final r = await _dio.get<Map<String, dynamic>>('/api/v1/headmaster/discipline');
    return r.data ?? {};
  }

  Future<Map<String, dynamic>> decideExpulsion(
    String expulsionId, {
    required bool approve,
    String? notes,
  }) async {
    final r = await _dio.post<Map<String, dynamic>>(
      '/api/v1/headmaster/discipline/expulsions/$expulsionId/decide',
      data: {
        'approve': approve,
        if (notes != null && notes.trim().isNotEmpty) 'notes': notes.trim(),
      },
    );
    return r.data ?? {};
  }

  Future<Map<String, dynamic>> sendCommunication(Map<String, dynamic> body) async {
    final r = await _dio.post<Map<String, dynamic>>('/api/v1/headmaster/communications', data: body);
    return r.data ?? {};
  }

  Future<Map<String, dynamic>> loadHostel() async {
    final r = await _dio.get<Map<String, dynamic>>('/api/v1/headmaster/hostel');
    return r.data ?? {};
  }

  Future<Map<String, dynamic>> loadSecurity() async {
    final r = await _dio.get<Map<String, dynamic>>('/api/v1/headmaster/security');
    return r.data ?? {};
  }

  Future<Map<String, dynamic>> loadHealth() async {
    final r = await _dio.get<Map<String, dynamic>>('/api/v1/headmaster/health');
    return r.data ?? {};
  }

  Future<Map<String, dynamic>> loadTransport() async {
    final r = await _dio.get<Map<String, dynamic>>('/api/v1/headmaster/transport');
    return r.data ?? {};
  }

  Future<Map<String, dynamic>> loadKitchen() async {
    final r = await _dio.get<Map<String, dynamic>>('/api/v1/headmaster/kitchen');
    return r.data ?? {};
  }

  Future<List<Map<String, dynamic>>> listApprovals() async => _items('/api/v1/headmaster/approvals');

  Future<List<Map<String, dynamic>>> listPendingReportCards() async => _items('/api/v1/headmaster/report-cards/pending');

  Future<List<Map<String, dynamic>>> approveAllReportCards({String? className, String? term}) async {
    final r = await _dio.post<Map<String, dynamic>>(
      '/api/v1/headmaster/report-cards/approve-all',
      data: {
        if (className != null && className.isNotEmpty) 'className': className,
        if (term != null && term.isNotEmpty) 'term': term,
      },
    );
    return (r.data?['items'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();
  }

  Future<Map<String, dynamic>> decideApproval(Map<String, dynamic> body) async {
    final r = await _dio.post<Map<String, dynamic>>('/api/v1/headmaster/approvals/decide', data: body);
    return r.data ?? {};
  }

  Future<Map<String, dynamic>> loadReports() async {
    final r = await _dio.get<Map<String, dynamic>>('/api/v1/headmaster/reports');
    return r.data ?? {};
  }

  Future<Map<String, dynamic>> exportReport({required String reportType, required String format}) async {
    final r = await _dio.get<Map<String, dynamic>>(
      '/api/v1/headmaster/reports/export',
      queryParameters: {'type': reportType, 'format': format},
    );
    return r.data ?? {};
  }

  Future<List<Map<String, dynamic>>> listAuditLogs() async => _items('/api/v1/headmaster/audit-logs');

  Future<List<Map<String, dynamic>>> _items(String path) async {
    final r = await _dio.get<Map<String, dynamic>>(path);
    return (r.data?['items'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();
  }
}

final headmasterRepositoryProvider = Provider<HeadmasterRepository>(
  (ref) => HeadmasterRepository(ref.watch(dioProvider)),
);
