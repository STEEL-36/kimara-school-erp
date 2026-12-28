import 'dart:io';

import 'package:dotenv/dotenv.dart';

/// Central security policy — JWT, CORS, legacy auth bypasses.
abstract final class SecurityConfig {
  static const _devJwtFallback = 'dev_only_secret_change_me';
  static const _disallowedStrictJwtSecrets = {
    _devJwtFallback,
    'replace-with-strong-secret-in-production',
    'dello-local-dev-jwt-secret-min-32-chars',
  };
  static const _minSecretLength = 32;

  /// Validates environment on startup; throws [StateError] when misconfigured for production.
  static void validateStartup(DotEnv env) {
    jwtSecret(env);
    if (isProduction(env)) {
      if (!useMysql(env)) {
        throw StateError('Production requires USE_MYSQL_REPOSITORIES=true');
      }
      final origins = corsAllowedOrigins(env);
      if (origins.isEmpty || origins.contains('*')) {
        throw StateError(
          'Production requires explicit CORS_ALLOWED_ORIGINS without wildcard "*"',
        );
      }
    }
  }

  /// In-memory dev credentials must not run outside local/dev environments.
  static bool allowInMemoryDevUsers(DotEnv env) => !isStrict(env);

  static bool isProduction(DotEnv env) {
    final appEnv = (env['APP_ENV'] ?? Platform.environment['APP_ENV'] ?? '').toLowerCase();
    if (appEnv == 'production') return true;
    final nodeEnv = (env['NODE_ENV'] ?? Platform.environment['NODE_ENV'] ?? '').toLowerCase();
    return nodeEnv == 'production';
  }

  static bool useMysql(DotEnv env) =>
      (env['USE_MYSQL_REPOSITORIES'] ?? 'false').toLowerCase() == 'true';

  /// Strict mode: production or MySQL-backed deployments.
  static bool isStrict(DotEnv env) => isProduction(env) || useMysql(env);

  static String jwtSecret(DotEnv env) {
    final secret = env['JWT_SECRET']?.trim();
    if (secret == null || secret.isEmpty) {
      if (isStrict(env)) {
        throw StateError('JWT_SECRET is required when APP_ENV=production or USE_MYSQL_REPOSITORIES=true');
      }
      return _devJwtFallback;
    }
    if (isStrict(env)) {
      final disallowedForEnv = isProduction(env)
          ? _disallowedStrictJwtSecrets
          : const {_devJwtFallback, 'replace-with-strong-secret-in-production'};
      if (disallowedForEnv.contains(secret) || secret.length < _minSecretLength) {
        throw StateError(
          'JWT_SECRET must be at least $_minSecretLength characters and not a placeholder or dev secret',
        );
      }
    }
    return secret;
  }

  static bool allowUserIdLogin(DotEnv env) =>
      (env['AUTH_ALLOW_USERID_LOGIN'] ?? Platform.environment['AUTH_ALLOW_USERID_LOGIN'] ?? 'false')
          .toLowerCase() ==
      'true';

  static bool allowLegacyPasswordFormats(DotEnv env) {
    if (isStrict(env)) return false;
    return (env['ALLOW_LEGACY_PASSWORD_FORMATS'] ?? 'false').toLowerCase() == 'true';
  }

  static List<String> corsAllowedOrigins(DotEnv env) {
    final raw = env['CORS_ALLOWED_ORIGINS'] ?? Platform.environment['CORS_ALLOWED_ORIGINS'] ?? '';
    if (raw.trim().isEmpty) return const [];
    return raw.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
  }
}
