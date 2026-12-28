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

  group('Academic results pipeline E2E', () {
    test('teacher submit → AM approve → results → report card → parent view', () async {
      final stToken = await api.login('subjectTeacher-a@dello.test');
      const assessmentId = 'asm-e2e-1';

      final asmRes = await api.post('/api/v1/subject-teacher/assessments', token: stToken, body: {
        'id': assessmentId,
        'name': 'Midterm Mathematics',
        'subject': 'Mathematics',
        'className': 'Form 1',
        'streamName': 'A',
        'type': 'EXAM',
        'maxMarks': 100,
        'weightPercent': 40,
      });
      expect(asmRes.status, HttpStatus.created);

      final markRes = await api.post('/api/v1/subject-teacher/marks', token: stToken, body: {
        'assessmentId': assessmentId,
        'studentId': TestFixtures.studentAId,
        'studentName': 'Amina Juma',
        'score': 82,
        'maxMarks': 100,
      });
      expect(markRes.status, HttpStatus.ok);

      final submitRes = await api.post(
        '/api/v1/subject-teacher/marks/$assessmentId/submit',
        token: stToken,
      );
      expect(submitRes.status, HttpStatus.ok);

      final hodToken = await api.login('academicStaff-a@dello.test');
      final hodPendingRes = await api.get('/api/v1/academics/marks/pending-hod-approval', token: hodToken);
      expect(hodPendingRes.status, HttpStatus.ok);
      final hodSheets = hodPendingRes.json?['items'] as List<dynamic>? ?? [];
      expect(hodSheets, isNotEmpty);
      final sheetId = hodSheets.first['id'] as String;

      final hodApproveRes = await api.post('/api/v1/academics/marks/$sheetId/hod-approve', token: hodToken);
      expect(hodApproveRes.status, HttpStatus.ok);

      final amToken = await api.login('academicMaster-a@dello.test');
      final pendingRes = await api.get('/api/v1/academics/marks/pending-approval', token: amToken);
      expect(pendingRes.status, HttpStatus.ok);
      final sheets = pendingRes.json?['items'] as List<dynamic>? ?? [];
      expect(sheets, isNotEmpty);

      final approveRes = await api.post('/api/v1/academics/marks/$sheetId/approve', token: amToken);
      expect(approveRes.status, HttpStatus.ok);

      final resultsRes = await api.post('/api/v1/academics/results/generate', token: amToken, body: {
        'examName': 'Midterm Mathematics',
        'className': 'Form 1',
        'term': 'Term I',
        'streamName': 'A',
      });
      expect(resultsRes.status, HttpStatus.created);

      final rcRes = await api.post('/api/v1/academics/report-cards/generate', token: amToken, body: {
        'className': 'Form 1',
        'term': 'Term I',
        'streamName': 'A',
        'reportType': 'TERM',
      });
      expect(rcRes.status, HttpStatus.created);
      final cardItems = rcRes.json?['items'] as List<dynamic>? ?? [];
      expect(cardItems, isNotEmpty);
      final cardId = cardItems.first['id'] as String;

      final rcSubmitRes = await api.post('/api/v1/academics/report-cards/$cardId/publish', token: amToken);
      expect(rcSubmitRes.status, HttpStatus.ok);
      expect(rcSubmitRes.json?['status'], 'PENDING_HEADMASTER');

      final parentToken = await api.login(TestFixtures.parentAEmail);
      final parentBefore = await api.get(
        '/api/v1/parent/children/${TestFixtures.studentAId}/academics',
        token: parentToken,
      );
      expect(parentBefore.status, HttpStatus.ok);
      final recentBefore = parentBefore.json?['recentResults'] as List<dynamic>? ?? [];
      expect(recentBefore, isEmpty);

      final hmToken = await api.login(TestFixtures.headmasterAEmail);
      final hmApproveRes = await api.post(
        '/api/v1/headmaster/approvals/decide',
        token: hmToken,
        body: {
          'id': 'hm-rc-$cardId',
          'decision': 'APPROVED',
        },
      );
      expect(hmApproveRes.status, HttpStatus.ok);
      final academicsRes = await api.get(
        '/api/v1/parent/children/${TestFixtures.studentAId}/academics',
        token: parentToken,
      );
      expect(academicsRes.status, HttpStatus.ok);
      final recent = academicsRes.json?['recentResults'] as List<dynamic>? ?? [];
      expect(recent, isNotEmpty);
    });
  });
}
