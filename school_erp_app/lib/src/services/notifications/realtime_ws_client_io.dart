import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'realtime_ws_client.dart';

class _IoRealtimeWsClient implements RealtimeWsClient {
  WebSocket? _socket;

  @override
  Stream<Map<String, dynamic>> connect(String wsUrl) async* {
    try {
      _socket = await WebSocket.connect(wsUrl);
      await for (final event in _socket!) {
        if (event is String) {
          try {
            final decoded = jsonDecode(event);
            if (decoded is Map<String, dynamic>) yield decoded;
          } catch (_) {}
        }
      }
    } catch (_) {}
  }

  @override
  void close() {
    _socket?.close();
    _socket = null;
  }
}

RealtimeWsClient createPlatformRealtimeWsClient() => _IoRealtimeWsClient();
