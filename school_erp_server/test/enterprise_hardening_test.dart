import 'dart:convert';
import 'dart:io';

import 'package:dotenv/dotenv.dart';
import 'package:school_erp_server/src/auth/mfa_service.dart';
import 'package:school_erp_server/src/repositories/student_repository.dart';
import 'package:school_erp_server/src/security/pii_cipher.dart';
import 'package:school_erp_server/src/services/enterprise_complete_service.dart';
import 'package:school_erp_server/src/services/enterprise_suite_service.dart';
import 'package:school_erp_server/src/services/object_storage_service.dart';
import 'package:school_erp_server/src/services/student_service.dart';
import 'package:test/test.dart';

void main() {
  group('PiiCipher & ObjectStorageService', () {
    test('encrypts, decrypts, detects tampering, passes legacy plaintext, and rotates keys', () {
      final k1 = PiiCipher(secret: 'secret-key-version-1', keyVersion: 'k1');
      final k2 = PiiCipher(secret: 'secret-key-version-2', keyVersion: 'k2');

      const nida = '19900101-12345-00001-12';
      final encrypted = k1.encrypt(nida)!;
      expect(encrypted, startsWith('enc:v1:k1:'));
      expect(encrypted, isNot(contains(nida)));
      expect(k1.decrypt(encrypted), nida);
      expect(k1.decrypt('plain-legacy-value'), 'plain-legacy-value');

      // Tampering triggers integrity error.
      final tampered = '${encrypted.substring(0, encrypted.length - 2)}AA';
      expect(() => k1.decrypt(tampered), throwsStateError);

      // Key rotation from k1 -> k2 preserves plaintext.
      final rotated = k1.rotate(encrypted, nextCipher: k2)!;
      expect(rotated, startsWith('enc:v1:k2:'));
      expect(k2.decrypt(rotated), nida);
    });

    test('validates file uploads, blocks unsafe payloads, and persists clean files locally', () async {
      final tmp = await Directory.systemTemp.createTemp('kimara_storage_test_');
      try {
        final env = DotEnv()..addAll({'UPLOAD_STORAGE_DIR': tmp.path});
        final storage = ObjectStorageService(env);
        final studentSvc = StudentService(InMemoryStudentRepository())..bindObjectStorage(storage);

        // Reject Windows PE executable ('MZ') disguised or named .exe.
        await expectLater(
          () => studentSvc.uploadDocument({
            'schoolId': 'sch-1',
            'studentId': 'std-1',
            'fileName': 'virus.exe',
            'fileContent': base64Encode(utf8.encode('MZ\x90\x00')),
          }),
          throwsArgumentError,
        );

        // Reject inline <script> XSS SVG payload.
        await expectLater(
          () => studentSvc.uploadDocument({
            'schoolId': 'sch-1',
            'studentId': 'std-1',
            'fileName': 'avatar.svg',
            'fileContent': base64Encode(utf8.encode('<svg><script>alert(1)</script></svg>')),
          }),
          throwsArgumentError,
        );

        // Accept valid PDF bytes and store under UPLOAD_STORAGE_DIR.
        final pdfBytes = utf8.encode('%PDF-1.4\n1 0 obj\n<<>>\nendobj\ntrailer\n<<>>\n%%EOF');
        final saved = await studentSvc.uploadDocument({
          'schoolId': 'sch-1',
          'studentId': 'std-1',
          'documentType': 'BIRTH_CERTIFICATE',
          'fileName': 'birth_cert.pdf',
          'fileContent': base64Encode(pdfBytes),
        });
        expect(saved['storage']['provider'], 'LOCAL');
        expect(saved['fileUrl'], startsWith('local://sch-1/students/std-1/'));
        final relPath = '${saved['storage']['objectKey']}'.replaceAll('/', Platform.pathSeparator);
        expect(File('${tmp.path}${Platform.pathSeparator}$relPath').existsSync(), isTrue);
      } finally {
        await tmp.delete(recursive: true);
      }
    });
  });

  group('Enterprise Financial Controls & MFA Policy', () {
    test('fiscal period lock blocks GL posting and reopen restores access; computes cash flow & consolidated statements', () async {
      final complete = EnterpriseCompleteService();
      final suite = EnterpriseSuiteService()..bindFiscalPeriodGuard(complete.assertDateInOpenPeriod);

      // Post revenue & asset purchase journals in sch-1 and record in complete service.
      final revEntry = await suite.postGlJournalEntry('sch-1', 'chief-1', {
        'reference': 'FEE-100',
        'description': 'Tuition receipt batch',
        'entryDate': '2026-03-10',
        'lines': [
          {'accountCode': '1010', 'debit': 1500000, 'credit': 0},
          {'accountCode': '4000', 'debit': 0, 'credit': 1500000},
        ],
      });
      complete.recordInMemoryGlEntry(revEntry);

      final expEntry = await suite.postGlJournalEntry('sch-1', 'chief-1', {
        'reference': 'EXP-200',
        'description': 'School utilities',
        'entryDate': '2026-03-12',
        'lines': [
          {'accountCode': '5200', 'debit': 400000, 'credit': 0},
          {'accountCode': '1010', 'debit': 0, 'credit': 400000},
        ],
      });
      complete.recordInMemoryGlEntry(expEntry);

      final sch2Entry = await suite.postGlJournalEntry('sch-2', 'chief-2', {
        'reference': 'FEE-200',
        'description': 'Secondary tuition',
        'entryDate': '2026-03-15',
        'lines': [
          {'accountCode': '1010', 'debit': 2000000, 'credit': 0},
          {'accountCode': '4000', 'debit': 0, 'credit': 2000000},
        ],
      });
      complete.recordInMemoryGlEntry(sch2Entry);

      final st1 = await complete.computeFinancialStatements('sch-1');
      final cf1 = st1['cashFlowStatement'] as Map<String, dynamic>;
      expect(cf1['operatingInflowsTzs'], 1500000);
      expect(cf1['operatingOutflowsTzs'], 400000);
      expect(cf1['netCashChangeTzs'], 1100000);

      final consolidated = await complete.computeConsolidatedStatements(schoolIds: ['sch-1', 'sch-2']);
      final agg = consolidated['consolidated'] as Map<String, dynamic>;
      expect(agg['revenueTzs'], 3500000);
      expect(agg['expensesTzs'], 400000);
      expect(agg['netSurplusTzs'], 3100000);

      // Lock March 2026 -> block backdated GL journal entry in March 2026.
      await complete.closeFiscalPeriod(
        'sch-1',
        'chief-1',
        periodKey: '2026-03',
        startDate: '2026-03-01',
        endDate: '2026-03-31',
      );
      await expectLater(
        () => suite.postGlJournalEntry('sch-1', 'chief-1', {
          'reference': 'BACKDATE-1',
          'description': 'Should fail in locked period',
          'entryDate': '2026-03-25',
          'lines': [
            {'accountCode': '5200', 'debit': 50000, 'credit': 0},
            {'accountCode': '1010', 'debit': 0, 'credit': 50000},
          ],
        }),
        throwsStateError,
      );

      // Reopen allows posting again.
      await complete.reopenFiscalPeriod('sch-1', 'chief-1', periodKey: '2026-03', reason: 'Audit adjustment');
      final okEntry = await suite.postGlJournalEntry('sch-1', 'chief-1', {
        'reference': 'ADJ-1',
        'description': 'Authorized audit entry',
        'entryDate': '2026-03-25',
        'lines': [
          {'accountCode': '5200', 'debit': 50000, 'credit': 0},
          {'accountCode': '1010', 'debit': 0, 'credit': 50000},
        ],
      });
      expect(okEntry['totalDebit'], 50000);
    });

    test('statutory Bank EFT CSV schedule calculates net pay & deductions', () async {
      final complete = EnterpriseCompleteService();
      complete.bindHrEmployeeProvider((_) => [
            {
              'employeeNumber': 'EMP-001',
              'fullName': 'Asha Mwangi',
              'basicSalary': 1000000,
              'profile': {
                'payrollInfo': {'bankName': 'CRDB Bank', 'accountName': 'Asha Mwangi', 'accountNumber': '0150123456'},
              },
            },
          ]);
      final jsonEft = await complete.statutoryBankEftSchedule('sch-1', periodLabel: '2026-06');
      final items = jsonEft['items'] as List<Map<String, dynamic>>;
      expect(items, hasLength(1));
      expect(items.single['nssfEmployeeTzs'], 100000);
      expect(items.single['payeTzs'], 103000);
      expect(items.single['netPayTzs'], 797000);

      final csvEft = await complete.statutoryBankEftSchedule('sch-1', periodLabel: '2026-06', format: 'csv');
      expect(csvEft['format'], 'csv');
      expect('${csvEft['content']}', contains('CRDB Bank'));
      expect('${csvEft['content']}', contains('797000'));
    });

    test('MFA policy marks privileged roles as policy-required', () async {
      final mfa = MfaService(enforcePrivilegedMfa: true);
      final chiefPolicy = await mfa.policyStatus(userId: 'chief-1', roleCodes: ['chiefAccountant']);
      expect(chiefPolicy['mfaPolicyRequired'], isTrue);
      expect(chiefPolicy['enforcePrivilegedMfa'], isTrue);
      expect(chiefPolicy['mfaEnrollmentRecommended'], isTrue);

      final teacherPolicy = await mfa.policyStatus(userId: 't-1', roleCodes: ['subjectTeacher']);
      expect(teacherPolicy['mfaPolicyRequired'], isFalse);
      expect(teacherPolicy['enforcePrivilegedMfa'], isFalse);
    });
  });
}
