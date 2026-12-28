import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/config/env/app_env.dart';
import 'package:school_erp_app/src/core/auth/auth_session.dart';
import 'package:school_erp_app/src/features/authentication/providers/auth_provider.dart';
import 'package:school_erp_app/src/core/auth/secure_session_storage.dart';
import 'package:school_erp_app/src/features/headmaster/providers/headmaster_support_provider.dart';
import 'package:school_erp_app/src/features/headmaster/support/headmaster_support_api.dart';
import 'package:school_erp_app/src/services/network/connectivity_service.dart';
import 'package:school_erp_app/src/services/network/retry_interceptor.dart';
import 'package:school_erp_app/src/services/offline/offline_sync_service.dart';

final baseDioProvider = Provider<Dio>((ref) {
  final dio = Dio(
    BaseOptions(
      baseUrl: AppEnv.resolvedApiBaseUrl,
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      headers: const {'Accept': 'application/json'},
    ),
  );
  dio.interceptors.add(RetryInterceptor());

  return dio;
});

Future<void> applyAuthTokens(WidgetRef ref, Map<String, dynamic> tokens) async {
  final session = ref.read(authSessionProvider);
  if (session == null) return;
  final updated = session.copyWith(
    accessToken: tokens['accessToken'] as String? ?? session.accessToken,
    refreshToken: tokens['refreshToken'] as String? ?? session.refreshToken,
    institutionId: tokens['institutionId'] as String? ?? tokens['activeSchoolId'] as String? ?? session.institutionId,
    activeAcademicUnit: tokens['activeAcademicUnit'] as String? ?? session.activeAcademicUnit,
    activeRoleCode: tokens['activeRole'] as String? ?? session.activeRoleCode,
  );
  ref.read(authSessionProvider.notifier).state = updated;
  await ref.read(secureSessionStorageProvider).save(updated);
}

final Provider<Dio> dioProvider = Provider<Dio>((ref) {
  final dio = ref.watch(baseDioProvider);
  final refreshDio = ref.watch(baseDioProvider);
  Future<String?>? refreshInFlight;

  Future<String?> refreshSingleFlight(String failedBearerToken) async {
    final existing = refreshInFlight;
    if (existing != null) return existing;

    final current = ref.read(authSessionProvider);
    if (current != null &&
        current.accessToken.isNotEmpty &&
        failedBearerToken != 'Bearer ${current.accessToken}') {
      return current.accessToken;
    }
    if (current == null || current.refreshToken.isEmpty) return null;

    final future = () async {
      try {
        final refreshResp = await refreshDio
            .post<Map<String, dynamic>>(
              '/api/v1/auth/refresh',
              data: {'refreshToken': current.refreshToken},
            )
            .timeout(const Duration(seconds: 12));
        final access = refreshResp.data?['accessToken'] as String? ?? '';
        final refresh = refreshResp.data?['refreshToken'] as String? ?? '';
        if (access.isEmpty || refresh.isEmpty) {
          ref.read(authSessionProvider.notifier).state = null;
          await ref.read(secureSessionStorageProvider).clear();
          return null;
        }
        final updated = AuthSession.fromLoginResponse(refreshResp.data!, roles: current.roles);
        ref.read(authSessionProvider.notifier).state = updated;
        await ref.read(secureSessionStorageProvider).save(updated);
        return access;
      } catch (_) {
        ref.read(authSessionProvider.notifier).state = null;
        await ref.read(secureSessionStorageProvider).clear();
        return null;
      } finally {
        refreshInFlight = null;
      }
    }();

    refreshInFlight = future;
    return future;
  }

  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) {
        final session = ref.read(authSessionProvider);
        if (session != null && session.accessToken.isNotEmpty) {
          options.headers['Authorization'] = 'Bearer ${session.accessToken}';
        }
        final support = ref.read(headmasterSupportSessionProvider);
        if (support != null && shouldAttachHeadmasterSupportHeaders(options.path, support)) {
          options.headers['X-Support-As-User-Id'] = support.staffUserId;
          options.headers['X-Support-Role'] = support.roleCode;
        }
        handler.next(options);
      },
      onResponse: (response, handler) {
        ref.read(connectivityServiceProvider).reportApiSuccess();
        handler.next(response);
      },
      onError: (e, handler) async {
        final isNetErr = e.type == DioExceptionType.connectionError || e.type == DioExceptionType.connectionTimeout;
        if (isNetErr) {
          ref.read(connectivityServiceProvider).reportApiFailure();
          if (e.requestOptions.extra['offlineQueue'] == true &&
              const {'POST', 'PUT', 'PATCH'}.contains(e.requestOptions.method.toUpperCase())) {
            await ref.read(offlineSyncServiceProvider).enqueue(
                  method: e.requestOptions.method,
                  path: e.requestOptions.path,
                  data: e.requestOptions.data,
                );
            handler.resolve(
              Response<Map<String, dynamic>>(
                requestOptions: e.requestOptions,
                statusCode: 202,
                data: const {'queued': true, 'offline': true},
              ),
            );
            return;
          }
        }
        final session = ref.read(authSessionProvider);
        final isUnauthorized = e.response?.statusCode == 401;
        final isRefreshCall = e.requestOptions.path.contains('/api/v1/auth/refresh');
        final alreadyRetried = e.requestOptions.extra['_retriedAfterRefresh'] == true;
        if (!isUnauthorized || isRefreshCall || alreadyRetried || session == null || session.refreshToken.isEmpty) {
          handler.next(e);
          return;
        }

        final failedAuthHeader = '${e.requestOptions.headers['Authorization'] ?? ''}';
        final newAccess = await refreshSingleFlight(failedAuthHeader);
        if (newAccess == null || newAccess.isEmpty) {
          handler.next(e);
          return;
        }

        try {
          final retried = await dio.fetch<dynamic>(
            e.requestOptions.copyWith(
              headers: {
                ...e.requestOptions.headers,
                'Authorization': 'Bearer $newAccess',
              },
              extra: {
                ...e.requestOptions.extra,
                '_retriedAfterRefresh': true,
              },
            ),
          );
          handler.resolve(retried);
        } catch (retryErr) {
          if (retryErr is DioException) {
            handler.next(retryErr);
          } else {
            handler.next(e);
          }
        }
      },
    ),
  );

  return dio;
});
