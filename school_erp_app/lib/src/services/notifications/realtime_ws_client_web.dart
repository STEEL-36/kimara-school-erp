// ignore_for_file: avoid_web_libraries_in_flutter, deprecated_member_use
import 'dart:async';
import 'dart:convert';
import 'dart:html' as html;

import 'realtime_ws_client.dart';

class _WebRealtimeWsClient implements RealtimeWsClient {
  html.WebSocket? _socket;
  final _controller = StreamController<Map<String, dynamic>>.broadcast();

  @override
  Stream<Map<String, dynamic>> connect(String wsUrl) {
    try {
      _socket = html.WebSocket(wsUrl);
      _socket!.onMessage.listen((event) {
        if (event.data is String) {
          try {
            final decoded = jsonDecode(event.data as String);
            if (decoded is Map<String, dynamic> && !_controller.isClosed) {
              _controller.add(decoded);
            }
          } catch (_) {}
        }
      });
      _socket!.onError.listen((_) {
        if (!_controller.isClosed) _controller.close();
      });
    } catch (_) {}
    return _controller.stream;
  }

  @override
  void close() {
    _socket?.close();
    _socket = null;
    if (!_controller.isClosed) _controller.close();
  }
}

RealtimeWsClient createPlatformRealtimeWsClient() => _WebRealtimeWsClient();
