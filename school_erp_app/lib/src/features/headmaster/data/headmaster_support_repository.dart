import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/services/network/dio_provider.dart';

class HeadmasterSupportRepository {
  const HeadmasterSupportRepository(this._dio);

  final Dio _dio;

  Future<List<Map<String, dynamic>>> listStaffForRole(String roleCode) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/api/v1/headmaster/support/staff',
      queryParameters: {'role': roleCode},
    );
    return (response.data?['items'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();
  }
}

final headmasterSupportRepositoryProvider = Provider<HeadmasterSupportRepository>(
  (ref) => HeadmasterSupportRepository(ref.watch(dioProvider)),
);
