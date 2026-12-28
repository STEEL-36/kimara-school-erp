import 'dart:io';

import 'package:dotenv/dotenv.dart';
import 'package:school_erp_server/src/cache/redis_service.dart';

/// Sliding-window rate limiter keyed by client IP + route prefix.
/// Uses Redis when available; falls back to in-process memory.
class RateLimitMiddleware {
  RateLimitMiddleware({
    this.maxAttempts = 60,
    this.windowSeconds = 60,
    RedisService? redis,
  }) : _redis = redis;

  final int maxAttempts;
  final int windowSeconds;
  final RedisService? _redis;
  final Map<String, List<int>> _attempts = {};

  Future<bool> allow(HttpRequest request, {String? bucket}) async {
    final ip = request.connectionInfo?.remoteAddress.address ?? 'unknown';
    final key = 'ratelimit:${bucket ?? request.uri.path}|$ip';
    if (_redis != null && RedisService.isConfigured) {
      return _redis.allowSlidingWindow(
        key: key,
        maxAttempts: maxAttempts,
        windowSeconds: windowSeconds,
      );
    }
    return _allowInMemory(key);
  }

  bool _allowInMemory(String key) {
    final now = DateTime.now().millisecondsSinceEpoch;
    final windowMs = windowSeconds * 1000;
    final list = _attempts.putIfAbsent(key, () => <int>[]);
    list.removeWhere((t) => now - t > windowMs);
    if (list.length >= maxAttempts) return false;
    list.add(now);
    return true;
  }

  Future<void> reset(String key) async {
    if (_redis != null && RedisService.isConfigured) {
      await _redis.resetKey('ratelimit:$key');
    }
    _attempts.remove(key);
  }
}

late RateLimitMiddleware authRateLimiter;
late RateLimitMiddleware apiRateLimiter;

int _envInt(DotEnv? env, String key, int fallback) {
  final raw = env?[key]?.trim();
  if (raw == null || raw.isEmpty) return fallback;
  return int.tryParse(raw) ?? fallback;
}

/// Defaults sized for school/LAN bursts (900+ concurrent clients behind one NAT).
void configureRateLimiters({RedisService? redis, DotEnv? env}) {
  authRateLimiter = RateLimitMiddleware(
    maxAttempts: _envInt(env, 'AUTH_RATE_LIMIT_MAX', 120),
    windowSeconds: _envInt(env, 'AUTH_RATE_LIMIT_WINDOW_SECONDS', 300),
    redis: redis,
  );
  apiRateLimiter = RateLimitMiddleware(
    maxAttempts: _envInt(env, 'API_RATE_LIMIT_MAX', 12000),
    windowSeconds: _envInt(env, 'API_RATE_LIMIT_WINDOW_SECONDS', 60),
    redis: redis,
  );
}
