import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/services/network/dio_provider.dart';

class HeadDriverRepository {
  const HeadDriverRepository(this._dio);
  final Dio _dio;

  Future<Map<String, dynamic>> loadDashboard() async {
    final r = await _dio.get<Map<String, dynamic>>('/api/v1/head-driver/dashboard');
    return r.data ?? {};
  }

  Future<List<Map<String, dynamic>>> listVehicles() async => _items('/api/v1/head-driver/vehicles');
  Future<List<Map<String, dynamic>>> listMaintenance() async => _items('/api/v1/head-driver/maintenance');
  Future<List<Map<String, dynamic>>> listDrivers() async => _items('/api/v1/head-driver/drivers');
  Future<List<Map<String, dynamic>>> listRoutes() async => _items('/api/v1/head-driver/routes');
  Future<List<Map<String, dynamic>>> listStudents() async => _items('/api/v1/head-driver/students');
  Future<List<Map<String, dynamic>>> listTrips() async => _items('/api/v1/head-driver/trips');
  Future<List<Map<String, dynamic>>> listFuel() async => _items('/api/v1/head-driver/fuel');
  Future<List<Map<String, dynamic>>> listIncidents() async => _items('/api/v1/head-driver/incidents');
  Future<Map<String, dynamic>> loadCompliance() async {
    final r = await _dio.get<Map<String, dynamic>>('/api/v1/head-driver/compliance');
    return r.data ?? {};
  }

  Future<Map<String, dynamic>> loadReports() async {
    final r = await _dio.get<Map<String, dynamic>>('/api/v1/head-driver/reports');
    return r.data ?? {};
  }

  Future<void> sendNotice(Map<String, dynamic> body) async {
    await _dio.post('/api/v1/head-driver/notices', data: body);
  }

  Future<void> recordFuel(Map<String, dynamic> body) async {
    await _dio.post('/api/v1/head-driver/fuel', data: body);
  }

  Future<void> recordIncident(Map<String, dynamic> body) async {
    await _dio.post('/api/v1/head-driver/incidents', data: body);
  }

  Future<void> createMaintenance(Map<String, dynamic> body) async {
    await _dio.post('/api/v1/head-driver/maintenance', data: body);
  }

  Future<void> assignDriver(Map<String, dynamic> body) async {
    await _dio.post('/api/v1/head-driver/drivers/assign', data: body);
  }

  Future<void> assignStudent(Map<String, dynamic> body) async {
    await _dio.post('/api/v1/head-driver/students', data: body);
  }

  Future<void> saveTrip(Map<String, dynamic> body) async {
    await _dio.post('/api/v1/head-driver/trips', data: body);
  }

  Future<List<Map<String, dynamic>>> _items(String path) async {
    final r = await _dio.get<Map<String, dynamic>>(path);
    return (r.data?['items'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();
  }
}

final headDriverRepositoryProvider = Provider<HeadDriverRepository>((ref) => HeadDriverRepository(ref.watch(dioProvider)));
