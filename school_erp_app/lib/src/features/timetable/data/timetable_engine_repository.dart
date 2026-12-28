import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/services/network/dio_provider.dart';

class TimetableEngineRepository {
  const TimetableEngineRepository(this._dio);
  final Dio _dio;

  Future<Map<String, dynamic>> dashboard() async {
    final r = await _dio.get<Map<String, dynamic>>('/api/v1/timetables/dashboard');
    return r.data ?? {};
  }

  Future<List<Map<String, dynamic>>> listTimetables({String? status}) async {
    final r = await _dio.get<Map<String, dynamic>>(
      '/api/v1/timetables',
      queryParameters: status != null ? {'status': status} : null,
    );
    return (r.data?['items'] as List? ?? []).cast<Map<String, dynamic>>();
  }

  Future<Map<String, dynamic>> getTimetable(String id) async {
    final r = await _dio.get<Map<String, dynamic>>('/api/v1/timetables/$id');
    return r.data ?? {};
  }

  Future<Map<String, dynamic>> createTimetable(Map<String, dynamic> body) async {
    final r = await _dio.post<Map<String, dynamic>>('/api/v1/timetables', data: body);
    return r.data ?? {};
  }

  Future<Map<String, dynamic>> saveEntry(String timetableId, Map<String, dynamic> body) async {
    final r = await _dio.post<Map<String, dynamic>>('/api/v1/timetables/$timetableId/entries', data: body);
    return r.data ?? {};
  }

  Future<List<Map<String, dynamic>>> detectClashes(String timetableId) async {
    final r = await _dio.get<Map<String, dynamic>>('/api/v1/timetables/$timetableId/clashes');
    return (r.data?['items'] as List? ?? []).cast<Map<String, dynamic>>();
  }

  Future<List<Map<String, dynamic>>> generate(String timetableId) async {
    final r = await _dio.post<Map<String, dynamic>>('/api/v1/timetables/$timetableId/generate');
    return (r.data?['items'] as List? ?? []).cast<Map<String, dynamic>>();
  }

  Future<Map<String, dynamic>> submitReview(String timetableId) async {
    final r = await _dio.post<Map<String, dynamic>>('/api/v1/timetables/$timetableId/submit-review');
    return r.data ?? {};
  }

  Future<Map<String, dynamic>> approve(String timetableId) async {
    final r = await _dio.post<Map<String, dynamic>>('/api/v1/timetables/$timetableId/approve');
    return r.data ?? {};
  }

  Future<Map<String, dynamic>> publish(String timetableId) async {
    final r = await _dio.post<Map<String, dynamic>>('/api/v1/timetables/$timetableId/publish');
    return r.data ?? {};
  }

  Future<Map<String, dynamic>> classSchedule({
    required String classId,
    String? streamId,
    String? combinationCode,
  }) async {
    final r = await _dio.get<Map<String, dynamic>>(
      '/api/v1/timetables/class-schedule',
      queryParameters: {
        'classId': classId,
        if (streamId != null) 'streamId': streamId,
        if (combinationCode != null) 'combinationCode': combinationCode,
      },
    );
    return r.data ?? {};
  }

  Future<Map<String, dynamic>> teacherSchedule({String? teacherId, String? teacherName}) async {
    final r = await _dio.get<Map<String, dynamic>>(
      '/api/v1/timetables/teacher-schedule',
      queryParameters: {
        if (teacherId != null) 'teacherId': teacherId,
        if (teacherName != null) 'teacherName': teacherName,
      },
    );
    return r.data ?? {};
  }

  Future<Map<String, dynamic>> attendanceContext({
    required String classId,
    String? streamId,
    int? periodNumber,
  }) async {
    final r = await _dio.get<Map<String, dynamic>>(
      '/api/v1/timetables/attendance-context',
      queryParameters: {
        'classId': classId,
        if (streamId != null) 'streamId': streamId,
        if (periodNumber != null) 'periodNumber': periodNumber,
      },
    );
    return r.data ?? {};
  }

  Future<Map<String, dynamic>> assignSubstitution(Map<String, dynamic> body) async {
    final r = await _dio.post<Map<String, dynamic>>('/api/v1/timetables/substitutions', data: body);
    return r.data ?? {};
  }

  Future<Map<String, dynamic>> reports({required String type, String? timetableId}) async {
    final r = await _dio.get<Map<String, dynamic>>(
      '/api/v1/timetables/reports',
      queryParameters: {'type': type, if (timetableId != null) 'timetableId': timetableId},
    );
    return r.data ?? {};
  }
}

final timetableEngineRepositoryProvider = Provider<TimetableEngineRepository>(
  (ref) => TimetableEngineRepository(ref.watch(dioProvider)),
);
