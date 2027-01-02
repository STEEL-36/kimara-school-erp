import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:responsive_framework/responsive_framework.dart';
import 'package:school_erp_app/l10n/app_localizations.dart';
import 'package:school_erp_app/src/core/auth/user_role.dart';
import 'package:school_erp_app/src/core/navigation/dedicated_role_access.dart';
import 'package:school_erp_app/src/features/enterprise_suite/presentation/staff_material_request_page.dart';
import 'package:school_erp_app/src/services/network/dio_provider.dart';

class _FakeStoreAdapter implements HttpClientAdapter {
  final List<Map<String, dynamic>> reqs = [];

  @override
  void close({bool force = false}) {}

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    if (options.path == '/api/v1/store/items') {
      return ResponseBody.fromString(
        jsonEncode({
          'items': [
            {'id': 'itm-1', 'name': 'A4 Printing Paper', 'quantity': 12},
          ],
        }),
        200,
        headers: {Headers.contentTypeHeader: [Headers.jsonContentType]},
      );
    }
    if (options.path == '/api/v1/store/requisitions' && options.method == 'POST') {
      final raw = options.data as Map<String, dynamic>? ?? const {};
      final created = {
        'id': 'sreq-1',
        'itemName': raw['itemName'] ?? '',
        'quantity': raw['quantity'] ?? 1,
        'department': raw['department'] ?? 'Academics',
        'requestType': raw['requestType'] ?? 'PROCUREMENT',
        'status': 'PROCUREMENT_REQUESTED',
      };
      reqs.add(created);
      return ResponseBody.fromString(
        jsonEncode(created),
        201,
        headers: {Headers.contentTypeHeader: [Headers.jsonContentType]},
      );
    }
    return ResponseBody.fromString(
      jsonEncode({'items': reqs}),
      200,
      headers: {Headers.contentTypeHeader: [Headers.jsonContentType]},
    );
  }
}

void main() {
  test('All staff roles can access /store/request-materials while parents & students cannot', () {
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
      expect(dedicatedRoleAllowsPath(role, '/store/request-materials'), isTrue, reason: role.name);
      expect(
        dedicatedRoleNavLinks(role).any((l) => l.route == '/store/request-materials'),
        isTrue,
        reason: '${role.name} sidebar should include Request Materials',
      );
    }
    expect(dedicatedRoleAllowsPath(UserRole.parent, '/store/request-materials'), isFalse);
    expect(dedicatedRoleAllowsPath(UserRole.student, '/store/request-materials'), isFalse);
  });

  testWidgets('StaffMaterialRequestPage submits custom quantity & non-catalog procurement request', (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final adapter = _FakeStoreAdapter();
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
          home: const Scaffold(body: StaffMaterialRequestPage()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextField, 'Item / Material Name (Required)'),
      'Science Lab Microscopes',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Quantity Required'),
      '10',
    );

    final submitBtn = find.text('Submit Material Request');
    await tester.ensureVisible(submitBtn);
    await tester.pumpAndSettle();
    await tester.tap(submitBtn);
    await tester.pumpAndSettle();

    expect(adapter.reqs, hasLength(1));
    expect(adapter.reqs.single['itemName'], 'Science Lab Microscopes');
    expect(adapter.reqs.single['quantity'], 10);
    expect(find.textContaining('Science Lab Microscopes x10'), findsOneWidget);
  });
}
