import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/services/network/dio_provider.dart';

class BoardingGuardianRepository {
  const BoardingGuardianRepository(this._dio);
  final Dio _dio;

  Future<Map<String, dynamic>> loadDashboard() async {
    final r = await _dio.get<Map<String, dynamic>>('/api/v1/boarding-guardian/dashboard');
    return r.data ?? {};
  }

  Future<List<Map<String, dynamic>>> listStudents() async => _items('/api/v1/boarding-guardian/students');
  Future<List<Map<String, dynamic>>> listAttendance({String? session}) async {
    final r = await _dio.get<Map<String, dynamic>>('/api/v1/boarding-guardian/attendance', queryParameters: session == null ? null : {'session': session});
    return (r.data?['items'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();
  }

  Future<List<Map<String, dynamic>>> listWelfare() async => _items('/api/v1/boarding-guardian/welfare');
  Future<List<Map<String, dynamic>>> listHealth() async => _items('/api/v1/boarding-guardian/health');
  Future<List<Map<String, dynamic>>> listDiscipline() async => _items('/api/v1/boarding-guardian/discipline');
  Future<List<Map<String, dynamic>>> listInspections() async => _items('/api/v1/boarding-guardian/inspections');
  Future<List<Map<String, dynamic>>> listLeave() async => _items('/api/v1/boarding-guardian/leave');
  Future<List<Map<String, dynamic>>> listVisitors() async => _items('/api/v1/boarding-guardian/visitors');
  Future<List<Map<String, dynamic>>> listMaintenance() async => _items('/api/v1/boarding-guardian/maintenance');
  Future<Map<String, dynamic>> loadReports() async {
    final r = await _dio.get<Map<String, dynamic>>('/api/v1/boarding-guardian/reports');
    return r.data ?? {};
  }

  Future<void> recordAttendance(Map<String, dynamic> body) async => _dio.post('/api/v1/boarding-guardian/attendance', data: body);
  Future<Map<String, dynamic>> recordAttendanceBatch(Map<String, dynamic> body) async {
    final r = await _dio.post<Map<String, dynamic>>('/api/v1/boarding-guardian/attendance/batch', data: body);
    return r.data ?? {};
  }
  Future<void> saveWelfare(Map<String, dynamic> body) async => _dio.post('/api/v1/boarding-guardian/welfare', data: body);
  Future<void> saveHealth(Map<String, dynamic> body) async => _dio.post('/api/v1/boarding-guardian/health', data: body);
  Future<void> saveDiscipline(Map<String, dynamic> body) async => _dio.post('/api/v1/boarding-guardian/discipline', data: body);
  Future<void> saveInspection(Map<String, dynamic> body) async => _dio.post('/api/v1/boarding-guardian/inspections', data: body);
  Future<void> verifyLeave(Map<String, dynamic> body) async => _dio.post('/api/v1/boarding-guardian/leave/verify', data: body);
  Future<void> saveVisitor(Map<String, dynamic> body) async => _dio.post('/api/v1/boarding-guardian/visitors', data: body);
  Future<void> saveMaintenance(Map<String, dynamic> body) async => _dio.post('/api/v1/boarding-guardian/maintenance', data: body);

  Future<List<Map<String, dynamic>>> _items(String path) async {
    final r = await _dio.get<Map<String, dynamic>>(path);
    return (r.data?['items'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();
  }
}

final boardingGuardianRepositoryProvider = Provider<BoardingGuardianRepository>((ref) => BoardingGuardianRepository(ref.watch(dioProvider)));
