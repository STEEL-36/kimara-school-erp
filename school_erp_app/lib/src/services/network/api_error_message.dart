import 'package:dio/dio.dart';
import 'package:school_erp_app/src/config/env/app_env.dart';

/// User-facing text for failed API calls (dashboards, lists, forms).
String get _apiReachabilityHint => 'the API at ${AppEnv.resolvedApiBaseUrl}';

String apiErrorMessage(Object error) {
  if (error is DioException) {
    final data = error.response?.data;
    if (data is Map) {
      final map = Map<String, dynamic>.from(data);
      final detail = map['message']?.toString();
      final error = map['error']?.toString();
      if (detail != null && detail.isNotEmpty && error == 'Forbidden') {
        return detail;
      }
      if (error != null && error.isNotEmpty) {
        return error;
      }
      if (detail != null && detail.isNotEmpty) {
        return detail;
      }
    }

    if (error.response?.statusCode == 401) {
      return 'Your session expired. Please sign in again.';
    }

    if (error.response?.statusCode == 404) {
      final path = error.requestOptions.path;
      if (path.contains('/export')) {
        return 'Export is unavailable. Restart the API server to load the latest HR export routes, then try again.';
      }
      return 'The requested resource was not found.';
    }

    if (_isConnectionFailure(error)) {
      return 'Cannot reach $_apiReachabilityHint.\n\n'
          'Docker (recommended):\n'
          '  docker compose up -d\n'
          '  Web: http://localhost:8090\n\n'
          'Host dev:\n'
          '  powershell -File scripts\\start-stack.ps1';
    }

    if (error.type == DioExceptionType.receiveTimeout || error.type == DioExceptionType.sendTimeout) {
      return 'The server took too long to respond. Check that the API is running, then try again.';
    }
  }

  final text = error.toString();
  if (text.contains('XMLHttpRequest') || text.contains('connection errored')) {
    return 'Cannot reach $_apiReachabilityHint.\n\n'
        'Run: docker compose up -d  (or scripts\\start-stack.ps1 for host dev)';
  }

  return text;
}

bool _isConnectionFailure(DioException error) {
  if (error.type == DioExceptionType.connectionError || error.type == DioExceptionType.connectionTimeout) {
    return true;
  }
  if (error.type == DioExceptionType.unknown) {
    final inner = error.error?.toString() ?? '';
    if (inner.contains('SocketException') ||
        inner.contains('Connection refused') ||
        inner.contains('XMLHttpRequest')) {
      return true;
    }
  }
  return false;
}

bool isApiConnectionError(Object error) => error is DioException && _isConnectionFailure(error);
