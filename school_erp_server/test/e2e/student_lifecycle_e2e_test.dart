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

  group('Student lifecycle E2E', () {
    test('lists students with pagination metadata', () async {
      final token = await api.login(TestFixtures.adminAEmail);
      final res = await api.get('/api/v1/students', token: token, query: {'limit': '10', 'offset': '0'});
      expect(res.status, HttpStatus.ok);
      expect(res.json?['items'], isList);
      expect(res.json?['total'], isA<int>());
      expect(res.json?['limit'], 10);
    });

    test('registers a new student', () async {
      final token = await api.login(TestFixtures.adminAEmail);
      final res = await api.post('/api/v1/students', token: token, body: {
        'admissionNo': 'ADM-A-E2E-${DateTime.now().millisecondsSinceEpoch}',
        'firstName': 'Neema',
        'lastName': 'Kassim',
        'gender': 'FEMALE',
        'dateOfBirth': '2012-03-15',
        'nationality': 'Tanzanian',
        'className': 'Form 1',
        'streamName': 'B',
        'academicYear': '2026',
        'studentType': 'DAY_SCHOLAR',
        'primaryContact': 'GUARDIAN',
        'guardianPhone': '+255700000099',
      });
      expect(res.status, HttpStatus.created);
      expect(res.json?['id'], isNotEmpty);
      expect(res.json?['schoolId'], TestFixtures.schoolA);
    });

    test('retrieves student profile by id', () async {
      final token = await api.login(TestFixtures.headmasterAEmail);
      final res = await api.get('/api/v1/students/${TestFixtures.studentAId}', token: token);
      expect(res.status, HttpStatus.ok);
      expect(res.json?['admissionNo'], 'ADM-A-001');
    });

    test('driver cannot manage students', () async {
      final token = await api.login(TestFixtures.driverAEmail);
      final res = await api.post('/api/v1/students', token: token, body: {
        'admissionNo': 'ADM-FORBIDDEN',
        'firstName': 'X',
        'lastName': 'Y',
        'className': 'Form 1',
      });
      expect(res.status, HttpStatus.forbidden);
    });
  });
}
