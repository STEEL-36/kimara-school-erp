import 'dart:convert';
import 'dart:io';

import 'package:excel/excel.dart';
import 'package:school_erp_server/src/http/enterprise_suite_routes.dart';
import 'package:school_erp_server/src/services/enterprise_suite_service.dart';
import 'package:school_erp_server/src/services/hr_payroll_engine.dart';
import 'package:school_erp_server/src/services/necta_grading_engine.dart';
import 'package:school_erp_server/src/services/rbac_service.dart';
import 'package:test/test.dart';

void main() {
  group('EnterpriseSuiteService', () {
    test('Library issues, tracks availability, and computes overdue TZS fine on return', () async {
      final svc = EnterpriseSuiteService();
      final book = await svc.addBook('sch-1', {
        'isbn': '978-9987-01-1',
        'title': 'Form Four Physics',
        'author': 'M. Nyerere',
        'totalCopies': 2,
      });

      final loan = await svc.issueBook(
        schoolId: 'sch-1',
        bookId: book['id'] as String,
        borrowerId: 'std-1',
        loanDays: 7,
      );
      final booksAfterIssue = await svc.listBooks('sch-1');
      expect(booksAfterIssue.first['availableCopies'], 1);

      final ret = await svc.returnBook(
        schoolId: 'sch-1',
        loanId: loan['id'] as String,
        dailyFineTzs: 500,
        returnedAt: DateTime.now().toUtc().add(const Duration(days: 10)),
      );
      expect(ret['status'], 'RETURNED');
      expect(ret['overdueDays'], 3);
      expect(ret['fineTzs'], 1500.0);
      expect((await svc.listBooks('sch-1')).first['availableCopies'], 2);
    });

    test('LMS supports materials, assignments, and auto-graded CBT quizzes', () async {
      final svc = EnterpriseSuiteService();
      final mat = await svc.addMaterial('sch-1', 't-1', {
        'className': 'Form 4',
        'subjectName': 'Mathematics',
        'title': 'Quadratic Equations Notes',
      });
      expect(mat['title'], 'Quadratic Equations Notes');

      final asg = await svc.createAssignment('sch-1', 't-1', {
        'className': 'Form 4',
        'subjectName': 'Mathematics',
        'title': 'Homework 1',
        'dueDate': '2026-12-30',
      });
      final sub = await svc.submitAssignment('sch-1', asg['id'] as String, 'std-1', {
        'answerText': 'x = 2 or x = -3',
      });
      expect(sub['status'], 'SUBMITTED');

      final quiz = await svc.createQuiz('sch-1', {
        'className': 'Form 4',
        'subjectName': 'Mathematics',
        'title': 'Algebra Quiz',
        'questions': [
          {'prompt': '2 + 2 = ?', 'correctIndex': 1},
          {'prompt': '3 * 3 = ?', 'correctIndex': 2},
        ],
      });
      final attempt = await svc.submitQuizAttempt(
        schoolId: 'sch-1',
        quizId: quiz['id'] as String,
        studentId: 'std-1',
        answers: [1, 0],
      );
      expect(attempt['correct'], 1);
      expect(attempt['totalQuestions'], 2);
      expect(attempt['score'], 50.0);
    });

    test('NECTA registers candidates, exports XLSX, and imports results', () async {
      final svc = EnterpriseSuiteService();
      await svc.registerNectaCandidate('sch-1', {
        'examLevel': 'CSEE',
        'centerNumber': 'S0101',
        'candidateNumber': 'S0101-0001',
        'studentId': 'std-1',
        'fullName': 'Amina Hassan',
        'gender': 'F',
        'subjects': ['CIV', 'HIST', 'GEO', 'KISW', 'ENGL', 'MATH'],
      });
      final export = await svc.exportNectaRegistration('sch-1', examLevel: 'CSEE', format: 'excel');
      expect(export['fileName'], 'necta-registration-csee.xlsx');
      final decoded = Excel.decodeBytes(base64Decode(export['contentBase64'] as String));
      expect(decoded.sheets.values.first.rows.length, 2);

      final imp = await svc.importNectaResults('sch-1', [
        {'examLevel': 'CSEE', 'candidateNumber': 'S0101-0001', 'division': 'I', 'points': 12},
      ]);
      expect(imp['imported'], 1);
      expect((await svc.listNectaResults('sch-1')).first['division'], 'I');
    });

    test('Telemetry captures biometric, smartcard, and latest GPS positions per vehicle', () async {
      final svc = EnterpriseSuiteService();
      final bio = await svc.recordBiometricCheckIn('sch-1', {'personId': 'std-1', 'direction': 'IN'});
      expect(bio['direction'], 'IN');

      final tap = await svc.recordSmartCardTap('sch-1', {
        'cardUid': 'RFID-99',
        'studentId': 'std-1',
        'terminalType': 'CANTEEN',
        'amountTzs': 2500,
      });
      expect(tap['terminalType'], 'CANTEEN');

      await svc.recordGpsPing('sch-1', {'vehicleId': 'bus-1', 'latitude': -6.79, 'longitude': 39.20, 'speedKmh': 30});
      await svc.recordGpsPing('sch-1', {'vehicleId': 'bus-1', 'latitude': -6.80, 'longitude': 39.21, 'speedKmh': 42});
      final latest = await svc.latestGpsPositions('sch-1');
      expect(latest, hasLength(1));
      expect(latest.first['speedKmh'], 42.0);
    });

    test('Procurement, Assets, and balanced GL journal entries work with validation', () async {
      final svc = EnterpriseSuiteService();
      final po = await svc.createPurchaseOrder('sch-1', 'acc-1', {
        'vendorName': 'Dar Stationery Ltd',
        'items': [
          {'name': 'Exercise Books', 'qty': 100, 'unitCostTzs': 1500},
        ],
      });
      expect(po['totalTzs'], 150000.0);

      final ast = await svc.registerAsset('sch-1', {
        'assetTag': 'AST-001',
        'name': 'School Bus Yutong',
        'purchaseCostTzs': 120000000,
      });
      expect(ast['assetTag'], 'AST-001');

      expect(
        () => svc.postGlJournalEntry('sch-1', 'acc-1', {
          'reference': 'JV-1',
          'lines': [
            {'accountCode': '1000', 'debit': 50000, 'credit': 0},
            {'accountCode': '4000', 'debit': 0, 'credit': 40000},
          ],
        }),
        throwsArgumentError,
      );

      final gl = await svc.postGlJournalEntry('sch-1', 'acc-1', {
        'reference': 'JV-2',
        'description': 'Fee collection',
        'lines': [
          {'accountCode': '1000', 'debit': 50000, 'credit': 0},
          {'accountCode': '4000', 'debit': 0, 'credit': 50000},
        ],
      });
      expect(gl['totalDebit'], 50000.0);
    });
  });

  group('HrPayrollEngine Tanzania statutory contributions', () {
    test('computes HESLB 15% basic deduction plus SDL 3.5%, WCF 0.5%, and NSSF employer 10%', () {
      final engine = HrPayrollEngine();
      final slip = engine.calculate(
        employeeId: 'emp-1',
        employeeName: 'Neema Juma',
        employeeNumber: 'EMP-001',
        basicSalary: 1000000,
        housingAllowance: 200000,
        hasHeslbLoan: true,
      );

      expect(slip.grossSalary, 1200000);
      expect(slip.deductions['heslb'], 150000);
      expect(slip.employerContributions['sdl'], closeTo(42000, 0.01));
      expect(slip.employerContributions['wcf'], closeTo(6000, 0.01));
      expect(slip.employerContributions['nssfEmployer'], closeTo(120000, 0.01));
    });
  });

  group('Hardware Telemetry Device Key & Adapters', () {
    test('X-Device-Key authenticates ZKTeco and Traccar webhook payloads without user JWT', () async {
      final svc = EnterpriseSuiteService();
      final routes = EnterpriseSuiteRoutes(
        service: svc,
        rbac: RbacService(),
        resolveTenant: (_) async => null,
        writeJson: (res, status, data) {
          res.statusCode = status;
          res.headers.contentType = ContentType.json;
          res.write(jsonEncode(data));
          res.close();
        },
        deviceApiKey: 'hw-secret-key-01',
      );
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(server.close);
      server.listen((req) async {
        final handled = await routes.handle(req);
        if (!handled) {
          req.response.statusCode = 404;
          await req.response.close();
        }
      });

      final client = HttpClient();
      addTearDown(() => client.close(force: true));

      // Unauthorized without key
      final rUnauth = await client.postUrl(Uri.parse('http://127.0.0.1:${server.port}/api/v1/telemetry/adapters/zkteco'));
      final resUnauth = await rUnauth.close();
      await resUnauth.drain<void>();
      expect(resUnauth.statusCode, 401);

      // ZKTeco biometric push with X-Device-Key
      final rZk = await client.postUrl(Uri.parse('http://127.0.0.1:${server.port}/api/v1/telemetry/adapters/zkteco?schoolId=sch-1'));
      rZk.headers.set('Content-Type', 'application/json');
      rZk.headers.set('X-Device-Key', 'hw-secret-key-01');
      rZk.write(jsonEncode({'sn': 'ZK-900', 'pin': 'std-1', 'status': '0'}));
      final resZk = await rZk.close();
      final zkBody = jsonDecode(await utf8.decoder.bind(resZk).join()) as Map<String, dynamic>;
      expect(resZk.statusCode, 201);
      expect(zkBody['deviceId'], 'ZK-900');
      expect(zkBody['direction'], 'IN');

      // Traccar GPS push with X-Device-Key
      final rTr = await client.postUrl(Uri.parse('http://127.0.0.1:${server.port}/api/v1/telemetry/adapters/traccar?schoolId=sch-1'));
      rTr.headers.set('Content-Type', 'application/json');
      rTr.headers.set('X-Device-Key', 'hw-secret-key-01');
      rTr.write(jsonEncode({'uniqueId': 'bus-99', 'lat': -6.79, 'lon': 39.21, 'speed': 55}));
      final resTr = await rTr.close();
      final trBody = jsonDecode(await utf8.decoder.bind(resTr).join()) as Map<String, dynamic>;
      expect(resTr.statusCode, 201);
      expect(trBody['vehicleId'], 'bus-99');
      expect(trBody['speedKmh'], 55.0);
    });
  });

  group('Tanzania NECTA Grading Engine & Analytics', () {
    test('computes CSEE best-7 points, ACSEE best-3 principal points, and PSLE average grade', () {
      // CSEE: 9 subjects taken; best 7 = A(1), A(1), B(2), B(2), B(2), C(3), C(3) => 14 pts => Division I
      final cseeDiv1 = NectaGradingEngine.evaluate(
        examLevel: 'CSEE',
        grades: {
          'CIV': 'B',
          'HIST': 'A',
          'GEO': 'B',
          'KISW': 'A',
          'ENGL': 'C',
          'BIO': 'C',
          'MATH': 'B',
          'CHEM': 'D',
          'PHYS': 'F',
        },
      );
      expect(cseeDiv1.points, 14);
      expect(cseeDiv1.division, 'I');
      expect(cseeDiv1.passed, isTrue);

      // ACSEE: 3 principals A(1)+B(2)+C(3) = 6 pts => Division I (S ignored when 3 higher principals exist)
      final acseeDiv1 = NectaGradingEngine.evaluate(
        examLevel: 'ACSEE',
        grades: {'PHYS': 'A', 'CHEM': 'B', 'MATH': 'C', 'GS': 'S'},
      );
      expect(acseeDiv1.points, 6);
      expect(acseeDiv1.division, 'I');

      // PSLE: A(1), B(2), B(2), C(3), B(2) => avg 2 => Grade B
      final psle = NectaGradingEngine.evaluate(
        examLevel: 'PSLE',
        grades: {'KISW': 'A', 'ENGL': 'B', 'MATH': 'B', 'SCIE': 'C', 'SOC': 'B'},
      );
      expect(psle.division, 'B');
      expect(psle.passed, isTrue);
    });

    test('imports NECTA results with auto-calculated division and builds school analytics', () async {
      final svc = EnterpriseSuiteService();
      await svc.saveNectaConfig('sch-1', {
        'examLevel': 'CSEE',
        'centerNumber': 'S0101',
        'centerName': 'Chalinze Secondary',
        'academicYear': '2026',
      });
      await svc.registerNectaCandidate('sch-1', {
        'examLevel': 'CSEE',
        'centerNumber': 'S0101',
        'candidateNumber': 'S0101-0001',
        'studentId': 'std-lower-001',
        'fullName': 'Amina Hassan',
        'subjects': ['CIV', 'HIST', 'GEO', 'KISW', 'ENGL', 'BIO', 'MATH'],
      });
      await svc.submitNectaCaScores('sch-1', {
        'examLevel': 'CSEE',
        'candidateNumber': 'S0101-0001',
        'caScores': {'MATH': 82.0, 'ENGL': 74.0},
      });
      final imp = await svc.importNectaResults('sch-1', [
        {
          'examLevel': 'CSEE',
          'candidateNumber': 'S0101-0001',
          'gradesText': 'CIV:B, HIST:A, GEO:B, KISW:A, ENGL:C, BIO:B, MATH:A',
        },
      ]);
      expect(imp['imported'], 1);
      final saved = (imp['items'] as List).first as Map<String, dynamic>;
      expect(saved['points'], 12);
      expect(saved['division'], 'I');

      final analytics = await svc.getNectaAnalytics('sch-1', examLevel: 'CSEE');
      expect(analytics['registeredCandidates'], 1);
      expect(analytics['resultsPublished'], 1);
      expect(analytics['passRatePct'], 100.0);
      expect((analytics['divisionCounts'] as Map)['I'], 1);

      final stuRes = await svc.listNectaResultsForStudent('sch-1', studentId: 'std-lower-001');
      expect(stuRes.length, 1);
      expect(stuRes.first['division'], 'I');
    });

    test('parses bulk pasted NECTA HTML and CSV rows with automatic division evaluation', () async {
      final svc = EnterpriseSuiteService();
      const rawHtmlAndCsv = '''
<tr><td>S0101/0010</td><td>F</td><td>12</td><td>I</td><td>CIV - 'B' HIST - 'A' GEO - 'B' KISW - 'A' ENGL - 'C' BIO - 'B' MATH - 'A'</td></tr>
S0101-0011, CIV:C, HIST:C, GEO:D, KISW:C, ENGL:C, BIO:D, MATH:C
''';
      final res = await svc.importNectaResults('sch-1', const [], rawText: rawHtmlAndCsv, defaultExamLevel: 'CSEE');
      expect(res['imported'], 2);
      final items = (res['items'] as List).cast<Map<String, dynamic>>();
      expect(items[0]['candidateNumber'], 'S0101-0010');
      expect(items[0]['division'], 'I');
      expect(items[0]['points'], 12);
      expect(items[1]['candidateNumber'], 'S0101-0011');
      expect(items[1]['points'], 23);
      expect(items[1]['division'], 'III');
    });
  });
}
