import 'dart:convert';
import 'dart:io';

import 'package:school_erp_server/src/models/erp_role.dart';
import 'package:school_erp_server/src/models/institution.dart';
import 'package:school_erp_server/src/services/enterprise_complete_service.dart';
import 'package:school_erp_server/src/services/rbac_service.dart';
import 'package:school_erp_server/src/tenant/resolve_tenant.dart';

/// HTTP routes for Public Admissions & QR Verification, Student Portal, Alumni/Certificates,
/// LMS Virtual/Forum/Lesson Plans, PTM, Counseling/IEP, Cashless Campus Wallet POS,
/// General Store & Facilities, Guardian Pickups & Parental Consents, Financial Statements/Budgets,
/// Staff Self-Service Leave, and Custom Ad-Hoc Reports.
class EnterpriseCompleteRoutes {
  EnterpriseCompleteRoutes({
    required this.service,
    required this.rbac,
    required this.resolveTenant,
    required this.writeJson,
  });

  final EnterpriseCompleteService service;
  final RbacService rbac;
  final ResolveTenant resolveTenant;
  final WriteJson writeJson;

  Future<bool> handle(HttpRequest request) async {
    final path = request.uri.path;
    final method = request.method.toUpperCase();

    final isPublic = path.startsWith('/api/v1/public/');
    final isEnterprise = isPublic ||
        path.startsWith('/api/v1/admissions/') ||
        path.startsWith('/api/v1/alumni') ||
        path.startsWith('/api/v1/certificates') ||
        path.startsWith('/api/v1/lms/virtual-sessions') ||
        path.startsWith('/api/v1/lms/forum') ||
        path.startsWith('/api/v1/lms/lesson-plans') ||
        path.startsWith('/api/v1/ptm/') ||
        path.startsWith('/api/v1/counseling/') ||
        path.startsWith('/api/v1/wallets') ||
        path.startsWith('/api/v1/store/') ||
        path.startsWith('/api/v1/facilities/') ||
        path.startsWith('/api/v1/security/guardian-pickups') ||
        path.startsWith('/api/v1/parents/consents') ||
        path.startsWith('/api/v1/accounting/budgets') ||
        path.startsWith('/api/v1/accounting/statements') ||
        path.startsWith('/api/v1/accounting/consolidated') ||
        path.startsWith('/api/v1/accounting/periods') ||
        path.startsWith('/api/v1/accounting/assets/depreciate') ||
        path.startsWith('/api/v1/accounting/bank-reconcile') ||
        path.startsWith('/api/v1/accounting/petty-cash') ||
        path.startsWith('/api/v1/accounting/statutory-returns') ||
        path.startsWith('/api/v1/accounting/statutory-eft') ||
        path.startsWith('/api/v1/hr/staff-leave') ||
        path.startsWith('/api/v1/student-portal/') ||
        path.startsWith('/api/v1/reports/custom');
    if (!isEnterprise) return false;

    try {
      // ── 1. Public Unauthenticated Endpoints ────────────────────────────────
      if (path == '/api/v1/public/admissions/apply' && method == 'POST') {
        final data = await _readBody(request);
        final sid = '${data['schoolId'] ?? ''}'.trim();
        final schoolId = sid.isNotEmpty ? sid : Institution.lowerSchoolId;
        writeJson(request.response, HttpStatus.created, await service.submitPublicApplication(schoolId, data));
        return true;
      }
      if (path == '/api/v1/public/admissions/status' && method == 'GET') {
        final code = request.uri.queryParameters['code'] ?? '';
        final item = await service.lookupPublicApplication(code);
        if (item == null) {
          writeJson(request.response, HttpStatus.notFound, {'error': 'Tracking code not found'});
          return true;
        }
        writeJson(request.response, HttpStatus.ok, item);
        return true;
      }
      if (path == '/api/v1/public/verify-document' && method == 'GET') {
        final code = request.uri.queryParameters['code'] ?? '';
        final doc = await service.verifyDocumentByCode(code);
        if (doc == null) {
          writeJson(request.response, HttpStatus.notFound, {'valid': false, 'error': 'Document code not found'});
          return true;
        }
        writeJson(request.response, HttpStatus.ok, {'valid': true, 'document': doc});
        return true;
      }

      // ── Authenticated Endpoints ───────────────────────────────────────────
      final tenant = await resolveTenant(request);
      if (tenant == null) {
        writeJson(request.response, HttpStatus.unauthorized, {'error': 'Unauthorized'});
        return true;
      }
      final schoolId = tenant.activeSchoolId;
      final role = tenant.activeRole;
      final actorId = tenant.userId;
      final actorName = tenant.user.fullName;

      // ── 2. Admissions CRM ─────────────────────────────────────────────────
      if (path == '/api/v1/admissions/applications' && method == 'GET') {
        if (!rbac.canManageAdmissions(role)) {
          writeJson(request.response, HttpStatus.forbidden, {'error': 'Insufficient role'});
          return true;
        }
        writeJson(request.response, HttpStatus.ok, {'items': await service.listApplications(schoolId)});
        return true;
      }
      final admAdvance = RegExp(r'^/api/v1/admissions/applications/([^/]+)/advance$').firstMatch(path);
      if (admAdvance != null && method == 'POST') {
        if (!rbac.canManageAdmissions(role)) {
          writeJson(request.response, HttpStatus.forbidden, {'error': 'Insufficient role'});
          return true;
        }
        final data = await _readBody(request);
        writeJson(
          request.response,
          HttpStatus.ok,
          await service.advanceApplication(schoolId, admAdvance.group(1)!, data),
        );
        return true;
      }

      // ── 3. Alumni & Verifiable Transcripts / Certificates ─────────────────
      if (path == '/api/v1/alumni' && method == 'GET') {
        writeJson(request.response, HttpStatus.ok, {'items': await service.listAlumni(schoolId)});
        return true;
      }
      if (path == '/api/v1/alumni' && method == 'POST') {
        if (!rbac.canManageAdmissions(role)) {
          writeJson(request.response, HttpStatus.forbidden, {'error': 'Insufficient role'});
          return true;
        }
        writeJson(request.response, HttpStatus.created, await service.createAlumni(schoolId, await _readBody(request)));
        return true;
      }
      if (path == '/api/v1/certificates' && method == 'GET') {
        writeJson(request.response, HttpStatus.ok, {'items': await service.listCertificates(schoolId)});
        return true;
      }
      if (path == '/api/v1/certificates' && method == 'POST') {
        if (!rbac.canManageAcademics(role) && !rbac.canManageAdmissions(role)) {
          writeJson(request.response, HttpStatus.forbidden, {'error': 'Insufficient role'});
          return true;
        }
        writeJson(
          request.response,
          HttpStatus.created,
          await service.issueCertificate(schoolId, actorId, await _readBody(request)),
        );
        return true;
      }
      final certPdfMatch = RegExp(r'^/api/v1/certificates/([^/]+)/pdf$').firstMatch(path);
      if (certPdfMatch != null && method == 'GET') {
        final pdf = await service.buildCertificatePdf(schoolId, certPdfMatch.group(1)!);
        request.response.statusCode = HttpStatus.ok;
        request.response.headers.contentType = ContentType('application', 'pdf');
        request.response.headers.set('content-disposition', 'inline; filename="certificate-${certPdfMatch.group(1)}.pdf"');
        request.response.add(pdf);
        await request.response.close();
        return true;
      }

      // ── 4. LMS Virtual Classrooms, Forums & Lesson Plans ──────────────────
      if (path == '/api/v1/lms/virtual-sessions' && method == 'GET') {
        writeJson(request.response, HttpStatus.ok, {'items': await service.listVirtualSessions(schoolId)});
        return true;
      }
      if (path == '/api/v1/lms/virtual-sessions' && method == 'POST') {
        if (!rbac.canAccessAcademics(role)) {
          writeJson(request.response, HttpStatus.forbidden, {'error': 'Insufficient role'});
          return true;
        }
        writeJson(
          request.response,
          HttpStatus.created,
          await service.createVirtualSession(schoolId, actorName, await _readBody(request)),
        );
        return true;
      }
      if (path == '/api/v1/lms/forum' && method == 'GET') {
        writeJson(request.response, HttpStatus.ok, {'items': await service.listForumPosts(schoolId)});
        return true;
      }
      if (path == '/api/v1/lms/forum' && method == 'POST') {
        writeJson(
          request.response,
          HttpStatus.created,
          await service.createForumPost(schoolId, actorId, actorName, role.name, await _readBody(request)),
        );
        return true;
      }
      if (path == '/api/v1/lms/lesson-plans' && method == 'GET') {
        writeJson(request.response, HttpStatus.ok, {'items': await service.listLessonPlans(schoolId)});
        return true;
      }
      if (path == '/api/v1/lms/lesson-plans' && method == 'POST') {
        if (!rbac.canAccessAcademics(role)) {
          writeJson(request.response, HttpStatus.forbidden, {'error': 'Insufficient role'});
          return true;
        }
        writeJson(
          request.response,
          HttpStatus.created,
          await service.upsertLessonPlan(schoolId, actorId, await _readBody(request)),
        );
        return true;
      }

      // ── 5. PTM Scheduler & Counseling / IEP ───────────────────────────────
      if (path == '/api/v1/ptm/slots' && method == 'GET') {
        writeJson(request.response, HttpStatus.ok, {'items': await service.listPtmSlots(schoolId)});
        return true;
      }
      if (path == '/api/v1/ptm/slots' && method == 'POST') {
        if (!rbac.canAccessAcademics(role)) {
          writeJson(request.response, HttpStatus.forbidden, {'error': 'Insufficient role'});
          return true;
        }
        writeJson(
          request.response,
          HttpStatus.created,
          await service.createPtmSlot(schoolId, actorId, actorName, await _readBody(request)),
        );
        return true;
      }
      if (path == '/api/v1/ptm/slots/book' && method == 'POST') {
        writeJson(request.response, HttpStatus.ok, await service.bookPtmSlot(schoolId, actorId, await _readBody(request)));
        return true;
      }
      if (path == '/api/v1/counseling/records' && method == 'GET') {
        if (!rbac.canAccessCounseling(role)) {
          writeJson(request.response, HttpStatus.forbidden, {'error': 'Counselor/Health role required'});
          return true;
        }
        writeJson(request.response, HttpStatus.ok, {'items': await service.listCounselingRecords(schoolId)});
        return true;
      }
      if (path == '/api/v1/counseling/records' && method == 'POST') {
        if (!rbac.canAccessCounseling(role)) {
          writeJson(request.response, HttpStatus.forbidden, {'error': 'Counselor/Health role required'});
          return true;
        }
        writeJson(
          request.response,
          HttpStatus.created,
          await service.createCounselingRecord(schoolId, actorId, await _readBody(request)),
        );
        return true;
      }

      // ── 6. Cashless Campus Wallet & Canteen POS ───────────────────────────
      if (path == '/api/v1/wallets' && method == 'GET') {
        final sid = request.uri.queryParameters['studentId'];
        writeJson(request.response, HttpStatus.ok, {'items': await service.listWallets(schoolId, studentId: sid)});
        return true;
      }
      if (path == '/api/v1/wallets/transactions' && method == 'GET') {
        final sid = request.uri.queryParameters['studentId'];
        writeJson(
          request.response,
          HttpStatus.ok,
          {'items': await service.listWalletTransactions(schoolId, studentId: sid)},
        );
        return true;
      }
      if (path == '/api/v1/wallets/topup' && method == 'POST') {
        if (!rbac.canManageFinance(role) && role != ErpRole.parent) {
          writeJson(request.response, HttpStatus.forbidden, {'error': 'Insufficient role'});
          return true;
        }
        writeJson(request.response, HttpStatus.ok, await service.topUpWallet(schoolId, actorId, await _readBody(request)));
        return true;
      }
      if (path == '/api/v1/wallets/pos-charge' && method == 'POST') {
        if (!rbac.canManageFinance(role) && !rbac.canManageKitchen(role) && !rbac.canManageStore(role) && role != ErpRole.printingOfficer) {
          writeJson(request.response, HttpStatus.forbidden, {'error': 'POS operator role required'});
          return true;
        }
        writeJson(request.response, HttpStatus.ok, await service.chargePosWallet(schoolId, actorId, await _readBody(request)));
        return true;
      }

      // ── 7. General Store & Facilities Maintenance ─────────────────────────
      if (path == '/api/v1/store/items' && method == 'GET') {
        if (!rbac.canRequestMaterials(role)) {
          writeJson(request.response, HttpStatus.forbidden, {'error': 'Staff role required'});
          return true;
        }
        writeJson(request.response, HttpStatus.ok, {'items': await service.listStoreItems(schoolId)});
        return true;
      }
      if (path == '/api/v1/store/items' && method == 'POST') {
        if (!rbac.canManageStore(role)) {
          writeJson(request.response, HttpStatus.forbidden, {'error': 'Storekeeper/Finance role required'});
          return true;
        }
        writeJson(request.response, HttpStatus.created, await service.upsertStoreItem(schoolId, await _readBody(request)));
        return true;
      }
      if (path == '/api/v1/store/requisitions' && method == 'GET') {
        if (!rbac.canRequestMaterials(role)) {
          writeJson(request.response, HttpStatus.forbidden, {'error': 'Staff role required'});
          return true;
        }
        final seeAll = rbac.canAccessStore(role) || rbac.canViewProcurement(role);
        final items = await service.listStoreRequisitions(
          schoolId,
          requestedBy: seeAll ? null : actorId,
        );
        writeJson(request.response, HttpStatus.ok, {'items': items});
        return true;
      }
      if (path == '/api/v1/store/requisitions' && method == 'POST') {
        if (!rbac.canRequestMaterials(role)) {
          writeJson(request.response, HttpStatus.forbidden, {'error': 'Staff role required'});
          return true;
        }
        writeJson(
          request.response,
          HttpStatus.created,
          await service.createStoreRequisition(schoolId, actorId, await _readBody(request)),
        );
        return true;
      }
      if (path == '/api/v1/store/requisitions/approve' && method == 'POST') {
        if (!rbac.canManageStore(role)) {
          writeJson(request.response, HttpStatus.forbidden, {'error': 'Storekeeper/Finance role required'});
          return true;
        }
        writeJson(
          request.response,
          HttpStatus.ok,
          await service.decideStoreRequisition(schoolId, actorId, await _readBody(request)),
        );
        return true;
      }
      if (path == '/api/v1/store/requisitions/convert-to-po' && method == 'POST') {
        if (!rbac.canManageProcurement(role)) {
          writeJson(request.response, HttpStatus.forbidden, {'error': 'Procurement Accountant role required'});
          return true;
        }
        writeJson(
          request.response,
          HttpStatus.created,
          await service.convertRequisitionToPo(schoolId, actorId, await _readBody(request)),
        );
        return true;
      }
      if (path == '/api/v1/facilities/tickets' && method == 'GET') {
        writeJson(request.response, HttpStatus.ok, {'items': await service.listFacilityTickets(schoolId)});
        return true;
      }
      if (path == '/api/v1/facilities/tickets' && method == 'POST') {
        writeJson(
          request.response,
          HttpStatus.created,
          await service.createFacilityTicket(schoolId, actorId, await _readBody(request)),
        );
        return true;
      }
      if (path == '/api/v1/facilities/tickets/status' && method == 'POST') {
        if (!rbac.canManageFacilities(role)) {
          writeJson(request.response, HttpStatus.forbidden, {'error': 'Facilities role required'});
          return true;
        }
        writeJson(
          request.response,
          HttpStatus.ok,
          await service.updateFacilityTicketStatus(schoolId, actorId, await _readBody(request)),
        );
        return true;
      }

      // ── 8. Guardian Gate Pickups & Parental Consents ──────────────────────
      if (path == '/api/v1/security/guardian-pickups' && method == 'GET') {
        writeJson(request.response, HttpStatus.ok, {'items': await service.listGuardianPickups(schoolId)});
        return true;
      }
      if (path == '/api/v1/security/guardian-pickups' && method == 'POST') {
        writeJson(
          request.response,
          HttpStatus.created,
          await service.createGuardianPickup(schoolId, await _readBody(request)),
        );
        return true;
      }
      if (path == '/api/v1/security/guardian-pickups/verify' && method == 'POST') {
        if (!rbac.canManageSecurity(role)) {
          writeJson(request.response, HttpStatus.forbidden, {'error': 'Security role required'});
          return true;
        }
        writeJson(
          request.response,
          HttpStatus.ok,
          await service.verifyGuardianPickup(schoolId, actorId, await _readBody(request)),
        );
        return true;
      }
      if (path == '/api/v1/parents/consents' && method == 'GET') {
        final sid = request.uri.queryParameters['studentId'];
        writeJson(request.response, HttpStatus.ok, {'items': await service.listParentalConsents(schoolId, studentId: sid)});
        return true;
      }
      if (path == '/api/v1/parents/consents' && method == 'POST') {
        writeJson(
          request.response,
          HttpStatus.ok,
          await service.upsertParentalConsent(schoolId, actorId, await _readBody(request)),
        );
        return true;
      }

      // ── 9. Financial Statements, Budgets, Depreciation, Petty Cash & Tax ─
      if (path == '/api/v1/accounting/budgets' && method == 'GET') {
        if (!rbac.canViewAccountingReports(role)) {
          writeJson(request.response, HttpStatus.forbidden, {'error': 'Chief Accountant/Leadership role required'});
          return true;
        }
        writeJson(request.response, HttpStatus.ok, {'items': await service.listBudgets(schoolId)});
        return true;
      }
      if (path == '/api/v1/accounting/budgets' && method == 'POST') {
        if (!rbac.canManageAccountingLedgerAndReconciliation(role)) {
          writeJson(request.response, HttpStatus.forbidden, {'error': 'Chief Accountant role required'});
          return true;
        }
        writeJson(request.response, HttpStatus.created, await service.upsertBudget(schoolId, await _readBody(request)));
        return true;
      }
      if (path == '/api/v1/accounting/statements' && method == 'GET') {
        if (!rbac.canViewAccountingReports(role)) {
          writeJson(request.response, HttpStatus.forbidden, {'error': 'Chief Accountant/Leadership role required'});
          return true;
        }
        writeJson(request.response, HttpStatus.ok, await service.computeFinancialStatements(schoolId));
        return true;
      }
      if (path == '/api/v1/accounting/consolidated' && method == 'GET') {
        if (!rbac.canViewAccountingReports(role) && role != ErpRole.superAdmin && role != ErpRole.institutionDirector) {
          writeJson(request.response, HttpStatus.forbidden, {'error': 'Executive or Chief Accountant role required'});
          return true;
        }
        final idsParam = request.uri.queryParameters['schoolIds'] ?? '';
        final ids = idsParam.split(',').map((s) => s.trim()).where((s) => s.isNotEmpty).toList();
        writeJson(
          request.response,
          HttpStatus.ok,
          await service.computeConsolidatedStatements(schoolIds: ids.isEmpty ? [schoolId] : ids),
        );
        return true;
      }
      if (path == '/api/v1/accounting/periods' && method == 'GET') {
        if (!rbac.canViewAccountingReports(role)) {
          writeJson(request.response, HttpStatus.forbidden, {'error': 'Chief Accountant/Leadership role required'});
          return true;
        }
        writeJson(request.response, HttpStatus.ok, {'items': await service.listFiscalPeriods(schoolId)});
        return true;
      }
      if (path == '/api/v1/accounting/periods/close' && method == 'POST') {
        if (!rbac.canManageAccountingLedgerAndReconciliation(role)) {
          writeJson(request.response, HttpStatus.forbidden, {'error': 'Chief Accountant role required to lock periods'});
          return true;
        }
        final data = await _readBody(request);
        writeJson(
          request.response,
          HttpStatus.ok,
          await service.closeFiscalPeriod(
            schoolId,
            actorId,
            periodKey: '${data['periodKey'] ?? ''}',
            startDate: '${data['startDate'] ?? ''}',
            endDate: '${data['endDate'] ?? ''}',
            notes: data['notes']?.toString(),
          ),
        );
        return true;
      }
      if (path == '/api/v1/accounting/periods/reopen' && method == 'POST') {
        if (!rbac.canManageAccountingLedgerAndReconciliation(role)) {
          writeJson(request.response, HttpStatus.forbidden, {'error': 'Chief Accountant role required to reopen periods'});
          return true;
        }
        final data = await _readBody(request);
        writeJson(
          request.response,
          HttpStatus.ok,
          await service.reopenFiscalPeriod(
            schoolId,
            actorId,
            periodKey: '${data['periodKey'] ?? ''}',
            reason: data['reason']?.toString(),
          ),
        );
        return true;
      }
      if (path == '/api/v1/accounting/assets/depreciate' && method == 'POST') {
        if (!rbac.canManageAccountingLedgerAndReconciliation(role)) {
          writeJson(request.response, HttpStatus.forbidden, {'error': 'Chief Accountant role required'});
          return true;
        }
        writeJson(request.response, HttpStatus.ok, await service.runMonthlyAssetDepreciation(schoolId, actorId));
        return true;
      }
      if (path == '/api/v1/accounting/bank-reconcile' && method == 'GET') {
        if (!rbac.canViewAccountingReports(role)) {
          writeJson(request.response, HttpStatus.forbidden, {'error': 'Chief Accountant/Leadership role required'});
          return true;
        }
        writeJson(
          request.response,
          HttpStatus.ok,
          {'items': await service.listBankReconciliations(schoolId)},
        );
        return true;
      }
      if (path == '/api/v1/accounting/bank-reconcile' && method == 'POST') {
        if (!rbac.canManageAccountingLedgerAndReconciliation(role)) {
          writeJson(request.response, HttpStatus.forbidden, {'error': 'Chief Accountant role required to reconcile accounts'});
          return true;
        }
        writeJson(
          request.response,
          HttpStatus.ok,
          await service.reconcileBankStatement(schoolId, await _readBody(request), actorId: actorId),
        );
        return true;
      }
      if (path == '/api/v1/accounting/petty-cash' && method == 'GET') {
        if (!rbac.canDisbursePettyCash(role) && !rbac.canApprovePettyCash(role) && !rbac.canManageProcurement(role)) {
          writeJson(request.response, HttpStatus.forbidden, {'error': 'Accounting/Cashier role required'});
          return true;
        }
        writeJson(
          request.response,
          HttpStatus.ok,
          {'items': await service.listPettyCashVouchers(schoolId)},
        );
        return true;
      }
      if (path == '/api/v1/accounting/petty-cash' && method == 'POST') {
        if (!rbac.canAccessFinance(role) || role == ErpRole.parent) {
          writeJson(request.response, HttpStatus.forbidden, {'error': 'Staff/Finance role required to request petty cash voucher'});
          return true;
        }
        writeJson(
          request.response,
          HttpStatus.created,
          await service.createPettyCashVoucher(schoolId, actorId, await _readBody(request)),
        );
        return true;
      }
      final pcDecideMatch = RegExp(r'^/api/v1/accounting/petty-cash/([^/]+)/decide$').firstMatch(path);
      if (pcDecideMatch != null && method == 'POST') {
        if (!rbac.canApprovePettyCash(role)) {
          writeJson(request.response, HttpStatus.forbidden, {'error': 'Chief Accountant/Headmaster role required to approve petty cash'});
          return true;
        }
        final data = await _readBody(request);
        writeJson(
          request.response,
          HttpStatus.ok,
          await service.decidePettyCashVoucher(
            schoolId,
            pcDecideMatch.group(1)!,
            actorId,
            approve: data['approve'] == true,
            reason: data['reason']?.toString(),
          ),
        );
        return true;
      }
      final pcDisburseMatch = RegExp(r'^/api/v1/accounting/petty-cash/([^/]+)/disburse$').firstMatch(path);
      if (pcDisburseMatch != null && method == 'POST') {
        if (!rbac.canDisbursePettyCash(role)) {
          writeJson(request.response, HttpStatus.forbidden, {'error': 'Cashier role required to disburse petty cash'});
          return true;
        }
        final data = await _readBody(request);
        writeJson(
          request.response,
          HttpStatus.ok,
          await service.disbursePettyCashVoucher(
            schoolId,
            pcDisburseMatch.group(1)!,
            actorId,
            receiptReference: data['receiptReference']?.toString(),
          ),
        );
        return true;
      }
      if (path == '/api/v1/accounting/statutory-returns' && method == 'GET') {
        if (!rbac.canProcessPayroll(role)) {
          writeJson(request.response, HttpStatus.forbidden, {'error': 'Chief Accountant/HR payroll role required'});
          return true;
        }
        final fmt = request.uri.queryParameters['format'] ?? 'json';
        writeJson(request.response, HttpStatus.ok, await service.statutoryTaxReturn(schoolId, format: fmt));
        return true;
      }
      if (path == '/api/v1/accounting/statutory-eft' && method == 'GET') {
        if (!rbac.canProcessPayroll(role)) {
          writeJson(request.response, HttpStatus.forbidden, {'error': 'Chief Accountant/HR payroll role required'});
          return true;
        }
        final fmt = request.uri.queryParameters['format'] ?? 'json';
        final period = request.uri.queryParameters['period'] ?? DateTime.now().toIso8601String().substring(0, 7);
        writeJson(
          request.response,
          HttpStatus.ok,
          await service.statutoryBankEftSchedule(schoolId, periodLabel: period, format: fmt),
        );
        return true;
      }

      // ── 10. Staff Self-Service Leave, Student Portal & Custom Reports ─────
      if (path == '/api/v1/hr/staff-leave' && method == 'GET') {
        final mineOnly = !rbac.canManageStaffLeave(role);
        writeJson(
          request.response,
          HttpStatus.ok,
          {'items': await service.listStaffLeaveRequests(schoolId, userId: mineOnly ? actorId : null)},
        );
        return true;
      }
      if (path == '/api/v1/hr/staff-leave' && method == 'POST') {
        writeJson(
          request.response,
          HttpStatus.created,
          await service.submitStaffLeaveRequest(schoolId, actorId, actorName, await _readBody(request)),
        );
        return true;
      }
      if (path == '/api/v1/hr/staff-leave/decide' && method == 'POST') {
        if (!rbac.canManageStaffLeave(role)) {
          writeJson(request.response, HttpStatus.forbidden, {'error': 'HR/Headmaster role required'});
          return true;
        }
        writeJson(
          request.response,
          HttpStatus.ok,
          await service.decideStaffLeaveRequest(schoolId, actorId, await _readBody(request)),
        );
        return true;
      }
      if (path == '/api/v1/student-portal/dashboard' && method == 'GET') {
        final sid = (request.uri.queryParameters['studentId'] ?? '').trim();
        final resolvedSid = sid.isNotEmpty ? sid : 'std-lower-001';
        writeJson(
          request.response,
          HttpStatus.ok,
          await service.studentPortalDashboard(schoolId, resolvedSid, actorName),
        );
        return true;
      }
      if (path == '/api/v1/reports/custom' && method == 'POST') {
        writeJson(request.response, HttpStatus.ok, await service.runCustomReport(schoolId, await _readBody(request)));
        return true;
      }
    } on ArgumentError catch (e) {
      writeJson(request.response, HttpStatus.badRequest, {'error': '${e.message}'});
      return true;
    } on StateError catch (e) {
      writeJson(request.response, HttpStatus.badRequest, {'error': e.message});
      return true;
    }
    return false;
  }

  Future<Map<String, dynamic>> _readBody(HttpRequest request) async {
    final body = await utf8.decoder.bind(request).join();
    if (body.trim().isEmpty) return <String, dynamic>{};
    return Map<String, dynamic>.from(jsonDecode(body) as Map);
  }
}
