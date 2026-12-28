import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/services/network/dio_provider.dart';

class SchoolUserRepository {
  const SchoolUserRepository(this._dio);
  final Dio _dio;

  Future<List<Map<String, dynamic>>> listSchoolUsers() async {
    final r = await _dio.get<Map<String, dynamic>>('/api/v1/school/users');
    return _items(r.data);
  }

  Future<List<Map<String, dynamic>>> listPendingProfiles() async {
    final r = await _dio.get<Map<String, dynamic>>('/api/v1/school/employees/pending-profiles');
    return _items(r.data);
  }

  Future<Map<String, dynamic>> administrationOverview() async {
    final r = await _dio.get<Map<String, dynamic>>('/api/v1/school/administration/overview');
    return r.data ?? {};
  }

  Future<Map<String, dynamic>> extraAccessOptions() async {
    final r = await _dio.get<Map<String, dynamic>>('/api/v1/school/users/extra-access-options');
    return r.data ?? {};
  }

  Future<Map<String, dynamic>> createStaffUser(Map<String, dynamic> body) async {
    final r = await _dio.post<Map<String, dynamic>>('/api/v1/school/users', data: body);
    return r.data ?? {};
  }

  Future<Map<String, dynamic>> assignEmployeeProfile(String employeeId, Map<String, dynamic> body) async {
    final r = await _dio.post<Map<String, dynamic>>(
      '/api/v1/school/employees/$employeeId/assign-profile',
      data: body,
    );
    return r.data ?? {};
  }

  Future<Map<String, dynamic>> updateUserAccess(String userId, Map<String, dynamic> body) async {
    final r = await _dio.patch<Map<String, dynamic>>('/api/v1/school/users/$userId/access', data: body);
    return r.data ?? {};
  }

  Future<Map<String, dynamic>> updateSchoolStaffAccount(String userId, Map<String, dynamic> body) async {
    final r = await _dio.patch<Map<String, dynamic>>('/api/v1/school/users/$userId', data: body);
    return r.data ?? {};
  }

  Future<Map<String, dynamic>> getSchoolUser(String userId) async {
    final r = await _dio.get<Map<String, dynamic>>('/api/v1/school/users/$userId');
    return r.data ?? {};
  }

  Future<Map<String, dynamic>> deleteSchoolStaffAccount(String userId) async {
    final r = await _dio.delete<Map<String, dynamic>>('/api/v1/school/users/$userId');
    return r.data ?? {};
  }

  List<Map<String, dynamic>> _items(Map<String, dynamic>? data) =>
      (data?['items'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();
}

final schoolUserRepositoryProvider = Provider<SchoolUserRepository>(
  (ref) => SchoolUserRepository(ref.watch(dioProvider)),
);
