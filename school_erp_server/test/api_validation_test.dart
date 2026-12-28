@Tags(['e2e', 'api'])
import 'dart:io';

import 'package:school_erp_server/src/testing/test_fixtures.dart';
import 'package:test/test.dart';

import 'helpers/api_test_harness.dart';

void main() {
  late ApiTestHarness api;

  setUpAll(() async {
    api = await ApiTestHarness.start();
  });

  group('API validation', () {
    test('health endpoints return structured payload', () async {
      final live = await api.get('/health/live');
      expect(live.status, HttpStatus.ok);
      expect(live.json?['status'], 'alive');

      final ready = await api.get('/health/ready');
      expect(ready.status, HttpStatus.ok);
      expect(ready.json?['checks'], isMap);
      expect(ready.json?['timestamp'], isNotEmpty);
    });

    test('students list pagination contract', () async {
      final token = await api.login(TestFixtures.adminAEmail);
      final res = await api.get('/api/v1/students', token: token, query: {'limit': '5', 'offset': '0'});
      expect(res.json?.keys, containsAll(['items', 'total', 'limit', 'offset', 'hasMore']));
    });

    test('invalid student create returns 400', () async {
      final token = await api.login(TestFixtures.adminAEmail);
      final res = await api.post('/api/v1/students', token: token, body: {'firstName': 'OnlyName'});
      expect(res.status, HttpStatus.badRequest);
      expect(res.json?['error'], isNotEmpty);
    });

    test('metrics endpoint returns prometheus text and closes', () async {
      final res = await api.get('/metrics');
      expect(res.status, HttpStatus.ok);
      expect(res.body, contains('erp_http_requests_total'));
    });

    test('responses include request id header', () async {
      final res = await api.get('/health/live');
      expect(res.requestId, isNotEmpty);
    });

    test('unknown route returns 404 JSON', () async {
      final token = await api.login(TestFixtures.adminAEmail);
      final res = await api.get('/api/v1/does-not-exist', token: token);
      expect(res.status, HttpStatus.notFound);
      expect(res.json?['error'], isNotEmpty);
    });
  });
}
