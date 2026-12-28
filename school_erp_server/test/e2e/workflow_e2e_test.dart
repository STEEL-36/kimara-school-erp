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

  group('Workflow E2E', () {
    test('parent can list workflow requests', () async {
      final token = await api.login(TestFixtures.parentAEmail);
      final res = await api.get('/api/v1/workflow/requests', token: token);
      expect(res.status, HttpStatus.ok);
      expect(res.json?['items'], isList);
    });

    test('parent can create leave request', () async {
      final token = await api.login(TestFixtures.parentAEmail);
      final requestId = 'req-e2e-${DateTime.now().millisecondsSinceEpoch}';
      final res = await api.post('/api/v1/workflow/requests', token: token, body: {
        'requestId': requestId,
        'studentId': TestFixtures.studentAId,
        'requesterUserId': 'usr-parent-a',
        'workflowType': 'STUDENT_LEAVE',
      });
      expect(res.status, anyOf(HttpStatus.ok, HttpStatus.conflict));
    });

    test('staff can list workflow routes', () async {
      final token = await api.login(TestFixtures.headmasterAEmail);
      final res = await api.get('/api/v1/workflow/routes', token: token);
      expect(res.status, HttpStatus.ok);
    });

    test('driver cannot approve workflow actions', () async {
      final token = await api.login(TestFixtures.driverAEmail);
      final res = await api.post('/api/v1/workflow/actions', token: token, body: {
        'requestId': 'req-unknown',
        'action': 'APPROVE',
      });
      expect(res.status, anyOf(HttpStatus.forbidden, HttpStatus.badRequest, HttpStatus.notFound));
    });
  });
}
