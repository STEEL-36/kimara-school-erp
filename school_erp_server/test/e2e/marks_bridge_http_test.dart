@Tags(['e2e'])
import 'dart:io';

import 'package:school_erp_server/src/models/mark_sheet.dart';
import 'package:school_erp_server/src/repositories/academic_structure_repository.dart';
import 'package:school_erp_server/src/testing/test_fixtures.dart';
import 'package:test/test.dart';

import '../helpers/api_test_harness.dart';

void main() {
  late ApiTestHarness api;

  setUpAll(() async {
    api = await ApiTestHarness.start();
  });

  test('subject teacher submit bridges mark sheet into academic store', () async {
    const assessmentId = 'asm-bridge-debug';
    final token = await api.login('subjectTeacher-a@dello.test');

    await api.post('/api/v1/subject-teacher/assessments', token: token, body: {
      'id': assessmentId,
      'name': 'Bridge debug',
      'subject': 'Mathematics',
      'className': 'Form 1',
      'streamName': 'A',
      'type': 'EXAM',
      'maxMarks': 100,
      'weightPercent': 40,
    });

    await api.post('/api/v1/subject-teacher/marks', token: token, body: {
      'assessmentId': assessmentId,
      'studentId': TestFixtures.studentAId,
      'studentName': 'Amina Juma',
      'score': 80,
      'maxMarks': 100,
    });

    final submit = await api.post('/api/v1/subject-teacher/marks/$assessmentId/submit', token: token);
    expect(submit.status, HttpStatus.ok);

    final sheets = await InMemoryAcademicStructureRepository.shared
        .listMarkSheets(status: MarkSheetStatus.hodPending);
    expect(sheets.where((s) => s.assessmentId == assessmentId), isNotEmpty);

    final hodToken = await api.login('academicStaff-a@dello.test');
    final hodPending = await api.get('/api/v1/academics/marks/pending-hod-approval', token: hodToken);
    expect(hodPending.status, HttpStatus.ok);
    final items = hodPending.json?['items'] as List<dynamic>? ?? [];
    expect(items.where((e) => (e as Map)['assessmentId'] == assessmentId), isNotEmpty);
  });
}
