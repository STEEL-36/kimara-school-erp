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

  group('Headmaster admissions E2E', () {
    test('register merges into SIS and appears in admissions list', () async {
      final token = await api.login(TestFixtures.headmasterAEmail);
      final suffix = DateTime.now().millisecondsSinceEpoch;
      final register = await api.post(
        '/api/v1/headmaster/admissions/register',
        token: token,
        body: {
          'id': 'adm-e2e-$suffix',
          'firstName': 'E2E',
          'lastName': 'Applicant',
          'gender': 'FEMALE',
          'className': 'Form 1',
          'stream': 'A',
          'guardianPhone': '+255700111222',
        },
      );
      expect(register.status, HttpStatus.created);
      expect(register.json?['studentId'], isNotNull);

      final list = await api.get('/api/v1/headmaster/admissions', token: token);
      expect(list.status, HttpStatus.ok);
      final items = list.json?['items'] as List<dynamic>? ?? [];
      expect(
        items.any((item) => (item as Map)['applicantName']?.toString().contains('E2E') == true),
        isTrue,
      );
    });
  });
}
