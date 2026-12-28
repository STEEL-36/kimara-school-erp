import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/services/network/dio_provider.dart';

class HeadBoardingRepository {
  const HeadBoardingRepository(this._dio);
  final Dio _dio;

  Future<Map<String, dynamic>> loadDashboard() async {
    final r = await _dio.get<Map<String, dynamic>>('/api/v1/head-boarding/dashboard');
    return r.data ?? {};
  }

  Future<List<Map<String, dynamic>>> listHostels() async => _items('/api/v1/head-boarding/hostels');
  Future<List<Map<String, dynamic>>> listRooms({String? hostelId}) async {
    final r = await _dio.get<Map<String, dynamic>>('/api/v1/head-boarding/rooms', queryParameters: hostelId == null ? null : {'hostelId': hostelId});
    return (r.data?['items'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();
  }

  Future<List<Map<String, dynamic>>> listAllocations() async => _items('/api/v1/head-boarding/allocations');
  Future<List<Map<String, dynamic>>> listTransfers() async => _items('/api/v1/head-boarding/transfers');
  Future<List<Map<String, dynamic>>> listStudents() async => _items('/api/v1/head-boarding/students');
  Future<List<Map<String, dynamic>>> listCheckInOut() async => _items('/api/v1/head-boarding/check-in-out');
  Future<List<Map<String, dynamic>>> listAttendance({String? date, String? session}) async {
    final r = await _dio.get<Map<String, dynamic>>('/api/v1/head-boarding/attendance', queryParameters: {
      if (date != null) 'date': date,
      if (session != null) 'session': session,
    });
    return (r.data?['items'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();
  }

  Future<List<Map<String, dynamic>>> listLeave() async => _items('/api/v1/head-boarding/leave');
  Future<List<Map<String, dynamic>>> listWelfare() async => _items('/api/v1/head-boarding/welfare');
  Future<List<Map<String, dynamic>>> listSupportCases() async => _items('/api/v1/head-boarding/support-cases');
  Future<List<Map<String, dynamic>>> listSickBay() async => _items('/api/v1/head-boarding/sick-bay');
  Future<List<Map<String, dynamic>>> listDiscipline() async => _items('/api/v1/head-boarding/discipline');
  Future<List<Map<String, dynamic>>> listVisitors() async => _items('/api/v1/head-boarding/visitors');
  Future<List<Map<String, dynamic>>> listMaintenance() async => _items('/api/v1/head-boarding/maintenance');
  Future<List<Map<String, dynamic>>> listLostFound() async => _items('/api/v1/head-boarding/lost-found');
  Future<Map<String, dynamic>> loadReports() async {
    final r = await _dio.get<Map<String, dynamic>>('/api/v1/head-boarding/reports');
    return r.data ?? {};
  }

  Future<void> assignBed(Map<String, dynamic> body) async => _dio.post('/api/v1/head-boarding/allocations', data: body);
  Future<void> transferRoom(Map<String, dynamic> body) async => _dio.post('/api/v1/head-boarding/transfers', data: body);
  Future<void> saveCheckInOut(Map<String, dynamic> body) async => _dio.post('/api/v1/head-boarding/check-in-out', data: body);
  Future<void> recordAttendance(Map<String, dynamic> body) async => _dio.post('/api/v1/head-boarding/attendance', data: body);
  Future<void> recordAttendanceBatch(Map<String, dynamic> body) async =>
      _dio.post('/api/v1/head-boarding/attendance/batch', data: body);
  Future<void> reviewLeave(Map<String, dynamic> body) async => _dio.post('/api/v1/head-boarding/leave/review', data: body);
  Future<void> saveWelfare(Map<String, dynamic> body) async => _dio.post('/api/v1/head-boarding/welfare', data: body);
  Future<void> saveSupportCase(Map<String, dynamic> body) async => _dio.post('/api/v1/head-boarding/support-cases', data: body);
  Future<void> saveSickBay(Map<String, dynamic> body) async => _dio.post('/api/v1/head-boarding/sick-bay', data: body);
  Future<void> saveDiscipline(Map<String, dynamic> body) async => _dio.post('/api/v1/head-boarding/discipline', data: body);
  Future<void> saveVisitor(Map<String, dynamic> body) async => _dio.post('/api/v1/head-boarding/visitors', data: body);
  Future<void> approveVisitor(Map<String, dynamic> body) async => _dio.post('/api/v1/head-boarding/visitors/approve', data: body);
  Future<void> saveMaintenance(Map<String, dynamic> body) async => _dio.post('/api/v1/head-boarding/maintenance', data: body);
  Future<void> saveLostFound(Map<String, dynamic> body) async => _dio.post('/api/v1/head-boarding/lost-found', data: body);
  Future<void> sendNotice(Map<String, dynamic> body) async => _dio.post('/api/v1/head-boarding/notices', data: body);

  Future<List<Map<String, dynamic>>> _items(String path) async {
    final r = await _dio.get<Map<String, dynamic>>(path);
    return (r.data?['items'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();
  }
}

final headBoardingRepositoryProvider = Provider<HeadBoardingRepository>((ref) => HeadBoardingRepository(ref.watch(dioProvider)));
