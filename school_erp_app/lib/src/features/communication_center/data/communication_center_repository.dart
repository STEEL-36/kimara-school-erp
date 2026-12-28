import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/services/network/dio_provider.dart';

class CommunicationCenterRepository {
  const CommunicationCenterRepository(this._dio);
  final Dio _dio;

  Future<Map<String, dynamic>> summary() async {
    final r = await _dio.get<Map<String, dynamic>>('/api/v1/communication-center/summary');
    return r.data ?? {};
  }

  Future<Map<String, dynamic>> permissions() async {
    final r = await _dio.get<Map<String, dynamic>>('/api/v1/communication-center/permissions');
    return r.data ?? {};
  }

  Future<List<Map<String, dynamic>>> inbox({String? category}) async {
    final r = await _dio.get<Map<String, dynamic>>(
      '/api/v1/communication-center/inbox',
      queryParameters: category != null ? {'category': category} : null,
    );
    return (r.data?['items'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();
  }

  Future<List<Map<String, dynamic>>> approvals() async {
    final r = await _dio.get<Map<String, dynamic>>('/api/v1/communication-center/approvals');
    return (r.data?['items'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();
  }

  Future<void> markRead(String itemId) async {
    await _dio.post('/api/v1/communication-center/items/$itemId/read');
  }

  Future<void> acknowledgeEmergency(String itemId) async {
    await _dio.post('/api/v1/communication-center/items/$itemId/acknowledge');
  }

  Future<Map<String, dynamic>> publishAnnouncement(Map<String, dynamic> body) async {
    final r = await _dio.post<Map<String, dynamic>>('/api/v1/communication-center/announcements', data: body);
    return r.data ?? {};
  }

  Future<Map<String, dynamic>> sendMessage(Map<String, dynamic> body) async {
    final r = await _dio.post<Map<String, dynamic>>('/api/v1/communication-center/messages', data: body);
    return r.data ?? {};
  }

  Future<Map<String, dynamic>> broadcastEmergency(Map<String, dynamic> body) async {
    final r = await _dio.post<Map<String, dynamic>>('/api/v1/communication-center/emergency', data: body);
    return r.data ?? {};
  }

  Future<Map<String, dynamic>> audienceOptions() async {
    final r = await _dio.get<Map<String, dynamic>>('/api/v1/communication-center/audience-options');
    return r.data ?? {};
  }

  Future<List<Map<String, dynamic>>> auditLog({int limit = 100}) async {
    final r = await _dio.get<Map<String, dynamic>>(
      '/api/v1/communication-center/audit',
      queryParameters: {'limit': limit},
    );
    return (r.data?['items'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();
  }
}

final communicationCenterRepositoryProvider = Provider<CommunicationCenterRepository>(
  (ref) => CommunicationCenterRepository(ref.watch(dioProvider)),
);
