import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:dotenv/dotenv.dart';
import 'package:excel/excel.dart';
import 'package:school_erp_server/src/cache/redis_service.dart';
import 'package:school_erp_server/src/config/security_config.dart';
import 'package:school_erp_server/src/database/sql_migration_runner.dart';
import 'package:school_erp_server/src/realtime/realtime_hub.dart';
import 'package:school_erp_server/src/services/export_service.dart';
import 'package:school_erp_server/src/services/message_delivery_service.dart';
import 'package:school_erp_server/src/storage/object_storage.dart';
import 'package:test/test.dart';

void main() {
  group('ExportService XLSX', () {
    test('generates real .xlsx bytes for excel format and csv for csv format', () {
      final export = ExportService();
      final rows = [
        {'student': 'Amina', 'score': 92, 'passed': true},
        {'student': 'Juma', 'score': 78.5, 'passed': true},
      ];

      final xlsx = export.executiveReport(title: 'Term Results', rows: rows, format: 'excel');
      expect(xlsx['format'], 'excel');
      expect(xlsx['fileName'], 'term-results.xlsx');
      expect(xlsx['contentType'], 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet');
      final decoded = Excel.decodeBytes(base64Decode(xlsx['contentBase64'] as String));
      expect(decoded.sheets.keys, contains('Term Results'));
      expect(decoded.sheets['Term Results']!.rows.length, 3);

      final csv = export.executiveReport(title: 'Term Results', rows: rows, format: 'csv');
      expect(csv['format'], 'csv');
      expect(csv['contentType'], 'text/csv');
      expect(csv['content'], contains('"Amina","92","true"'));

      final pptx = export.executiveReport(title: 'Term Results', rows: rows, format: 'pptx');
      expect(pptx['format'], 'powerpoint');
      expect(pptx['fileName'], 'term-results.pptx');
      expect(
        pptx['contentType'],
        'application/vnd.openxmlformats-officedocument.presentationml.presentation',
      );
      final archive = ZipDecoder().decodeBytes(base64Decode(pptx['contentBase64'] as String));
      expect(archive.files.map((f) => f.name), containsAll(['ppt/presentation.xml', 'ppt/slides/slide1.xml']));
    });
  });

  group('MessageDeliveryService FCM push', () {
    test('dispatches FCM v1 push to registered user device tokens', () async {
      final requests = <Map<String, dynamic>>[];
      final env = DotEnv(includePlatformEnvironment: false)
        ..addAll({
          'FCM_PROJECT_ID': 'school-erp-test',
          'FCM_ACCESS_TOKEN': 'ya29.test-token',
        });

      final service = MessageDeliveryService(
        env,
        httpPost: (uri, headers, payload) async {
          requests.add({'uri': uri.toString(), 'headers': headers, 'payload': payload});
          return (statusCode: 200, body: '{"name":"projects/school-erp-test/messages/1"}');
        },
      );

      await service.deviceTokens.register(
        schoolId: 'sch-1',
        userId: 'usr-1',
        token: 'fcm-device-abc',
        platform: 'android',
      );

      final results = await service.sendPushToUser(
        schoolId: 'sch-1',
        userId: 'usr-1',
        title: 'Fee Receipt',
        body: 'Payment confirmed',
        data: {'invoiceId': 'inv-1'},
      );

      expect(results, hasLength(1));
      expect(results.first['provider'], 'fcm-v1');
      expect(results.first['status'], 'SENT');
      expect(requests, hasLength(1));
      expect(requests.first['uri'], 'https://fcm.googleapis.com/v1/projects/school-erp-test/messages:send');
      expect(requests.first['headers']['Authorization'], 'Bearer ya29.test-token');
    });
  });

  group('ObjectStorage S3 & Local', () {
    test('S3ObjectStorage signs PUT/GET requests and builds presigned URLs', () async {
      final calls = <String>[];
      final s3 = S3ObjectStorage(
        endpoint: 'https://minio.local:9000',
        bucket: 'school-assets',
        region: 'us-east-1',
        accessKey: 'AKIA_TEST',
        secretKey: 'SECRET_TEST_KEY',
        sender: ({required method, required uri, required headers, body}) async {
          calls.add('$method ${uri.path}');
          expect(headers['authorization'], startsWith('AWS4-HMAC-SHA256'));
          if (method == 'GET') {
            return (statusCode: 200, body: Uint8List.fromList([1, 2, 3]));
          }
          return (statusCode: 200, body: Uint8List(0));
        },
      );

      await s3.putObject('sch-1/logo.png', Uint8List.fromList([1, 2, 3]), contentType: 'image/png');
      final fetched = await s3.getObject('sch-1/logo.png');
      final signed = s3.signedGetUrl('sch-1/logo.png');

      expect(fetched, orderedEquals([1, 2, 3]));
      expect(calls, containsAll(['PUT /school-assets/sch-1/logo.png', 'GET /school-assets/sch-1/logo.png']));
      expect(signed, contains('X-Amz-Algorithm=AWS4-HMAC-SHA256'));
      expect(signed, contains('X-Amz-Signature='));
    });
  });

  group('SqlMigrationRunner', () {
    test('splits SQL statements ignoring comments and quoted semicolons', () {
      const sql = '''
      -- Header comment; ignored
      CREATE TABLE IF NOT EXISTS demo (id INT PRIMARY KEY, note VARCHAR(64) DEFAULT 'a;b');
      /* block; comment */
      ALTER TABLE demo ADD COLUMN label VARCHAR(32);
      ''';
      final statements = SqlMigrationRunner.splitSqlStatements(sql);
      expect(statements, hasLength(2));
      expect(statements[0], contains("DEFAULT 'a;b'"));
      expect(statements[1], startsWith('ALTER TABLE demo'));
      expect(
        SqlMigrationRunner.normalizeMysql8Ddl('ALTER TABLE students ADD INDEX IF NOT EXISTS idx_x (school_id)'),
        'ALTER TABLE students ADD INDEX idx_x (school_id)',
      );
    });
  });

  group('RealtimeHub WebSocket', () {
    test('delivers tenant-scoped events over WebSocket connection', () async {
      final hub = RealtimeHub();
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(() async {
        await hub.close();
        await server.close(force: true);
      });

      unawaited(server.forEach((req) async {
        await hub.attachClient(request: req, schoolId: 'sch-1', userId: 'usr-1', role: 'admin');
      }));

      final ws = await WebSocket.connect('ws://127.0.0.1:${server.port}/api/v1/ws');
      addTearDown(() => ws.close());

      final events = <Map<String, dynamic>>[];
      final sub = ws.listen((raw) {
        events.add(jsonDecode(raw as String) as Map<String, dynamic>);
      });
      addTearDown(sub.cancel);

      await Future<void>.delayed(const Duration(milliseconds: 50));
      await hub.publish(
        eventType: 'workflow_stage_changed',
        schoolId: 'sch-1',
        payload: {'requestId': 'req-42'},
      );
      await Future<void>.delayed(const Duration(milliseconds: 50));

      expect(events.any((e) => e['type'] == 'connected'), isTrue);
      expect(
        events.any((e) => e['type'] == 'workflow_stage_changed' && e['payload']['requestId'] == 'req-42'),
        isTrue,
      );
    });
  });

  group('Production SecurityConfig & Redis Lock', () {
    test('validateStartup rejects dev/placeholder JWT_SECRET and wildcard CORS in production', () {
      final badSecretEnv = DotEnv(includePlatformEnvironment: false)
        ..addAll({
          'APP_ENV': 'production',
          'USE_MYSQL_REPOSITORIES': 'true',
          'JWT_SECRET': 'replace-with-strong-secret-in-production',
          'CORS_ALLOWED_ORIGINS': 'https://erp.example.com',
        });
      expect(() => SecurityConfig.validateStartup(badSecretEnv), throwsStateError);

      final wildcardCorsEnv = DotEnv(includePlatformEnvironment: false)
        ..addAll({
          'APP_ENV': 'production',
          'USE_MYSQL_REPOSITORIES': 'true',
          'JWT_SECRET': 'a-very-strong-random-production-secret-64-chars-minimum-ok',
          'CORS_ALLOWED_ORIGINS': '*',
        });
      expect(() => SecurityConfig.validateStartup(wildcardCorsEnv), throwsStateError);

      final validProdEnv = DotEnv(includePlatformEnvironment: false)
        ..addAll({
          'APP_ENV': 'production',
          'USE_MYSQL_REPOSITORIES': 'true',
          'JWT_SECRET': 'a-very-strong-random-production-secret-64-chars-minimum-ok',
          'CORS_ALLOWED_ORIGINS': 'https://erp.example.com',
        });
      expect(() => SecurityConfig.validateStartup(validProdEnv), returnsNormally);
    });

    test('RedisService acquireLock enforces mutual exclusion when Redis is reachable', () async {
      final env = DotEnv(includePlatformEnvironment: false)
        ..addAll({'REDIS_HOST': '127.0.0.1', 'REDIS_PORT': '6379'});
      final redis = await RedisService.tryConnect(env);
      if (redis == null) return;
      addTearDown(redis.close);

      const key = 'test:lock:scheduler-ci';
      await redis.resetKey(key);
      final token1 = await redis.acquireLock(key, ttlSeconds: 15);
      final token2 = await redis.acquireLock(key, ttlSeconds: 15);
      expect(token1, isNotNull);
      expect(token2, isNull);

      await redis.releaseLock(key, token1!);
      final token3 = await redis.acquireLock(key, ttlSeconds: 15);
      expect(token3, isNotNull);
      await redis.releaseLock(key, token3!);
    });
  });
}
