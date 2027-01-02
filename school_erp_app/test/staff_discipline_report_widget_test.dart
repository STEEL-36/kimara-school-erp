import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:responsive_framework/responsive_framework.dart';
import 'package:school_erp_app/l10n/app_localizations.dart';
import 'package:school_erp_app/src/core/auth/user_role.dart';
import 'package:school_erp_app/src/core/navigation/dedicated_role_access.dart';
import 'package:school_erp_app/src/features/discipline/presentation/staff_discipline_report_page.dart';
import 'package:school_erp_app/src/services/network/dio_provider.dart';

class _FakeStaffDisciplineAdapter implements HttpClientAdapter {
  final List<Map<String, dynamic>> reports = [];

  @override
  void close({bool force = false}) {}

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    if (options.path == '/api/v1/discipline/staff-reports/students') {
      return ResponseBody.fromString(
        jsonEncode({
          'items': [
            {
              'id': 'stu-1',
              'admissionNo': 'ADM-101',
              'fullName': 'Neema Bakari',
              'classLabel': 'Standard V A',
            },
          ],
        }),
        200,
        headers: {Headers.contentTypeHeader: [Headers.jsonContentType]},
      );
    }
    if (options.path == '/api/v1/discipline/staff-reports' && options.method == 'POST') {
      final raw = options.data as Map<String, dynamic>? ?? const {};
      final created = {
        'id': 'dc-1',
        'caseNumber': 'DISC-2026-001',
        'studentId': raw['studentId'] ?? '',
        'studentName': raw['studentName'] ?? '',
        'incidentCategory': raw['incidentCategory'] ?? 'MISCONDUCT',
        'incidentDescription': raw['incidentDescription'] ?? '',
        'incidentDate': '2026-06-01',
        'status': 'OPEN',
      };
      reports.add(created);
      return ResponseBody.fromString(
        jsonEncode(created),
        201,
        headers: {Headers.contentTypeHeader: [Headers.jsonContentType]},
      );
    }
    return ResponseBody.fromString(
      jsonEncode({'items': reports}),
      200,
      headers: {Headers.contentTypeHeader: [Headers.jsonContentType]},
    );
  }
}

void main() {
  test('All staff roles can access /discipline/report while parents & students cannot', () {
    const staffRoles = [
      UserRole.driver,
      UserRole.securityGuard,
      UserRole.schoolNurse,
      UserRole.cashier,
      UserRole.procurementAccountant,
      UserRole.chiefAccountant,
      UserRole.hrStaff,
      UserRole.subjectTeacher,
      UserRole.classTeacher,
      UserRole.boardingGuardian,
      UserRole.headChef,
      UserRole.schoolSecretary,
      UserRole.printingOfficer,
    ];
    for (final role in staffRoles) {
      expect(dedicatedRoleAllowsPath(role, '/discipline/report'), isTrue, reason: role.name);
      expect(
        dedicatedRoleNavLinks(role).any((l) => l.route == '/discipline/report'),
        isTrue,
        reason: '${role.name} sidebar should include Report Student Case',
      );
    }
    expect(dedicatedRoleAllowsPath(UserRole.parent, '/discipline/report'), isFalse);
    expect(dedicatedRoleAllowsPath(UserRole.student, '/discipline/report'), isFalse);
  });

  testWidgets('StaffDisciplineReportPage selects student and submits report to Discipline Office', (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final adapter = _FakeStaffDisciplineAdapter();
    final dio = Dio(BaseOptions(baseUrl: 'http://localhost'))..httpClientAdapter = adapter;

    await tester.pumpWidget(
      ProviderScope(
        overrides: [dioProvider.overrideWithValue(dio)],
        child: MaterialApp(
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          builder: (context, child) => ResponsiveBreakpoints.builder(
            child: child!,
            breakpoints: const [
              Breakpoint(start: 0, end: 599, name: MOBILE),
              Breakpoint(start: 600, end: 1023, name: TABLET),
              Breakpoint(start: 1024, end: 1920, name: DESKTOP),
              Breakpoint(start: 1921, end: double.infinity, name: '4K'),
            ],
          ),
          home: const Scaffold(body: StaffDisciplineReportPage()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.textContaining('Neema Bakari'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextField, 'What happened? (Required)'),
      'Damaged bus window latch during afternoon trip',
    );
    final submitBtn = find.text('Submit to Discipline Office');
    await tester.ensureVisible(submitBtn);
    await tester.pumpAndSettle();
    await tester.tap(submitBtn);
    await tester.pumpAndSettle();

    expect(adapter.reports, hasLength(1));
    expect(adapter.reports.single['studentName'], 'Neema Bakari');
    expect(find.textContaining('DISC-2026-001 · Neema Bakari'), findsOneWidget);
  });
}
