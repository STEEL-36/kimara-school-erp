import 'package:dio/dio.dart';
import 'package:school_erp_app/src/services/network/api_error_message.dart';

String authErrorMessage(Object error) {
  if (error is DioException) {
    final data = error.response?.data;
    if (data is Map) {
      final map = Map<String, dynamic>.from(data);
      final message = map['error']?.toString();
      final retry = map['retryAfterSeconds'];
      if (message != null && message.contains('locked') && retry is num) {
        final seconds = retry.toInt();
        final minutes = (seconds / 60).ceil();
        return 'Too many failed attempts. Try again in $minutes minute${minutes == 1 ? '' : 's'}.';
      }
      if (message != null && message.isNotEmpty && error.response?.statusCode != 401) {
        return message;
      }
    }
    if (error.response?.statusCode == 401) {
      return 'Invalid email / admission number or password.';
    }
    if (isApiConnectionError(error)) {
      return apiErrorMessage(error);
    }
  }
  final text = error.toString();
  if (text.contains('Invalid email or password')) {
    return 'Invalid email / admission number or password.';
  }
  return apiErrorMessage(error);
}
