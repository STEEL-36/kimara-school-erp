import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/services/network/dio_provider.dart';

class DisciplineOfficerRepository {
  const DisciplineOfficerRepository(this._dio);
  final Dio _dio;

  Future<Map<String, dynamic>> loadDashboard() async {
    final r = await _dio.get<Map<String, dynamic>>('/api/v1/discipline-officer/dashboard');
    return r.data ?? {};
  }

  Future<List<Map<String, dynamic>>> listCases() async => _items('/api/v1/discipline-officer/cases');
  Future<Map<String, dynamic>> createCase(Map<String, dynamic> body) async {
    final r = await _dio.post<Map<String, dynamic>>('/api/v1/discipline-officer/cases', data: body);
    return r.data ?? {};
  }

  Future<Map<String, dynamic>> updateCaseStatus(Map<String, dynamic> body) async {
    final r = await _dio.post<Map<String, dynamic>>('/api/v1/discipline-officer/cases/status', data: body);
    return r.data ?? {};
  }

  Future<Map<String, dynamic>> addInvestigationNote(Map<String, dynamic> body) async {
    final r = await _dio.post<Map<String, dynamic>>('/api/v1/discipline-officer/cases/investigation', data: body);
    return r.data ?? {};
  }

  Future<Map<String, dynamic>> loadStudentBehavior(String studentId) async {
    final r = await _dio.get<Map<String, dynamic>>('/api/v1/discipline-officer/students/$studentId/behavior');
    return r.data ?? {};
  }

  Future<List<Map<String, dynamic>>> listWarnings() async => _items('/api/v1/discipline-officer/warnings');
  Future<void> issueWarning(Map<String, dynamic> body) async => _dio.post('/api/v1/discipline-officer/warnings', data: body);

  Future<List<Map<String, dynamic>>> listSuspensions() async => _items('/api/v1/discipline-officer/suspensions');
  Future<void> createSuspension(Map<String, dynamic> body) async => _dio.post('/api/v1/discipline-officer/suspensions', data: body);

  Future<List<Map<String, dynamic>>> listExpulsions() async => _items('/api/v1/discipline-officer/expulsions');
  Future<void> recommendExpulsion(Map<String, dynamic> body) async => _dio.post('/api/v1/discipline-officer/expulsions', data: body);

  Future<List<Map<String, dynamic>>> listReferrals() async => _items('/api/v1/discipline-officer/referrals');
  Future<void> createReferral(Map<String, dynamic> body) async => _dio.post('/api/v1/discipline-officer/referrals', data: body);

  Future<List<Map<String, dynamic>>> listCommunications() async => _items('/api/v1/discipline-officer/communications');
  Future<void> sendCommunication(Map<String, dynamic> body) async => _dio.post('/api/v1/discipline-officer/communications', data: body);

  Future<List<Map<String, dynamic>>> listPositiveConduct() async => _items('/api/v1/discipline-officer/positive-conduct');
  Future<void> recordPositiveConduct(Map<String, dynamic> body) async => _dio.post('/api/v1/discipline-officer/positive-conduct', data: body);

  Future<List<Map<String, dynamic>>> listRules() async => _items('/api/v1/discipline-officer/rules');

  Future<Map<String, dynamic>> loadReports() async {
    final r = await _dio.get<Map<String, dynamic>>('/api/v1/discipline-officer/reports');
    return r.data ?? {};
  }

  Future<List<Map<String, dynamic>>> _items(String path) async {
    final r = await _dio.get<Map<String, dynamic>>(path);
    return (r.data?['items'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();
  }
}

final disciplineOfficerRepositoryProvider = Provider<DisciplineOfficerRepository>((ref) => DisciplineOfficerRepository(ref.watch(dioProvider)));
