import 'dart:io';

import 'package:dotenv/dotenv.dart';
import 'package:school_erp_server/src/server.dart';

/// Local smoke/dev API without MySQL (same fixtures as E2E tests).
Future<void> main() async {
  final env = DotEnv(includePlatformEnvironment: false);
  env.addAll({
    'SERVER_HOST': Platform.environment['SERVER_HOST'] ?? '127.0.0.1',
    'SERVER_PORT': Platform.environment['SERVER_PORT'] ?? '8080',
    'JWT_SECRET': Platform.environment['JWT_SECRET'] ??
        'dello-local-dev-jwt-secret-min-32-chars',
    'USE_MYSQL_REPOSITORIES': 'false',
    'TEST_FIXTURES': 'true',
    'APP_ENV': 'development',
    'STRUCTURED_LOGS': 'false',
    'AUTH_ALLOW_USERID_LOGIN': 'false',
    'CORS_ALLOWED_ORIGINS':
        'http://127.0.0.1:8081,http://127.0.0.1:7357,http://127.0.0.1:8090,http://localhost:8081,http://localhost:7357,http://localhost:8090',
  });
  final server = SchoolErpServer.fromEnv(env);
  await server.start();
  stdout.writeln('School ERP in-memory server on ${server.host}:${server.port}');
}
