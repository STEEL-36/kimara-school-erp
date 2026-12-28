@Tags(['e2e', 'academic-unit'])
import 'dart:io';

import 'package:school_erp_server/src/testing/test_fixtures.dart';
import 'package:test/test.dart';

import 'helpers/api_test_harness.dart';

void main() {
  late ApiTestHarness api;

  setUpAll(() async {
    api = await ApiTestHarness.start();
  });

  group('Single institution access', () {
    test('admin can read all institution students', () async {
      final token = await api.login(TestFixtures.adminAEmail);
      final res = await api.get('/api/v1/students/${TestFixtures.studentBId}', token: token);
      expect(res.status, HttpStatus.ok);
    });

    test('student list includes lower and secondary students', () async {
      final token = await api.login(TestFixtures.adminAEmail);
      final res = await api.get('/api/v1/students', token: token, query: {'limit': '200'});
      final items = res.json?['items'] as List? ?? [];
      expect(items.length, greaterThanOrEqualTo(2));
    });

    test('search finds students across academic units', () async {
      final token = await api.login(TestFixtures.adminAEmail);
      final res = await api.get('/api/v1/search', token: token, query: {'q': 'baraka'});
      expect(res.status, HttpStatus.ok);
      final items = res.json?['items'] as List? ?? [];
      final studentHits = items.where((e) => (e as Map)['type'] == 'student').toList();
      expect(studentHits, isNotEmpty);
    });

    test('unauthenticated requests are rejected', () async {
      final res = await api.get('/api/v1/students');
      expect(res.status, HttpStatus.unauthorized);
    });

    test('switch-school rejects unassigned target school', () async {
      final token = await api.login(TestFixtures.adminAEmail);
      final res = await api.post(
        '/api/v1/auth/switch-school',
        token: token,
        body: {'schoolId': 'sch-99'},
      );
      expect(res.status, HttpStatus.forbidden);
      expect(res.json?['error'], 'Forbidden');
      expect(res.json?['message'], contains('Not assigned'));
    });
  });
}
