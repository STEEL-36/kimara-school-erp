import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/services/network/dio_provider.dart';

class DriverRepository {
  const DriverRepository(this._dio);
  final Dio _dio;

  Future<Map<String, dynamic>> loadDashboard() async {
    final r = await _dio.get<Map<String, dynamic>>('/api/v1/driver/dashboard');
    return r.data ?? {};
  }

  Future<Map<String, dynamic>> loadVehicle() async {
    final r = await _dio.get<Map<String, dynamic>>('/api/v1/driver/vehicle');
    return r.data ?? {};
  }

  Future<Map<String, dynamic>> loadRoute() async {
    final r = await _dio.get<Map<String, dynamic>>('/api/v1/driver/route');
    return r.data ?? {};
  }

  Future<List<Map<String, dynamic>>> listPassengers() async => _items('/api/v1/driver/passengers');
  Future<List<Map<String, dynamic>>> listInspections() async => _items('/api/v1/driver/inspections');
  Future<Map<String, dynamic>?> loadActiveTrip() async {
    final r = await _dio.get<Map<String, dynamic>>('/api/v1/driver/trips/active');
    return r.data?['trip'] as Map<String, dynamic>?;
  }

  Future<List<Map<String, dynamic>>> listTrips() async => _items('/api/v1/driver/trips');
  Future<List<Map<String, dynamic>>> listFuel() async => _items('/api/v1/driver/fuel');
  Future<List<Map<String, dynamic>>> listIncidents() async => _items('/api/v1/driver/incidents');
  Future<List<Map<String, dynamic>>> listMaintenance() async => _items('/api/v1/driver/maintenance');
  Future<List<Map<String, dynamic>>> listNotifications() async => _items('/api/v1/driver/notifications');
  Future<Map<String, dynamic>> loadReports() async {
    final r = await _dio.get<Map<String, dynamic>>('/api/v1/driver/reports');
    return r.data ?? {};
  }

  Future<void> submitInspection(Map<String, dynamic> body) async {
    await _dio.post('/api/v1/driver/inspections', data: body);
  }

  Future<void> startTrip(Map<String, dynamic> body) async {
    await _dio.post('/api/v1/driver/trips/start', data: body);
  }

  Future<void> endTrip(Map<String, dynamic> body) async {
    await _dio.post('/api/v1/driver/trips/end', data: body);
  }

  Future<void> markAttendance(Map<String, dynamic> body) async {
    await _dio.post('/api/v1/driver/trips/attendance', data: body);
  }

  Future<void> submitFuel(Map<String, dynamic> body) async {
    await _dio.post('/api/v1/driver/fuel', data: body);
  }

  Future<void> submitIncident(Map<String, dynamic> body) async {
    await _dio.post('/api/v1/driver/incidents', data: body);
  }

  Future<void> submitMaintenance(Map<String, dynamic> body) async {
    await _dio.post('/api/v1/driver/maintenance', data: body);
  }

  Future<List<Map<String, dynamic>>> _items(String path) async {
    final r = await _dio.get<Map<String, dynamic>>(path);
    return (r.data?['items'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();
  }
}

final driverRepositoryProvider = Provider<DriverRepository>((ref) => DriverRepository(ref.watch(dioProvider)));
