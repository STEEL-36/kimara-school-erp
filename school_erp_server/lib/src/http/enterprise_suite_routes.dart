import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:school_erp_server/src/models/erp_role.dart';
import 'package:school_erp_server/src/models/institution.dart';
import 'package:school_erp_server/src/realtime/realtime_hub.dart';
import 'package:school_erp_server/src/services/enterprise_suite_service.dart';
import 'package:school_erp_server/src/services/rbac_service.dart';
import 'package:school_erp_server/src/tenant/resolve_tenant.dart';

/// HTTP routes for Library, LMS/Quizzes, NECTA, Hardware/GPS Telemetry, and GL/Procurement/Assets.
class EnterpriseSuiteRoutes {
  EnterpriseSuiteRoutes({
    required this.service,
    required this.rbac,
    required this.resolveTenant,
    required this.writeJson,
    this.realtimeHub,
    this.deviceApiKey,
  });

  final EnterpriseSuiteService service;
  final RbacService rbac;
  final ResolveTenant resolveTenant;
  final WriteJson writeJson;
  final RealtimeHub? realtimeHub;
  final String? deviceApiKey;

  Future<bool> handle(HttpRequest request) async {
    final path = request.uri.path;
    final method = request.method.toUpperCase();
    final matches = path.startsWith('/api/v1/library/') ||
        path.startsWith('/api/v1/lms/') ||
        path.startsWith('/api/v1/academics/necta/') ||
        path.startsWith('/api/v1/telemetry/') ||
        path.startsWith('/api/v1/procurement/') ||
        path.startsWith('/api/v1/assets') ||
        path.startsWith('/api/v1/accounting/');
    if (!matches) return false;

    final expectedKey = deviceApiKey?.trim() ?? '';
    final providedKey = request.headers.value('x-device-key')?.trim() ?? '';
    final isHardwarePush = path.startsWith('/api/v1/telemetry/') &&
        method == 'POST' &&
        expectedKey.isNotEmpty &&
        providedKey == expectedKey;

    final tenant = isHardwarePush ? null : await resolveTenant(request);
    if (!isHardwarePush && tenant == null) {
      writeJson(request.response, HttpStatus.unauthorized, {'error': 'Unauthorized'});
      return true;
    }
    var schoolId = tenant?.activeSchoolId ??
        (request.uri.queryParameters['schoolId'] ?? '').trim();
    if (schoolId.isEmpty) schoolId = Institution.lowerSchoolId;
    final role = tenant?.activeRole ?? ErpRole.securityGuard;
    final actorId = tenant?.userId ?? 'hardware-device';

    try {
      // ── Library ────────────────────────────────────────────────────────────
      if (path == '/api/v1/library/books' && method == 'GET') {
        writeJson(request.response, HttpStatus.ok, {'items': await service.listBooks(schoolId)});
        return true;
      }
      if (path == '/api/v1/library/books' && method == 'POST') {
        if (!rbac.canManageLibrary(role)) {
          writeJson(request.response, HttpStatus.forbidden, {'error': 'Insufficient role'});
          return true;
        }
        final data = await _readBody(request);
        writeJson(request.response, HttpStatus.created, await service.addBook(schoolId, data));
        return true;
      }
      if (path == '/api/v1/library/loans' && method == 'GET') {
        writeJson(request.response, HttpStatus.ok, {'items': await service.listLoans(schoolId)});
        return true;
      }
      if (path == '/api/v1/library/loans/issue' && method == 'POST') {
        final data = await _readBody(request);
        final loan = await service.issueBook(
          schoolId: schoolId,
          bookId: '${data['bookId'] ?? ''}',
          borrowerId: '${data['borrowerId'] ?? ''}',
          borrowerRole: '${data['borrowerRole'] ?? 'student'}',
          loanDays: (data['loanDays'] as num?)?.toInt() ?? 14,
        );
        writeJson(request.response, HttpStatus.created, loan);
        return true;
      }
      if (path == '/api/v1/library/loans/return' && method == 'POST') {
        final data = await _readBody(request);
        final result = await service.returnBook(
          schoolId: schoolId,
          loanId: '${data['loanId'] ?? ''}',
          dailyFineTzs: ((data['dailyFineTzs'] as num?) ?? 500).toDouble(),
        );
        writeJson(request.response, HttpStatus.ok, result);
        return true;
      }

      // ── LMS / E-Learning ───────────────────────────────────────────────────
      if (path == '/api/v1/lms/materials' && method == 'GET') {
        writeJson(request.response, HttpStatus.ok, {'items': await service.listMaterials(schoolId)});
        return true;
      }
      if (path == '/api/v1/lms/materials' && method == 'POST') {
        if (!rbac.canAccessAcademics(role)) {
          writeJson(request.response, HttpStatus.forbidden, {'error': 'Insufficient role'});
          return true;
        }
        final data = await _readBody(request);
        writeJson(request.response, HttpStatus.created, await service.addMaterial(schoolId, actorId, data));
        return true;
      }
      if (path == '/api/v1/lms/assignments' && method == 'GET') {
        writeJson(request.response, HttpStatus.ok, {'items': await service.listAssignments(schoolId)});
        return true;
      }
      if (path == '/api/v1/lms/assignments' && method == 'POST') {
        if (!rbac.canAccessAcademics(role)) {
          writeJson(request.response, HttpStatus.forbidden, {'error': 'Insufficient role'});
          return true;
        }
        final data = await _readBody(request);
        writeJson(request.response, HttpStatus.created, await service.createAssignment(schoolId, actorId, data));
        return true;
      }
      if (path == '/api/v1/lms/submissions' && method == 'POST') {
        final data = await _readBody(request);
        final res = await service.submitAssignment(
          schoolId,
          '${data['assignmentId'] ?? ''}',
          '${data['studentId'] ?? actorId}',
          data,
        );
        writeJson(request.response, HttpStatus.created, res);
        return true;
      }
      if (path == '/api/v1/lms/quizzes' && method == 'GET') {
        writeJson(request.response, HttpStatus.ok, {'items': await service.listQuizzes(schoolId)});
        return true;
      }
      if (path == '/api/v1/lms/quizzes' && method == 'POST') {
        if (!rbac.canAccessAcademics(role)) {
          writeJson(request.response, HttpStatus.forbidden, {'error': 'Insufficient role'});
          return true;
        }
        final data = await _readBody(request);
        writeJson(request.response, HttpStatus.created, await service.createQuiz(schoolId, data));
        return true;
      }
      if (path == '/api/v1/lms/quizzes/attempt' && method == 'POST') {
        final data = await _readBody(request);
        final res = await service.submitQuizAttempt(
          schoolId: schoolId,
          quizId: '${data['quizId'] ?? ''}',
          studentId: '${data['studentId'] ?? actorId}',
          answers: data['answers'] as List<dynamic>? ?? const [],
        );
        writeJson(request.response, HttpStatus.created, res);
        return true;
      }

      // ── NECTA ──────────────────────────────────────────────────────────────
      if (path == '/api/v1/academics/necta/config' && method == 'GET') {
        writeJson(request.response, HttpStatus.ok, {'items': await service.listNectaConfigs(schoolId)});
        return true;
      }
      if (path == '/api/v1/academics/necta/config' && method == 'POST') {
        if (!rbac.canAccessAcademics(role)) {
          writeJson(request.response, HttpStatus.forbidden, {'error': 'Insufficient role'});
          return true;
        }
        final data = await _readBody(request);
        writeJson(request.response, HttpStatus.ok, await service.saveNectaConfig(schoolId, data));
        return true;
      }
      if (path == '/api/v1/academics/necta/candidates' && method == 'GET') {
        final level = request.uri.queryParameters['examLevel'];
        writeJson(request.response, HttpStatus.ok, {'items': await service.listNectaCandidates(schoolId, examLevel: level)});
        return true;
      }
      if (path == '/api/v1/academics/necta/candidates' && method == 'POST') {
        if (!rbac.canAccessAcademics(role)) {
          writeJson(request.response, HttpStatus.forbidden, {'error': 'Insufficient role'});
          return true;
        }
        final data = await _readBody(request);
        writeJson(request.response, HttpStatus.created, await service.registerNectaCandidate(schoolId, data));
        return true;
      }
      if (path == '/api/v1/academics/necta/candidates/sync-class' && method == 'POST') {
        if (!rbac.canAccessAcademics(role)) {
          writeJson(request.response, HttpStatus.forbidden, {'error': 'Insufficient role'});
          return true;
        }
        final data = await _readBody(request);
        writeJson(request.response, HttpStatus.ok, await service.syncNectaCandidatesFromClass(schoolId, data));
        return true;
      }
      if (path == '/api/v1/academics/necta/ca/submit' && method == 'POST') {
        if (!rbac.canAccessAcademics(role)) {
          writeJson(request.response, HttpStatus.forbidden, {'error': 'Insufficient role'});
          return true;
        }
        final data = await _readBody(request);
        writeJson(request.response, HttpStatus.ok, await service.submitNectaCaScores(schoolId, data));
        return true;
      }
      if (path == '/api/v1/academics/necta/export' && method == 'GET') {
        if (!rbac.canAccessAcademics(role)) {
          writeJson(request.response, HttpStatus.forbidden, {'error': 'Insufficient role'});
          return true;
        }
        final level = request.uri.queryParameters['examLevel'] ?? 'CSEE';
        final format = request.uri.queryParameters['format'] ?? 'excel';
        final type = request.uri.queryParameters['type'] ?? 'registration';
        writeJson(
          request.response,
          HttpStatus.ok,
          await service.exportNectaRegistration(schoolId, examLevel: level, format: format, type: type),
        );
        return true;
      }
      if (path == '/api/v1/academics/necta/results/import' && method == 'POST') {
        if (!rbac.canAccessAcademics(role)) {
          writeJson(request.response, HttpStatus.forbidden, {'error': 'Insufficient role'});
          return true;
        }
        final data = await _readBody(request);
        final items = (data['items'] as List<dynamic>? ?? const [])
            .whereType<Map<dynamic, dynamic>>()
            .map((e) => Map<String, dynamic>.from(e))
            .toList();
        final rawText = data['rawText'] as String?;
        final defaultLevel = '${data['examLevel'] ?? 'CSEE'}';
        writeJson(
          request.response,
          HttpStatus.ok,
          await service.importNectaResults(schoolId, items, rawText: rawText, defaultExamLevel: defaultLevel),
        );
        return true;
      }
      if (path == '/api/v1/academics/necta/results' && method == 'GET') {
        writeJson(request.response, HttpStatus.ok, {'items': await service.listNectaResults(schoolId)});
        return true;
      }
      if (path == '/api/v1/academics/necta/student-results' && method == 'GET') {
        final sid = (request.uri.queryParameters['studentId'] ?? '').trim();
        if (role == ErpRole.parent) {
          writeJson(
            request.response,
            HttpStatus.ok,
            {'items': await service.listNectaResultsForStudent(schoolId, studentId: sid, parentUserId: actorId)},
          );
          return true;
        }
        if (role == ErpRole.student) {
          final targetSid = sid.isNotEmpty ? sid : 'std-lower-001';
          writeJson(
            request.response,
            HttpStatus.ok,
            {'items': await service.listNectaResultsForStudent(schoolId, studentId: targetSid)},
          );
          return true;
        }
        if (!rbac.canAccessAcademics(role) &&
            !rbac.canViewAdminDashboard(role) &&
            !rbac.canAccessHeadmaster(role) &&
            !rbac.canAccessSchoolDirector(role)) {
          writeJson(request.response, HttpStatus.forbidden, {'error': 'Insufficient role'});
          return true;
        }
        final items = sid.isNotEmpty
            ? await service.listNectaResultsForStudent(schoolId, studentId: sid)
            : await service.listNectaResults(schoolId);
        writeJson(request.response, HttpStatus.ok, {'items': items});
        return true;
      }
      if (path == '/api/v1/academics/necta/analytics' && method == 'GET') {
        final level = request.uri.queryParameters['examLevel'];
        writeJson(request.response, HttpStatus.ok, await service.getNectaAnalytics(schoolId, examLevel: level));
        return true;
      }

      // ── Hardware & GPS Telemetry ───────────────────────────────────────────
      if (path == '/api/v1/telemetry/biometric/checkin' && method == 'POST') {
        final data = await _readBody(request);
        final targetSchool = '${data['schoolId'] ?? ''}'.trim().isNotEmpty ? '${data['schoolId']}'.trim() : schoolId;
        final saved = await service.recordBiometricCheckIn(targetSchool, data);
        unawaited(
          realtimeHub?.publish(eventType: 'biometric_checkin', schoolId: targetSchool, payload: saved) ??
              Future<void>.value(),
        );
        writeJson(request.response, HttpStatus.created, saved);
        return true;
      }
      if (path == '/api/v1/telemetry/adapters/zkteco' && method == 'POST') {
        final data = await _readBody(request);
        final targetSchool = '${data['schoolId'] ?? ''}'.trim().isNotEmpty ? '${data['schoolId']}'.trim() : schoolId;
        final rawDir = '${data['direction'] ?? data['status'] ?? 'IN'}'.toUpperCase();
        final normalizedDir = (rawDir == '1' || rawDir == 'CHECKOUT' || rawDir == 'OUT') ? 'OUT' : 'IN';
        final saved = await service.recordBiometricCheckIn(targetSchool, {
          'deviceId': '${data['sn'] ?? data['deviceId'] ?? 'zkteco-terminal'}',
          'personId': '${data['pin'] ?? data['userId'] ?? data['personId'] ?? ''}',
          'personType': '${data['personType'] ?? 'STUDENT'}',
          'direction': normalizedDir,
        });
        unawaited(
          realtimeHub?.publish(eventType: 'biometric_checkin', schoolId: targetSchool, payload: saved) ??
              Future<void>.value(),
        );
        writeJson(request.response, HttpStatus.created, saved);
        return true;
      }
      if (path == '/api/v1/telemetry/smartcard/tap' && method == 'POST') {
        final data = await _readBody(request);
        final targetSchool = '${data['schoolId'] ?? ''}'.trim().isNotEmpty ? '${data['schoolId']}'.trim() : schoolId;
        final saved = await service.recordSmartCardTap(targetSchool, data);
        unawaited(
          realtimeHub?.publish(eventType: 'smartcard_tap', schoolId: targetSchool, payload: saved) ??
              Future<void>.value(),
        );
        writeJson(request.response, HttpStatus.created, saved);
        return true;
      }
      if (path == '/api/v1/telemetry/gps/ping' && method == 'POST') {
        final data = await _readBody(request);
        final targetSchool = '${data['schoolId'] ?? ''}'.trim().isNotEmpty ? '${data['schoolId']}'.trim() : schoolId;
        final saved = await service.recordGpsPing(targetSchool, data);
        unawaited(
          realtimeHub?.publish(eventType: 'gps_ping', schoolId: targetSchool, payload: saved) ??
              Future<void>.value(),
        );
        writeJson(request.response, HttpStatus.created, saved);
        return true;
      }
      if (path == '/api/v1/telemetry/adapters/traccar' && method == 'POST') {
        final data = await _readBody(request);
        final targetSchool = '${data['schoolId'] ?? ''}'.trim().isNotEmpty ? '${data['schoolId']}'.trim() : schoolId;
        final saved = await service.recordGpsPing(targetSchool, {
          'vehicleId': '${data['vehicleId'] ?? data['uniqueId'] ?? data['imei'] ?? data['deviceId'] ?? 'bus-1'}',
          'routeId': data['routeId'],
          'latitude': data['latitude'] ?? data['lat'] ?? 0,
          'longitude': data['longitude'] ?? data['lon'] ?? data['lng'] ?? 0,
          'speedKmh': data['speedKmh'] ?? data['speed'] ?? 0,
        });
        unawaited(
          realtimeHub?.publish(eventType: 'gps_ping', schoolId: targetSchool, payload: saved) ??
              Future<void>.value(),
        );
        writeJson(request.response, HttpStatus.created, saved);
        return true;
      }
      if (path == '/api/v1/telemetry/gps/latest' && method == 'GET') {
        writeJson(request.response, HttpStatus.ok, {'items': await service.latestGpsPositions(schoolId)});
        return true;
      }

      // ── Procurement, Vendors, GRNs, Invoices, Vouchers, Assets & GL ────────
      if (path == '/api/v1/procurement/vendors' && method == 'GET') {
        if (!rbac.canViewProcurement(role)) {
          writeJson(request.response, HttpStatus.forbidden, {'error': 'Procurement/Chief Accountant role required'});
          return true;
        }
        writeJson(request.response, HttpStatus.ok, {'items': await service.listVendors(schoolId)});
        return true;
      }
      if (path == '/api/v1/procurement/vendors' && method == 'POST') {
        if (!rbac.canManageProcurement(role)) {
          writeJson(request.response, HttpStatus.forbidden, {'error': 'Procurement Accountant role required'});
          return true;
        }
        writeJson(
          request.response,
          HttpStatus.created,
          await service.upsertVendor(schoolId, actorId, await _readBody(request)),
        );
        return true;
      }
      if (path == '/api/v1/procurement/orders' && method == 'GET') {
        if (!rbac.canViewProcurement(role)) {
          writeJson(request.response, HttpStatus.forbidden, {'error': 'Insufficient role'});
          return true;
        }
        writeJson(request.response, HttpStatus.ok, {'items': await service.listPurchaseOrders(schoolId)});
        return true;
      }
      if (path == '/api/v1/procurement/orders' && method == 'POST') {
        if (!rbac.canManageProcurement(role)) {
          writeJson(request.response, HttpStatus.forbidden, {'error': 'Procurement Accountant role required to create POs'});
          return true;
        }
        final data = await _readBody(request);
        writeJson(request.response, HttpStatus.created, await service.createPurchaseOrder(schoolId, actorId, data));
        return true;
      }
      final poSubmitMatch = RegExp(r'^/api/v1/procurement/orders/([^/]+)/submit$').firstMatch(path);
      if (poSubmitMatch != null && method == 'POST') {
        if (!rbac.canManageProcurement(role)) {
          writeJson(request.response, HttpStatus.forbidden, {'error': 'Procurement Accountant role required'});
          return true;
        }
        writeJson(
          request.response,
          HttpStatus.ok,
          await service.submitPurchaseOrder(schoolId, poSubmitMatch.group(1)!, actorId),
        );
        return true;
      }
      final poDecideMatch = RegExp(r'^/api/v1/procurement/orders/([^/]+)/decide$').firstMatch(path);
      if (poDecideMatch != null && method == 'POST') {
        if (!rbac.canApproveProcurementAndVouchers(role)) {
          writeJson(request.response, HttpStatus.forbidden, {'error': 'Chief Accountant/Leadership role required to approve POs'});
          return true;
        }
        final data = await _readBody(request);
        writeJson(
          request.response,
          HttpStatus.ok,
          await service.decidePurchaseOrder(
            schoolId,
            poDecideMatch.group(1)!,
            actorId,
            approve: data['approve'] == true,
            reason: data['reason']?.toString(),
          ),
        );
        return true;
      }
      if (path == '/api/v1/procurement/grn' && method == 'GET') {
        if (!rbac.canViewProcurement(role)) {
          writeJson(request.response, HttpStatus.forbidden, {'error': 'Insufficient role'});
          return true;
        }
        writeJson(request.response, HttpStatus.ok, {'items': await service.listGrns(schoolId)});
        return true;
      }
      if (path == '/api/v1/procurement/grn' && method == 'POST') {
        if (!rbac.canManageProcurement(role) && !rbac.canManageStore(role)) {
          writeJson(request.response, HttpStatus.forbidden, {'error': 'Procurement Accountant or Storekeeper role required'});
          return true;
        }
        writeJson(
          request.response,
          HttpStatus.created,
          await service.createGrn(schoolId, actorId, await _readBody(request)),
        );
        return true;
      }
      if (path == '/api/v1/procurement/supplier-invoices' && method == 'GET') {
        if (!rbac.canViewProcurement(role)) {
          writeJson(request.response, HttpStatus.forbidden, {'error': 'Insufficient role'});
          return true;
        }
        writeJson(request.response, HttpStatus.ok, {'items': await service.listSupplierInvoices(schoolId)});
        return true;
      }
      if (path == '/api/v1/procurement/supplier-invoices' && method == 'POST') {
        if (!rbac.canManageProcurement(role)) {
          writeJson(request.response, HttpStatus.forbidden, {'error': 'Procurement Accountant role required'});
          return true;
        }
        writeJson(
          request.response,
          HttpStatus.created,
          await service.recordSupplierInvoice(schoolId, actorId, await _readBody(request)),
        );
        return true;
      }
      if (path == '/api/v1/accounting/payment-vouchers' && method == 'GET') {
        if (!rbac.canViewProcurement(role)) {
          writeJson(request.response, HttpStatus.forbidden, {'error': 'Insufficient role'});
          return true;
        }
        writeJson(request.response, HttpStatus.ok, {'items': await service.listPaymentVouchers(schoolId)});
        return true;
      }
      if (path == '/api/v1/accounting/payment-vouchers' && method == 'POST') {
        if (!rbac.canManageProcurement(role)) {
          writeJson(request.response, HttpStatus.forbidden, {'error': 'Procurement Accountant role required to prepare payment vouchers'});
          return true;
        }
        writeJson(
          request.response,
          HttpStatus.created,
          await service.createPaymentVoucher(schoolId, actorId, await _readBody(request)),
        );
        return true;
      }
      final pvDecideMatch = RegExp(r'^/api/v1/accounting/payment-vouchers/([^/]+)/decide$').firstMatch(path);
      if (pvDecideMatch != null && method == 'POST') {
        if (!rbac.canApproveProcurementAndVouchers(role)) {
          writeJson(request.response, HttpStatus.forbidden, {'error': 'Chief Accountant role required to approve payment vouchers'});
          return true;
        }
        final data = await _readBody(request);
        writeJson(
          request.response,
          HttpStatus.ok,
          await service.decidePaymentVoucher(
            schoolId,
            pvDecideMatch.group(1)!,
            actorId,
            approve: data['approve'] == true,
            reason: data['reason']?.toString(),
          ),
        );
        return true;
      }
      final pvPayMatch = RegExp(r'^/api/v1/accounting/payment-vouchers/([^/]+)/pay$').firstMatch(path);
      if (pvPayMatch != null && method == 'POST') {
        if (!rbac.canManageAccountingLedgerAndReconciliation(role)) {
          writeJson(request.response, HttpStatus.forbidden, {'error': 'Chief Accountant role required to authorize payout'});
          return true;
        }
        final data = await _readBody(request);
        writeJson(
          request.response,
          HttpStatus.ok,
          await service.markPaymentVoucherPaid(
            schoolId,
            pvPayMatch.group(1)!,
            actorId,
            payoutReference: data['payoutReference']?.toString(),
          ),
        );
        return true;
      }
      if (path == '/api/v1/assets' && method == 'GET') {
        if (!rbac.canViewProcurement(role) && !rbac.canViewAdminDashboard(role) && !rbac.canAccessStore(role)) {
          writeJson(request.response, HttpStatus.forbidden, {'error': 'Insufficient role'});
          return true;
        }
        writeJson(request.response, HttpStatus.ok, {'items': await service.listAssets(schoolId)});
        return true;
      }
      if (path == '/api/v1/assets' && method == 'POST') {
        if (!rbac.canManageProcurement(role)) {
          writeJson(request.response, HttpStatus.forbidden, {'error': 'Procurement Accountant role required'});
          return true;
        }
        final data = await _readBody(request);
        writeJson(request.response, HttpStatus.created, await service.registerAsset(schoolId, data));
        return true;
      }
      final assetDisposeMatch = RegExp(r'^/api/v1/accounting/assets/([^/]+)/dispose$').firstMatch(path);
      if (assetDisposeMatch != null && method == 'POST') {
        if (!rbac.canManageAccountingLedgerAndReconciliation(role)) {
          writeJson(request.response, HttpStatus.forbidden, {'error': 'Chief Accountant role required to dispose fixed assets'});
          return true;
        }
        final data = await _readBody(request);
        writeJson(
          request.response,
          HttpStatus.ok,
          await service.disposeAsset(schoolId, actorId, assetDisposeMatch.group(1)!, data),
        );
        return true;
      }
      if (path == '/api/v1/accounting/ledger-entries' && method == 'GET') {
        if (!rbac.canViewAccountingReports(role)) {
          writeJson(request.response, HttpStatus.forbidden, {'error': 'Chief Accountant/Leadership role required'});
          return true;
        }
        writeJson(request.response, HttpStatus.ok, {'items': await service.listGlJournalEntries(schoolId)});
        return true;
      }
      if (path == '/api/v1/accounting/ledger-entries' && method == 'POST') {
        if (!rbac.canManageAccountingLedgerAndReconciliation(role)) {
          writeJson(request.response, HttpStatus.forbidden, {'error': 'Chief Accountant role required to post journal entries'});
          return true;
        }
        final data = await _readBody(request);
        writeJson(request.response, HttpStatus.created, await service.postGlJournalEntry(schoolId, actorId, data));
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
