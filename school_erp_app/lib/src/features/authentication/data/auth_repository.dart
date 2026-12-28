import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/services/network/dio_provider.dart';

class AuthRepository {
  const AuthRepository(this._dio);
  final Dio _dio;

  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
    String? mfaCode,
  }) async {
    final payload = <String, dynamic>{
      'email': email,
      'password': password,
    };
    if (mfaCode != null && mfaCode.isNotEmpty) {
      payload['mfaCode'] = mfaCode;
    }
    final response = await _dio.post<Map<String, dynamic>>(
      '/api/v1/auth/login',
      data: payload,
    );
    return response.data ?? <String, dynamic>{};
  }

  Future<Map<String, dynamic>> refresh({required String refreshToken}) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/api/v1/auth/refresh',
      data: {'refreshToken': refreshToken},
    );
    return response.data ?? <String, dynamic>{};
  }

  Future<Map<String, dynamic>> switchAcademicUnit({
    required String academicUnit,
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/api/v1/auth/switch-academic-unit',
      data: {'academicUnit': academicUnit},
    );
    return response.data ?? <String, dynamic>{};
  }

  @Deprecated('Single institution — use switchAcademicUnit')
  Future<Map<String, dynamic>> switchSchool({
    required String schoolId,
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/api/v1/auth/switch-school',
      data: {'schoolId': schoolId},
    );
    return response.data ?? <String, dynamic>{};
  }

  Future<Map<String, dynamic>> switchRole({
    required String role,
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/api/v1/auth/switch-role',
      data: {'role': role},
    );
    return response.data ?? <String, dynamic>{};
  }

  Future<Map<String, dynamic>> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/api/v1/auth/change-password',
      data: {
        'currentPassword': currentPassword,
        'newPassword': newPassword,
      },
    );
    return response.data ?? <String, dynamic>{};
  }

  Future<Map<String, dynamic>> passwordPolicy() async {
    final response = await _dio.get<Map<String, dynamic>>('/api/v1/auth/password-policy');
    return response.data ?? <String, dynamic>{};
  }

  Future<void> logout({required String refreshToken}) async {
    await _dio.post<Map<String, dynamic>>(
      '/api/v1/auth/logout',
      data: {'refreshToken': refreshToken},
    );
  }
}

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepository(ref.watch(dioProvider)),
);
