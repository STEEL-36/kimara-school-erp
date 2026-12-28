import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/services/network/dio_provider.dart';

class StudentLeaveRepository {
  const StudentLeaveRepository(this._dio);
  final Dio _dio;

  Future<Map<String, dynamic>> createLeave(Map<String, dynamic> body) async {
    final r = await _dio.post<Map<String, dynamic>>('/api/v1/student-leave', data: body);
    return r.data ?? {};
  }

  Future<List<Map<String, dynamic>>> listPending() async {
    final r = await _dio.get<Map<String, dynamic>>('/api/v1/student-leave/pending');
    return (r.data?['items'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();
  }

  Future<List<Map<String, dynamic>>> listAll({String? status, String? leaveMode}) async {
    final r = await _dio.get<Map<String, dynamic>>(
      '/api/v1/student-leave',
      queryParameters: {
        if (status != null) 'status': status,
        if (leaveMode != null) 'leaveMode': leaveMode,
      },
    );
    return (r.data?['items'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();
  }

  Future<Map<String, dynamic>> getLeave(String id) async {
    final r = await _dio.get<Map<String, dynamic>>('/api/v1/student-leave/$id');
    return r.data ?? {};
  }

  Future<Map<String, dynamic>> reviewLeave(String id, {required String actionType, String? notes}) async {
    final r = await _dio.post<Map<String, dynamic>>(
      '/api/v1/student-leave/$id/review',
      data: {'actionType': actionType, if (notes != null) 'notes': notes},
    );
    return r.data ?? {};
  }

  Future<Map<String, dynamic>> submitMedicalReview(String id, Map<String, dynamic> body) async {
    final r = await _dio.post<Map<String, dynamic>>('/api/v1/student-leave/$id/medical-review', data: body);
    return r.data ?? {};
  }

  Future<Map<String, dynamic>> recordGateExit(String id, {String? guardianVerified}) async {
    final r = await _dio.post<Map<String, dynamic>>(
      '/api/v1/student-leave/$id/gate-exit',
      data: {if (guardianVerified != null) 'guardianVerified': guardianVerified},
    );
    return r.data ?? {};
  }

  Future<Map<String, dynamic>> recordReturn(String id) async {
    final r = await _dio.post<Map<String, dynamic>>('/api/v1/student-leave/$id/return');
    return r.data ?? {};
  }

  Future<Map<String, dynamic>> closeDayScholar(String id) async {
    final r = await _dio.post<Map<String, dynamic>>('/api/v1/student-leave/$id/close');
    return r.data ?? {};
  }

  Future<List<Map<String, dynamic>>> listGatePasses({String? status}) async {
    final r = await _dio.get<Map<String, dynamic>>(
      '/api/v1/student-leave/gate-passes',
      queryParameters: status != null ? {'status': status} : null,
    );
    return (r.data?['items'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();
  }

  Future<Map<String, dynamic>> reports({String? type}) async {
    final r = await _dio.get<Map<String, dynamic>>(
      '/api/v1/student-leave/reports',
      queryParameters: type != null ? {'type': type} : null,
    );
    return r.data ?? {};
  }
}

final studentLeaveRepositoryProvider = Provider<StudentLeaveRepository>(
  (ref) => StudentLeaveRepository(ref.watch(dioProvider)),
);
