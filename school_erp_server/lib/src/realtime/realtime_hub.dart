import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:school_erp_server/src/cache/redis_service.dart';

/// Connected WebSocket client scoped to a tenant/user/role.
class RealtimeClient {
  RealtimeClient({
    required this.id,
    required this.socket,
    required this.schoolId,
    required this.userId,
    required this.role,
  });

  final String id;
  final WebSocket socket;
  final String schoolId;
  final String userId;
  final String role;
}

/// Manages WebSocket connections and bridges events across instances via Redis Pub/Sub.
class RealtimeHub {
  RealtimeHub({RedisService? redis, this.channel = 'school_erp:events'}) : _redis = redis;

  final RedisService? _redis;
  final String channel;
  final Map<String, RealtimeClient> _clients = {};
  StreamSubscription<String>? _redisSub;
  int _seq = 0;

  static const _originInstance = 'inst';
  final String _instanceId = '$_originInstance-${DateTime.now().microsecondsSinceEpoch}';

  int get clientCount => _clients.length;

  Future<void> startRedisBridge() async {
    final redis = _redis;
    if (redis == null) return;
    _redisSub?.cancel();
    _redisSub = redis.subscribe(channel).listen((raw) {
      try {
        final decoded = jsonDecode(raw);
        if (decoded is! Map<String, dynamic>) return;
        if (decoded['originInstance'] == _instanceId) return;
        _deliverLocal(decoded);
      } catch (_) {}
    });
  }

  Future<void> attachClient({
    required HttpRequest request,
    required String schoolId,
    required String userId,
    required String role,
  }) async {
    final socket = await WebSocketTransformer.upgrade(request);
    final id = 'ws-${++_seq}-${DateTime.now().millisecondsSinceEpoch}';
    final client = RealtimeClient(
      id: id,
      socket: socket,
      schoolId: schoolId,
      userId: userId,
      role: role,
    );
    _clients[id] = client;

    socket.add(jsonEncode({
      'type': 'connected',
      'clientId': id,
      'schoolId': schoolId,
      'role': role,
      'timestamp': DateTime.now().toUtc().toIso8601String(),
    }));

    socket.listen(
      (msg) {
        if (msg == 'ping') {
          socket.add(jsonEncode({'type': 'pong', 'timestamp': DateTime.now().toUtc().toIso8601String()}));
        }
      },
      onDone: () => _clients.remove(id),
      onError: (_) => _clients.remove(id),
      cancelOnError: true,
    );
  }

  Future<void> publish({
    required String eventType,
    required String schoolId,
    Map<String, dynamic> payload = const {},
    String? targetRole,
    String? targetUserId,
  }) async {
    final envelope = <String, dynamic>{
      'type': eventType,
      'schoolId': schoolId,
      if (targetRole != null) 'targetRole': targetRole,
      if (targetUserId != null) 'targetUserId': targetUserId,
      'payload': payload,
      'originInstance': _instanceId,
      'timestamp': DateTime.now().toUtc().toIso8601String(),
    };
    _deliverLocal(envelope);
    if (_redis != null) {
      await _redis.publish(channel, jsonEncode(envelope));
    }
  }

  void _deliverLocal(Map<String, dynamic> envelope) {
    final schoolId = envelope['schoolId']?.toString() ?? '';
    final targetRole = envelope['targetRole']?.toString();
    final targetUserId = envelope['targetUserId']?.toString();
    final encoded = jsonEncode(envelope);

    final deadIds = <String>[];
    for (final entry in _clients.entries) {
      final c = entry.value;
      if (schoolId.isNotEmpty && c.schoolId != schoolId) continue;
      if (targetRole != null && targetRole.isNotEmpty && c.role != targetRole) continue;
      if (targetUserId != null && targetUserId.isNotEmpty && c.userId != targetUserId) continue;
      try {
        c.socket.add(encoded);
      } catch (_) {
        deadIds.add(entry.key);
      }
    }
    for (final id in deadIds) {
      _clients.remove(id);
    }
  }

  Future<void> close() async {
    await _redisSub?.cancel();
    _redisSub = null;
    final snapshot = _clients.values.toList();
    _clients.clear();
    for (final c in snapshot) {
      try {
        await c.socket.close();
      } catch (_) {}
    }
  }
}
