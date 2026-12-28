import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/services/network/dio_provider.dart';

class SecurityGuardRepository {
  const SecurityGuardRepository(this._dio);
  final Dio _dio;

  Future<Map<String, dynamic>> loadDashboard() async {
    final r = await _dio.get<Map<String, dynamic>>('/api/v1/security-guard/dashboard');
    return r.data ?? {};
  }

  Future<Map<String, dynamic>> loadDuty() async {
    final r = await _dio.get<Map<String, dynamic>>('/api/v1/security-guard/duty');
    return r.data ?? {};
  }

  Future<List<Map<String, dynamic>>> listVisitors() async => _items('/api/v1/security-guard/visitors');
  Future<List<Map<String, dynamic>>> listStudentExits() async => _items('/api/v1/security-guard/student-exits');
  Future<List<Map<String, dynamic>>> listVehicles() async => _items('/api/v1/security-guard/vehicles');
  Future<List<Map<String, dynamic>>> listPatrols() async => _items('/api/v1/security-guard/patrols');
  Future<List<Map<String, dynamic>>> listIncidents() async => _items('/api/v1/security-guard/incidents');
  Future<List<Map<String, dynamic>>> listEmergencies() async => _items('/api/v1/security-guard/emergencies');
  Future<List<Map<String, dynamic>>> listMissingStudents() async => _items('/api/v1/security-guard/missing-students');
  Future<List<Map<String, dynamic>>> listLostFound() async => _items('/api/v1/security-guard/lost-found');
  Future<List<Map<String, dynamic>>> listEquipment() async => _items('/api/v1/security-guard/equipment');
  Future<List<Map<String, dynamic>>> listCommunications() async => _items('/api/v1/security-guard/communications');

  Future<Map<String, dynamic>> loadReports() async {
    final r = await _dio.get<Map<String, dynamic>>('/api/v1/security-guard/reports');
    return r.data ?? {};
  }

  Future<void> registerVisitor(Map<String, dynamic> body) async {
    await _dio.post('/api/v1/security-guard/visitors', data: body);
  }

  Future<void> exitVisitor(Map<String, dynamic> body) async {
    await _dio.post('/api/v1/security-guard/visitors/exit', data: body);
  }

  Future<void> recordStudentExit(Map<String, dynamic> body) async {
    await _dio.post('/api/v1/security-guard/student-exits', data: body);
  }

  Future<void> recordStudentReturn(Map<String, dynamic> body) async {
    await _dio.post('/api/v1/security-guard/student-exits/return', data: body);
  }

  Future<void> recordVehicleEntry(Map<String, dynamic> body) async {
    await _dio.post('/api/v1/security-guard/vehicles', data: body);
  }

  Future<void> recordVehicleExit(Map<String, dynamic> body) async {
    await _dio.post('/api/v1/security-guard/vehicles/exit', data: body);
  }

  Future<void> recordPatrol(Map<String, dynamic> body) async {
    await _dio.post('/api/v1/security-guard/patrols', data: body);
  }

  Future<void> reportIncident(Map<String, dynamic> body) async {
    await _dio.post('/api/v1/security-guard/incidents', data: body);
  }

  Future<void> respondEmergency(Map<String, dynamic> body) async {
    await _dio.post('/api/v1/security-guard/emergencies', data: body);
  }

  Future<void> recordLostFound(Map<String, dynamic> body) async {
    await _dio.post('/api/v1/security-guard/lost-found', data: body);
  }

  Future<void> returnLostFound(Map<String, dynamic> body) async {
    await _dio.post('/api/v1/security-guard/lost-found/return', data: body);
  }

  Future<void> reportEquipmentIssue(Map<String, dynamic> body) async {
    await _dio.post('/api/v1/security-guard/equipment/report', data: body);
  }

  Future<void> sendAlert(Map<String, dynamic> body) async {
    await _dio.post('/api/v1/security-guard/communications', data: body);
  }

  Future<List<Map<String, dynamic>>> _items(String path) async {
    final r = await _dio.get<Map<String, dynamic>>(path);
    return (r.data?['items'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();
  }
}

final securityGuardRepositoryProvider = Provider<SecurityGuardRepository>(
  (ref) => SecurityGuardRepository(ref.watch(dioProvider)),
);
