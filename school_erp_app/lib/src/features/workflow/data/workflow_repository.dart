import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/services/network/dio_provider.dart';

class WorkflowRepository {
  const WorkflowRepository(this._dio);
  final Dio _dio;

  Future<Map<String, dynamic>> createRequest({
    required String requestId,
    required String workflowType,
    required String studentId,
    required String requesterUserId,
    required String role,
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/api/v1/workflow/requests',
      options: Options(),
      data: {
        'requestId': requestId,
        'workflowType': workflowType,
        'studentId': studentId,
        'requesterUserId': requesterUserId,
      },
    );
    return response.data ?? <String, dynamic>{};
  }

  Future<List<Map<String, dynamic>>> listActions({required String requestId}) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/api/v1/workflow/actions',
      queryParameters: {'requestId': requestId},
    );
    final raw = response.data?['items'] as List<dynamic>? ?? [];
    return raw.map((e) => Map<String, dynamic>.from(e as Map)).toList();
  }

  Future<List<Map<String, dynamic>>> listRequests({
    required String role,
    String? stage,
  }) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/api/v1/workflow/requests',
      options: Options(),
      queryParameters: {
        if (stage != null && stage.isNotEmpty) 'stage': stage,
      },
    );
    final raw = response.data?['items'] as List<dynamic>? ?? [];
    return raw.map((e) => Map<String, dynamic>.from(e as Map)).toList();
  }

  Future<Map<String, dynamic>> timeline({required String requestId}) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/api/v1/workflow/timeline',
      queryParameters: {'requestId': requestId},
    );
    return response.data ?? <String, dynamic>{};
  }

  Future<Map<String, dynamic>> analytics({required String role}) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/api/v1/workflow/analytics',
      options: Options(),
    );
    return response.data ?? <String, dynamic>{};
  }

  Future<Map<String, dynamic>> analyticsTrends({
    required String role,
    int days = 7,
    int slaHours = 48,
  }) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/api/v1/workflow/analytics/trends',
      options: Options(),
      queryParameters: {
        'days': days,
        'slaHours': slaHours,
      },
    );
    return response.data ?? <String, dynamic>{};
  }

  Future<Map<String, dynamic>> getSlaProfiles({required String role}) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/api/v1/settings/sla-profiles',
      options: Options(),
    );
    return response.data ?? <String, dynamic>{};
  }

  Future<Map<String, dynamic>> updateSlaProfiles({
    required String role,
    required int boardingHours,
    required int medicalHours,
    required int dayScholarHours,
  }) async {
    final response = await _dio.put<Map<String, dynamic>>(
      '/api/v1/settings/sla-profiles',
      options: Options(),
      data: {
        'BOARDING': boardingHours,
        'MEDICAL': medicalHours,
        'DAY_SCHOLAR': dayScholarHours,
      },
    );
    return response.data ?? <String, dynamic>{};
  }

  Future<Map<String, dynamic>> getWorkflowPolicyBundle({required String role}) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/api/v1/settings/workflow-policy',
      options: Options(),
    );
    return response.data ?? <String, dynamic>{};
  }

  Future<Map<String, dynamic>> updateWorkflowPolicyBundle({
    required String role,
    required Map<String, bool> notificationChannels,
    required Map<String, int> stageTimeouts,
    required Map<String, String> escalationMatrix,
  }) async {
    final response = await _dio.put<Map<String, dynamic>>(
      '/api/v1/settings/workflow-policy',
      options: Options(),
      data: {
        'notificationChannels': notificationChannels,
        'stageTimeouts': stageTimeouts,
        'escalationMatrix': escalationMatrix,
      },
    );
    return response.data ?? <String, dynamic>{};
  }

  Future<Map<String, dynamic>> scanTimeoutEscalations({required String role}) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/api/v1/workflow/automation/scan-timeouts',
      options: Options(),
    );
    return response.data ?? <String, dynamic>{};
  }

  Future<List<Map<String, dynamic>>> listAutomationEvents({
    required String role,
    int limit = 50,
  }) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/api/v1/workflow/automation/events',
      options: Options(),
      queryParameters: {'limit': limit},
    );
    final raw = response.data?['items'] as List<dynamic>? ?? [];
    return raw.map((e) => Map<String, dynamic>.from(e as Map)).toList();
  }

  Future<Map<String, dynamic>> submitAction({
    required String requestId,
    required String actionType,
    required String workflowType,
    required String role,
    required String userId,
    String? notes,
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/api/v1/workflow/actions',
      options: Options(),
      data: {
        'requestId': requestId,
        'actionType': actionType,
        'workflowType': workflowType,
        'notes': notes ?? '',
      },
    );
    return response.data ?? <String, dynamic>{};
  }
}

final workflowRepositoryProvider = Provider<WorkflowRepository>(
  (ref) => WorkflowRepository(ref.watch(dioProvider)),
);
