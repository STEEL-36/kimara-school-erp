import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/services/network/dio_provider.dart';

class ParentRepository {
  const ParentRepository(this._dio);
  final Dio _dio;

  Future<Map<String, dynamic>> loadDashboard({String? studentId}) async {
    final r = await _dio.get<Map<String, dynamic>>(
      '/api/v1/parent/dashboard',
      queryParameters: studentId == null ? null : {'studentId': studentId},
    );
    return r.data ?? {};
  }

  Future<List<Map<String, dynamic>>> listChildren() async => _items('/api/v1/parent/children');

  Future<Map<String, dynamic>> loadProfile(String studentId) async {
    final r = await _dio.get<Map<String, dynamic>>('/api/v1/parent/children/$studentId');
    return r.data ?? {};
  }

  Future<Map<String, dynamic>> loadAttendance(String studentId) async {
    final r = await _dio.get<Map<String, dynamic>>('/api/v1/parent/children/$studentId/attendance');
    return r.data ?? {};
  }

  Future<Map<String, dynamic>> loadAcademics(String studentId) async {
    final r = await _dio.get<Map<String, dynamic>>('/api/v1/parent/children/$studentId/academics');
    return r.data ?? {};
  }

  Future<List<Map<String, dynamic>>> loadNectaResults(String studentId) async {
    try {
      final r = await _dio.get<Map<String, dynamic>>(
        '/api/v1/academics/necta/student-results',
        queryParameters: {'studentId': studentId},
      );
      return (r.data?['items'] as List<dynamic>? ?? []).whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList();
    } catch (_) {
      return const [];
    }
  }

  Future<Map<String, dynamic>> exportReportCard({
    required String studentId,
    required String reportCardId,
    String format = 'pdf',
  }) async {
    final r = await _dio.get<Map<String, dynamic>>(
      '/api/v1/parent/children/$studentId/report-cards/$reportCardId/export',
      queryParameters: {'format': format},
    );
    return r.data ?? {};
  }

  Future<Map<String, dynamic>> loadFees(String studentId) async {
    final r = await _dio.get<Map<String, dynamic>>('/api/v1/parent/children/$studentId/fees');
    return r.data ?? {};
  }

  Future<Map<String, dynamic>> loadHealth(String studentId) async {
    final r = await _dio.get<Map<String, dynamic>>('/api/v1/parent/children/$studentId/health');
    return r.data ?? {};
  }

  Future<Map<String, dynamic>> loadDiscipline(String studentId) async {
    final r = await _dio.get<Map<String, dynamic>>('/api/v1/parent/children/$studentId/discipline');
    return r.data ?? {};
  }

  Future<Map<String, dynamic>> loadTransport(String studentId) async {
    final r = await _dio.get<Map<String, dynamic>>('/api/v1/parent/children/$studentId/transport');
    return r.data ?? {};
  }

  Future<Map<String, dynamic>> loadChildTimetable(String studentId) async {
    final r = await _dio.get<Map<String, dynamic>>('/api/v1/parent/children/$studentId/timetable');
    return r.data ?? {};
  }

  Future<List<Map<String, dynamic>>> listAnnouncements() async => _items('/api/v1/parent/announcements');

  Future<List<Map<String, dynamic>>> listMessages() async => _items('/api/v1/parent/messages');

  Future<List<Map<String, dynamic>>> listEvents() async => _items('/api/v1/parent/events');

  Future<void> sendMessage(Map<String, dynamic> body) async => _dio.post('/api/v1/parent/messages', data: body);

  Future<Map<String, dynamic>> requestContactUpdate(Map<String, dynamic> body) async {
    final r = await _dio.post<Map<String, dynamic>>('/api/v1/parent/contact-update', data: body);
    return r.data ?? {};
  }

  Future<Map<String, dynamic>> requestMeeting(Map<String, dynamic> body) async {
    final r = await _dio.post<Map<String, dynamic>>('/api/v1/parent/meeting-requests', data: body);
    return r.data ?? {};
  }

  Future<Map<String, dynamic>> createLeave(Map<String, dynamic> body) async {
    final r = await _dio.post<Map<String, dynamic>>('/api/v1/student-leave', data: body);
    return r.data ?? {};
  }

  Future<List<Map<String, dynamic>>> listLeaveRequests() async {
    final r = await _dio.get<Map<String, dynamic>>('/api/v1/student-leave/pending');
    return (r.data?['items'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();
  }

  Future<Map<String, dynamic>> getLeave(String leaveId) async {
    final r = await _dio.get<Map<String, dynamic>>('/api/v1/student-leave/$leaveId');
    return r.data ?? {};
  }

  Future<List<Map<String, dynamic>>> _items(String path) async {
    final r = await _dio.get<Map<String, dynamic>>(path);
    return (r.data?['items'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();
  }
}

final parentRepositoryProvider = Provider<ParentRepository>((ref) => ParentRepository(ref.watch(dioProvider)));
