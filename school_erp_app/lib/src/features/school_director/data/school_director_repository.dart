import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/features/school_director/providers/selected_school_provider.dart';
import 'package:school_erp_app/src/services/network/dio_provider.dart';

class SchoolDirectorRepository {
  const SchoolDirectorRepository(this._dio);
  final Dio _dio;

  Future<List<Map<String, dynamic>>> listSchools() async {
    final r = await _dio.get<Map<String, dynamic>>('/api/v1/school-director/schools');
    return (r.data?['items'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();
  }

  Future<Map<String, dynamic>> loadDashboard() async {
    final r = await _dio.get<Map<String, dynamic>>('/api/v1/school-director/dashboard');
    return r.data ?? {};
  }

  Future<Map<String, dynamic>> loadAnalytics() async {
    final r = await _dio.get<Map<String, dynamic>>('/api/v1/school-director/analytics');
    return r.data ?? {};
  }

  Future<Map<String, dynamic>> loadDepartments() async {
    final r = await _dio.get<Map<String, dynamic>>('/api/v1/school-director/departments');
    return r.data ?? {};
  }

  Future<List<Map<String, dynamic>>> listApprovals() async => _items('/api/v1/school-director/approvals');

  Future<Map<String, dynamic>> decideApproval(Map<String, dynamic> body) async {
    final r = await _dio.post<Map<String, dynamic>>('/api/v1/school-director/approvals/decide', data: body);
    return r.data ?? {};
  }

  Future<List<Map<String, dynamic>>> listStrategicGoals() async => _items('/api/v1/school-director/strategic-goals');

  Future<Map<String, dynamic>> createStrategicGoal(Map<String, dynamic> body) async {
    final r = await _dio.post<Map<String, dynamic>>('/api/v1/school-director/strategic-goals', data: body);
    return r.data ?? {};
  }

  Future<List<Map<String, dynamic>>> listRisks() async => _items('/api/v1/school-director/risks');

  Future<List<Map<String, dynamic>>> listCompliance() async => _items('/api/v1/school-director/compliance');

  Future<Map<String, dynamic>> loadAdmissions() async {
    final r = await _dio.get<Map<String, dynamic>>('/api/v1/school-director/admissions');
    return r.data ?? {};
  }

  Future<List<Map<String, dynamic>>> listAuditLogs() async => _items('/api/v1/school-director/audit-logs');

  Future<Map<String, dynamic>> sendCommunication(Map<String, dynamic> body) async {
    final r = await _dio.post<Map<String, dynamic>>('/api/v1/school-director/communications', data: body);
    return r.data ?? {};
  }

  Future<Map<String, dynamic>> loadReports() async {
    final r = await _dio.get<Map<String, dynamic>>('/api/v1/school-director/reports');
    return r.data ?? {};
  }

  Future<Map<String, dynamic>> exportReport({required String reportType, required String format}) async {
    final r = await _dio.get<Map<String, dynamic>>(
      '/api/v1/school-director/reports/export',
      queryParameters: {'type': reportType, 'format': format},
    );
    return r.data ?? {};
  }

  Future<List<Map<String, dynamic>>> _items(String path) async {
    final r = await _dio.get<Map<String, dynamic>>(path);
    return (r.data?['items'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();
  }
}

final schoolDirectorRepositoryProvider = Provider<SchoolDirectorRepository>((ref) {
  ref.watch(selectedSchoolIdProvider);
  return SchoolDirectorRepository(ref.watch(dioProvider));
});
