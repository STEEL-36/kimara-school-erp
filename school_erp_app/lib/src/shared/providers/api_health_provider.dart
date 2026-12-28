import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/services/network/dio_provider.dart';

/// Whether the backend `/health/live` endpoint is reachable.
final apiHealthProvider = FutureProvider<bool>((ref) async {
  final dio = ref.watch(baseDioProvider);
  try {
    final response = await dio.get<Map<String, dynamic>>(
      '/health/live',
      options: Options(
        sendTimeout: const Duration(seconds: 4),
        receiveTimeout: const Duration(seconds: 4),
      ),
    );
    return response.statusCode == 200;
  } catch (_) {
    return false;
  }
});
