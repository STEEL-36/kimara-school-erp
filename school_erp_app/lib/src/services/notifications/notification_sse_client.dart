import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/features/authentication/providers/auth_provider.dart';
import 'package:school_erp_app/src/services/network/dio_provider.dart';

/// SSE client for live Communication Center updates (falls back if unsupported).
class NotificationSseClient {
  NotificationSseClient(this._dio, this._token);

  final Dio _dio;
  final String _token;
  CancelToken? _cancel;

  Stream<Map<String, dynamic>> connect() async* {
    _cancel?.cancel();
    _cancel = CancelToken();
    try {
      final response = await _dio.get<ResponseBody>(
        '/api/v1/communication-center/events',
        options: Options(
          responseType: ResponseType.stream,
          headers: {'Accept': 'text/event-stream', 'Authorization': 'Bearer $_token'},
          receiveTimeout: const Duration(hours: 12),
        ),
        cancelToken: _cancel,
      );
      final stream = response.data?.stream;
      if (stream == null) return;

      var buffer = '';
      await for (final chunk in stream) {
        buffer += utf8.decode(chunk);
        while (buffer.contains('\n\n')) {
          final idx = buffer.indexOf('\n\n');
          final block = buffer.substring(0, idx);
          buffer = buffer.substring(idx + 2);
          for (final line in block.split('\n')) {
            if (line.startsWith('data: ')) {
              final jsonStr = line.substring(6);
              try {
                yield Map<String, dynamic>.from(jsonDecode(jsonStr) as Map);
              } catch (_) {}
            }
          }
        }
      }
    } catch (e) {
      if (kDebugMode) debugPrint('SSE disconnected: $e');
    }
  }

  void dispose() => _cancel?.cancel();
}

final notificationSseClientProvider = Provider<NotificationSseClient?>((ref) {
  final userId = ref.watch(authSessionProvider.select((s) => s?.userId));
  if (userId == null || userId.isEmpty) return null;
  final token = ref.read(authSessionProvider)?.accessToken ?? '';
  if (token.isEmpty) return null;
  final dio = ref.watch(baseDioProvider);
  final client = NotificationSseClient(dio, token);
  ref.onDispose(client.dispose);
  return client;
});
