import 'dart:async';
import 'dart:io';

import 'package:dotenv/dotenv.dart';
import 'package:redis/redis.dart';

/// Optional Redis connection for distributed rate limiting and pub/sub realtime events.
class RedisService {
  RedisService._(this._command, {required String host, required int port, required String password})
      : _host = host,
        _port = port,
        _password = password;

  final Command _command;
  final String _host;
  final int _port;
  final String _password;
  bool _closed = false;

  static RedisService? _shared;

  static RedisService? get shared => _shared;

  static bool get isConfigured => _shared != null && !_shared!._closed;

  static Future<RedisService?> tryConnect(DotEnv env) async {
    final host = (env['REDIS_HOST'] ?? '').trim();
    if (host.isEmpty) return null;
    final port = int.tryParse('${env['REDIS_PORT'] ?? '6379'}') ?? 6379;
    final password = (env['REDIS_PASSWORD'] ?? '').trim();
    try {
      final conn = RedisConnection();
      final command = await conn.connect(host, port);
      if (password.isNotEmpty) {
        final auth = await command.send_object(['AUTH', password]);
        if (auth is RedisError) return null;
      }
      final pong = await command.send_object(['PING']);
      if (pong != 'PONG') return null;
      _shared?.close();
      _shared = RedisService._(command, host: host, port: port, password: password);
      return _shared;
    } catch (_) {
      return null;
    }
  }

  Future<bool> ping() async {
    if (_closed) return false;
    try {
      final pong = await _command.send_object(['PING']);
      return pong == 'PONG';
    } catch (_) {
      return false;
    }
  }

  /// Sliding-window counter using a sorted set (score = timestamp ms).
  Future<bool> allowSlidingWindow({
    required String key,
    required int maxAttempts,
    required int windowSeconds,
  }) async {
    if (_closed) return true;
    final now = DateTime.now().millisecondsSinceEpoch;
    final windowMs = windowSeconds * 1000;
    final cutoff = now - windowMs;
    final member = '$now-${now.hashCode}';
    try {
      await _command.send_object(['ZREMRANGEBYSCORE', key, 0, cutoff]);
      final countRaw = await _command.send_object(['ZCARD', key]);
      final current = countRaw is int ? countRaw : int.tryParse('$countRaw') ?? 0;
      if (current >= maxAttempts) return false;
      await _command.send_object(['ZADD', key, now, member]);
      await _command.send_object(['EXPIRE', key, windowSeconds + 1]);
      return true;
    } catch (_) {
      return true;
    }
  }

  Future<void> resetKey(String key) async {
    if (_closed) return;
    try {
      await _command.send_object(['DEL', key]);
    } catch (_) {}
  }

  /// Acquires a distributed NX lock with TTL; returns lock token or null when held elsewhere.
  Future<String?> acquireLock(String key, {int ttlSeconds = 60}) async {
    if (_closed) return 'local-fallback';
    final token = '${pid}-${DateTime.now().microsecondsSinceEpoch}';
    try {
      final res = await _command.send_object(['SET', key, token, 'NX', 'EX', ttlSeconds]);
      return res == 'OK' ? token : null;
    } catch (_) {
      return null;
    }
  }

  /// Releases a distributed lock only if the caller still owns [token].
  Future<void> releaseLock(String key, String token) async {
    if (_closed || token == 'local-fallback') return;
    const script =
        'if redis.call("get", KEYS[1]) == ARGV[1] then return redis.call("del", KEYS[1]) else return 0 end';
    try {
      await _command.send_object(['EVAL', script, 1, key, token]);
    } catch (_) {}
  }

  /// Publishes a JSON/text event onto a Redis pub/sub channel.
  Future<void> publish(String channel, String message) async {
    if (_closed) return;
    try {
      await _command.send_object(['PUBLISH', channel, message]);
    } catch (_) {}
  }

  /// Opens a dedicated subscriber connection and streams messages for [channel].
  Stream<String> subscribe(String channel) {
    final controller = StreamController<String>.broadcast();
    RedisConnection? subConn;

    Future<void> start() async {
      try {
        subConn = RedisConnection();
        final cmd = await subConn!.connect(_host, _port);
        if (_password.isNotEmpty) {
          await cmd.send_object(['AUTH', _password]);
        }
        final pubSub = PubSub(cmd);
        pubSub.subscribe([channel]);
        pubSub.getStream().listen(
          (event) {
            if (event is List && event.length >= 3 && '${event[0]}' == 'message') {
              controller.add('${event[2]}');
            }
          },
          onError: (_) {},
          onDone: () {
            if (!controller.isClosed) controller.close();
          },
        );
      } catch (_) {
        if (!controller.isClosed) await controller.close();
      }
    }

    controller.onCancel = () async {
      try {
        await subConn?.close();
      } catch (_) {}
    };

    unawaited(start());
    return controller.stream;
  }

  void close() {
    if (_closed) return;
    _closed = true;
    try {
      _command.get_connection().close();
    } catch (_) {}
    if (identical(_shared, this)) _shared = null;
  }
}
