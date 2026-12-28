import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/services/network/dio_provider.dart';

class HeadSecurityRepository {
  const HeadSecurityRepository(this._dio);
  final Dio _dio;

  Future<Map<String, dynamic>> loadDashboard() async {
    final r = await _dio.get<Map<String, dynamic>>('/api/v1/head-security/dashboard');
    return r.data ?? {};
  }

  Future<List<Map<String, dynamic>>> listStaff() async => _items('/api/v1/head-security/staff');
  Future<void> assignStaff(Map<String, dynamic> body) async => _dio.post('/api/v1/head-security/staff', data: body);

  Future<List<Map<String, dynamic>>> listRosters() async => _items('/api/v1/head-security/rosters');
  Future<void> createRoster(Map<String, dynamic> body) async => _dio.post('/api/v1/head-security/rosters', data: body);

  Future<List<Map<String, dynamic>>> listAccessLogs() async => _items('/api/v1/head-security/access-logs');
  Future<void> recordAccessLog(Map<String, dynamic> body) async => _dio.post('/api/v1/head-security/access-logs', data: body);

  Future<List<Map<String, dynamic>>> listVisitors() async => _items('/api/v1/head-security/visitors');
  Future<void> registerVisitor(Map<String, dynamic> body) async => _dio.post('/api/v1/head-security/visitors', data: body);
  Future<void> approveVisitor(Map<String, dynamic> body) async => _dio.post('/api/v1/head-security/visitors/approve', data: body);
  Future<void> exitVisitor(Map<String, dynamic> body) async => _dio.post('/api/v1/head-security/visitors/exit', data: body);

  Future<List<Map<String, dynamic>>> listVehicles() async => _items('/api/v1/head-security/vehicles');
  Future<void> recordVehicle(Map<String, dynamic> body) async => _dio.post('/api/v1/head-security/vehicles', data: body);

  Future<List<Map<String, dynamic>>> listIncidents() async => _items('/api/v1/head-security/incidents');
  Future<void> createIncident(Map<String, dynamic> body) async => _dio.post('/api/v1/head-security/incidents', data: body);
  Future<void> updateIncidentStatus(Map<String, dynamic> body) async => _dio.post('/api/v1/head-security/incidents/status', data: body);
  Future<void> addInvestigationNote(Map<String, dynamic> body) async => _dio.post('/api/v1/head-security/incidents/investigation-notes', data: body);

  Future<List<Map<String, dynamic>>> listEmergencies() async => _items('/api/v1/head-security/emergencies');
  Future<void> recordEmergency(Map<String, dynamic> body) async => _dio.post('/api/v1/head-security/emergencies', data: body);

  Future<List<Map<String, dynamic>>> listDrills() async => _items('/api/v1/head-security/drills');
  Future<void> recordDrill(Map<String, dynamic> body) async => _dio.post('/api/v1/head-security/drills', data: body);

  Future<List<Map<String, dynamic>>> listCctv() async => _items('/api/v1/head-security/cctv');
  Future<List<Map<String, dynamic>>> listPatrols() async => _items('/api/v1/head-security/patrols');
  Future<void> recordPatrol(Map<String, dynamic> body) async => _dio.post('/api/v1/head-security/patrols', data: body);

  Future<List<Map<String, dynamic>>> listLostFound() async => _items('/api/v1/head-security/lost-found');
  Future<void> recordLostFound(Map<String, dynamic> body) async => _dio.post('/api/v1/head-security/lost-found', data: body);

  Future<List<Map<String, dynamic>>> listEquipment() async => _items('/api/v1/head-security/equipment');

  Future<List<Map<String, dynamic>>> listCommunications() async => _items('/api/v1/head-security/communications');
  Future<void> sendCommunication(Map<String, dynamic> body) async => _dio.post('/api/v1/head-security/communications', data: body);

  Future<Map<String, dynamic>> loadReports() async {
    final r = await _dio.get<Map<String, dynamic>>('/api/v1/head-security/reports');
    return r.data ?? {};
  }

  Future<List<Map<String, dynamic>>> _items(String path) async {
    final r = await _dio.get<Map<String, dynamic>>(path);
    return (r.data?['items'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();
  }
}

final headSecurityRepositoryProvider = Provider<HeadSecurityRepository>((ref) => HeadSecurityRepository(ref.watch(dioProvider)));
