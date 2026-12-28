import 'dart:async';

import 'realtime_ws_client.dart';

class _StubRealtimeWsClient implements RealtimeWsClient {
  @override
  Stream<Map<String, dynamic>> connect(String wsUrl) => const Stream.empty();

  @override
  void close() {}
}

RealtimeWsClient createPlatformRealtimeWsClient() => _StubRealtimeWsClient();
