import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/services/network/dio_provider.dart';

class AuditRepository {
  const AuditRepository(this._dio);
  final Dio _dio;

  Future<List<Map<String, dynamic>>> listEvents({
    int limit = 100,
    String? actorUserId,
    String? action,
    String? resourceType,
  }) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/api/v1/audit/events',
      queryParameters: {
        'limit': limit,
        if (actorUserId != null && actorUserId.isNotEmpty) 'actorUserId': actorUserId,
        if (action != null && action.isNotEmpty) 'action': action,
        if (resourceType != null && resourceType.isNotEmpty) 'resourceType': resourceType,
      },
    );
    final items = response.data?['items'];
    if (items is List) {
      return items.map((e) => Map<String, dynamic>.from(e as Map)).toList();
    }
    return [];
  }
}

final auditRepositoryProvider = Provider<AuditRepository>(
  (ref) => AuditRepository(ref.watch(dioProvider)),
);
