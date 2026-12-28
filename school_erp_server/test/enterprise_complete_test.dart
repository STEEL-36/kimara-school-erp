import 'package:test/test.dart';
import 'package:school_erp_server/src/models/erp_role.dart';
import 'package:school_erp_server/src/services/enterprise_complete_service.dart';
import 'package:school_erp_server/src/services/rbac_service.dart';

void main() {
  const schoolId = 'sch-chalinze-lower';

  group('EnterpriseCompleteService', () {
    test('Public Admissions CRM submits, tracks, and advances stages', () async {
      final svc = EnterpriseCompleteService();
      final app = await svc.submitPublicApplication(schoolId, {
        'applicantName': 'Neema Bakari',
        'classApplied': 'Standard II',
        'guardianName': 'Bakari Juma',
        'guardianPhone': '+255712000111',
      });
      expect(app['trackingCode'], startsWith('ADM-'));
      expect(app['stage'], 'APPLIED');

      final lookup = await svc.lookupPublicApplication('${app['trackingCode']}');
      expect(lookup?['applicantName'], 'Neema Bakari');

      final advanced = await svc.advanceApplication(schoolId, '${app['id']}', {
        'stage': 'OFFERED',
        'entranceScore': 88.5,
      });
      expect(advanced['stage'], 'OFFERED');
      expect(advanced['entranceScore'], 88.5);
    });

    test('Alumni & Verifiable Certificates issue checksum, PDF, and public verification', () async {
      final svc = EnterpriseCompleteService();
      final alm = await svc.createAlumni(schoolId, {
        'fullName': 'Salim Kombo',
        'graduationYear': '2024',
        'currentInstitution': 'University of Dar es Salaam',
      });
      expect(alm['fullName'], 'Salim Kombo');

      final cert = await svc.issueCertificate(schoolId, 'adm-1', {
        'studentId': 'std-lower-001',
        'studentName': 'Amina Hassan',
        'documentType': 'TRANSCRIPT',
        'academicYear': '2026',
      });
      expect(cert['verifyCode'], startsWith('CERT-'));
      final verified = await svc.verifyDocumentByCode('${cert['verifyCode']}');
      expect(verified?['checksum'], cert['checksum']);

      final pdf = await svc.buildCertificatePdf(schoolId, '${cert['id']}');
      expect(pdf.length, greaterThan(400));
    });

    test('LMS virtual sessions, forum, lesson plans & PTM/Counseling work', () async {
      final svc = EnterpriseCompleteService();
      final vs = await svc.createVirtualSession(schoolId, 'Teacher Juma', {
        'title': 'Fractions Live Revision',
        'meetingUrl': 'https://meet.jit.si/chalinze-math',
      });
      expect(vs['title'], 'Fractions Live Revision');

      final post = await svc.createForumPost(schoolId, 'usr-1', 'Parent Ali', 'parent', {
        'title': 'Homework Question',
        'body': 'Which page for exercises?',
      });
      expect(post['authorRole'], 'parent');

      final plan = await svc.upsertLessonPlan(schoolId, 'tchr-1', {
        'weekNumber': 4,
        'topic': 'Long Division',
        'status': 'IN_PROGRESS',
      });
      expect(plan['weekNumber'], 4);

      final slot = await svc.createPtmSlot(schoolId, 'tchr-1', 'Ms. Rehema', {'slotDate': '2026-07-02'});
      final booked = await svc.bookPtmSlot(schoolId, 'par-1', {'slotId': slot['id'], 'studentId': 'std-lower-001'});
      expect(booked['status'], 'BOOKED');

      final cns = await svc.createCounselingRecord(schoolId, 'doc-1', {
        'studentId': 'std-lower-001',
        'recordType': 'IEP',
        'confidentialNotes': 'Extra 25% time on written exams.',
      });
      expect(cns['recordType'], 'IEP');
    });

    test('Cashless Campus Wallet enforces spend limits & balances', () async {
      final svc = EnterpriseCompleteService();
      final w = await svc.topUpWallet(schoolId, 'par-1', {
        'studentId': 'std-lower-001',
        'studentName': 'Amina Hassan',
        'amountTzs': 12000,
        'dailyLimitTzs': 5000,
      });
      expect(w['balanceTzs'], 12000);

      expect(
        () => svc.chargePosWallet(schoolId, 'chef-1', {'studentId': 'std-lower-001', 'amountTzs': 8000}),
        throwsStateError,
      );

      final afterPos = await svc.chargePosWallet(schoolId, 'chef-1', {
        'studentId': 'std-lower-001',
        'amountTzs': 3500,
        'description': 'Canteen Lunch',
      });
      expect(afterPos['balanceTzs'], 8500);
    });

    test('Store inventory, requisitions, facilities, pickups, consents, budgets & custom report', () async {
      final svc = EnterpriseCompleteService();
      final item = await svc.upsertStoreItem(schoolId, {'name': 'School Sweater M', 'quantity': 20, 'unitPriceTzs': 25000});
      final req = await svc.createStoreRequisition(schoolId, 'tchr-1', {'itemId': item['id'], 'itemName': 'School Sweater M', 'quantity': 4});
      final issued = await svc.decideStoreRequisition(schoolId, 'store-1', {'requisitionId': req['id'], 'approve': true});
      expect(issued['status'], 'ISSUED');
      final stock = await svc.listStoreItems(schoolId);
      expect(stock.first['quantity'], 16);

      final ticket = await svc.createFacilityTicket(schoolId, 'sec-1', {'title': 'Broken Lab Tap', 'location': 'Chem Lab'});
      final closed = await svc.updateFacilityTicketStatus(schoolId, 'store-1', {'ticketId': ticket['id'], 'status': 'RESOLVED'});
      expect(closed['status'], 'RESOLVED');

      final pickup = await svc.createGuardianPickup(schoolId, {'studentId': 'std-lower-001', 'guardianName': 'Uncle Musa'});
      final released = await svc.verifyGuardianPickup(schoolId, 'guard-1', {'pickupId': pickup['id'], 'pickupOtp': pickup['pickupOtp']});
      expect(released['status'], 'RELEASED');

      final consent = await svc.upsertParentalConsent(schoolId, 'par-1', {'studentId': 'std-lower-001', 'consentType': 'TRIP', 'granted': true});
      expect(consent['granted'], isTrue);

      await svc.upsertBudget(schoolId, {'department': 'Science Lab', 'accountCode': '5100', 'allocatedTzs': 4000000});
      final stmt = await svc.computeFinancialStatements(schoolId);
      expect((stmt['budgetVsActual'] as List).length, 1);

      final leave = await svc.submitStaffLeaveRequest(schoolId, 'tchr-1', 'Teacher Juma', {
        'leaveType': 'ANNUAL',
        'startDate': '2026-08-01',
        'endDate': '2026-08-05',
        'reason': 'Family travel',
      });
      final approved = await svc.decideStaffLeaveRequest(schoolId, 'hr-1', {'leaveId': leave['id'], 'approve': true});
      expect(approved['status'], 'APPROVED');

      final report = await svc.runCustomReport(schoolId, {'dataset': 'store', 'format': 'csv'});
      expect('${report['content'] ?? ''}'.isNotEmpty, isTrue);
    });

    test('RBAC covers new student, librarian & storekeeper roles accurately', () {
      final rbac = RbacService();
      expect(rbac.canAccessStudentPortal(ErpRole.student), isTrue);
      expect(rbac.canManageLibrary(ErpRole.librarian), isTrue);
      expect(rbac.canManageLibrary(ErpRole.student), isFalse);
      expect(rbac.canManageStore(ErpRole.storekeeper), isTrue);
      expect(rbac.canAccessFinance(ErpRole.student), isFalse);
    });
  });
}
