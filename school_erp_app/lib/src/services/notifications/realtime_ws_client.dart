import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/config/env/app_env.dart';
import 'package:school_erp_app/src/features/authentication/providers/auth_provider.dart';
import 'realtime_ws_client_stub.dart'
    if (dart.library.io) 'realtime_ws_client_io.dart'
    if (dart.library.html) 'realtime_ws_client_web.dart';

/// Cross-platform WebSocket stream client for `/api/v1/ws`.
abstract class RealtimeWsClient {
  Stream<Map<String, dynamic>> connect(String wsUrl);
  void close();
}

RealtimeWsClient createRealtimeWsClient() => createPlatformRealtimeWsClient();

String buildWebSocketUrl(String token) {
  final httpBase = AppEnv.resolvedApiBaseUrl;
  final uri = Uri.parse(httpBase);
  final wsScheme = uri.scheme == 'https' ? 'wss' : 'ws';
  return uri
      .replace(
        scheme: wsScheme,
        path: '/api/v1/ws',
        queryParameters: {'token': token},
      )
      .toString();
}

final realtimeWsEventsProvider = StreamProvider.autoDispose<Map<String, dynamic>>((ref) {
  final session = ref.watch(authSessionProvider);
  if (session == null || session.accessToken.isEmpty) {
    return const Stream.empty();
  }
  final client = createRealtimeWsClient();
  ref.onDispose(client.close);
  return client.connect(buildWebSocketUrl(session.accessToken));
});
