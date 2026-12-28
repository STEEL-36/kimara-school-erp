@Tags(['e2e'])
import 'dart:io';

import 'package:school_erp_server/src/testing/test_fixtures.dart';
import 'package:test/test.dart';

import '../helpers/api_test_harness.dart';

void main() {
  late ApiTestHarness api;

  setUpAll(() async {
    api = await ApiTestHarness.start();
  });

  group('Parent portal E2E', () {
    test('parent can login', () async {
      final token = await api.login(TestFixtures.parentAEmail);
      expect(token, isNotEmpty);
    });

    test('parent can list students (scoped)', () async {
      final token = await api.login(TestFixtures.parentAEmail);
      final res = await api.get('/api/v1/students', token: token);
      expect(res.status, HttpStatus.ok);
      expect(res.json?['items'], isList);
    });

    test('parent cannot access audit events', () async {
      final token = await api.login(TestFixtures.parentAEmail);
      final res = await api.get('/api/v1/audit/events', token: token);
      expect(res.status, HttpStatus.forbidden);
    });

    test('parent can create workflow request', () async {
      final token = await api.login(TestFixtures.parentAEmail);
      final res = await api.post('/api/v1/workflow/requests', token: token, body: {
        'requestId': 'parent-req-${DateTime.now().millisecondsSinceEpoch}',
        'studentId': TestFixtures.studentAId,
        'requesterUserId': 'usr-parent-a',
        'workflowType': 'STUDENT_LEAVE',
      });
      expect(res.status, anyOf(HttpStatus.ok, HttpStatus.conflict));
    });
  });
}
