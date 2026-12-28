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

  group('Attendance E2E', () {
    test('class teacher can access class teacher attendance routes', () async {
      final token = await api.login(TestFixtures.classTeacherAEmail);
      final assignment = await api.get('/api/v1/class-teacher/assignment', token: token);
      expect(assignment.status, HttpStatus.ok);
      expect(assignment.json?['className'], 'Form 1');
      expect(assignment.json?['streamName'], 'A');

      final mark = await api.post(
        '/api/v1/class-teacher/attendance',
        token: token,
        body: {'marks': {TestFixtures.studentAId: 'PRESENT'}},
      );
      expect(mark.status, HttpStatus.ok);
      expect(mark.json?['status'], 'saved');
    });

    test('driver cannot mark attendance via academics', () async {
      final token = await api.login(TestFixtures.driverAEmail);
      final res = await api.get('/api/v1/academics/attendance', token: token);
      expect(res.status, anyOf(HttpStatus.forbidden, HttpStatus.notFound, HttpStatus.unauthorized));
    });

    test('per-student marks persist to unified attendance store', () async {
      final token = await api.login(TestFixtures.headmasterAEmail);
      final today = DateTime.now().toIso8601String().substring(0, 10);
      final mark = await api.post(
        '/api/v1/academics/attendance/mark',
        token: token,
        body: {
          'className': 'Form 1',
          'date': today,
          'marks': {
            TestFixtures.studentAId: 'PRESENT',
            TestFixtures.studentBId: 'ABSENT',
          },
        },
      );
      expect(mark.status, HttpStatus.ok);

      final list = await api.get('/api/v1/academics/attendance', token: token);
      expect(list.status, HttpStatus.ok);
      final items = list.json?['items'] as List<dynamic>? ?? [];
      final aggregate = items.cast<Map>().where((e) => e['className'] == 'Form 1' && e['date'] == today);
      expect(aggregate.isNotEmpty, isTrue);
      final row = aggregate.first;
      expect(row['source'], 'attendance_records');
      expect(row['present'], greaterThanOrEqualTo(1));
      expect(row['absent'], greaterThanOrEqualTo(1));
    });
  });
}
