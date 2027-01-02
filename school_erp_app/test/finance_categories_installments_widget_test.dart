import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:responsive_framework/responsive_framework.dart';
import 'package:school_erp_app/l10n/app_localizations.dart';
import 'package:school_erp_app/src/core/auth/auth_session.dart';
import 'package:school_erp_app/src/core/auth/user_role.dart';
import 'package:school_erp_app/src/core/navigation/dedicated_role_access.dart';
import 'package:school_erp_app/src/features/authentication/providers/auth_provider.dart';
import 'package:school_erp_app/src/features/finance/presentation/finance_categories_page.dart';
import 'package:school_erp_app/src/features/finance/presentation/finance_payment_page.dart';
import 'package:school_erp_app/src/features/parent/presentation/parent_dedicated_pages.dart';
import 'package:school_erp_app/src/features/students/domain/student_detail.dart';
import 'package:school_erp_app/src/features/students/presentation/widgets/student_finance_assignment_fields.dart';
import 'package:school_erp_app/src/services/network/dio_provider.dart';

class _FakeFeePlanAdapter implements HttpClientAdapter {
  final postedBodies = <Map<String, dynamic>>[];
  final postedPayments = <Map<String, dynamic>>[];

  final List<Map<String, dynamic>> items = [
    {
      'id': 'fee-board-1',
      'name': 'Form I Boarding Tuition',
      'chargeType': 'BOARDING',
      'studentType': 'BOARDING',
      'requiresTransport': false,
      'className': 'Form I',
      'termLabel': 'Annual',
      'amountTzs': 1500000,
      'installmentCount': 3,
      'status': 'ACTIVE',
      'installments': [
        {'label': 'Installment 1/3', 'amount': 500000, 'dueDate': '2026-02-01'},
        {'label': 'Installment 2/3', 'amount': 500000, 'dueDate': '2026-05-01'},
        {'label': 'Installment 3/3', 'amount': 500000, 'dueDate': '2026-08-01'},
      ],
    },
    {
      'id': 'fee-day-1',
      'name': 'Form I Day Tuition',
      'chargeType': 'TUITION',
      'studentType': 'DAY_SCHOLAR',
      'requiresTransport': false,
      'className': 'Form I',
      'termLabel': 'Annual',
      'amountTzs': 900000,
      'installmentCount': 2,
      'status': 'ACTIVE',
      'installments': [
        {'label': 'Installment 1/2', 'amount': 450000, 'dueDate': '2026-02-01'},
        {'label': 'Installment 2/2', 'amount': 450000, 'dueDate': '2026-06-01'},
      ],
    },
    {
      'id': 'fee-trans-1',
      'name': 'Day Scholar Bus Transport',
      'chargeType': 'TRANSPORT',
      'studentType': 'DAY_SCHOLAR',
      'requiresTransport': true,
      'termLabel': 'Term I',
      'amountTzs': 300000,
      'installmentCount': 3,
      'status': 'ACTIVE',
      'installments': [
        {'label': 'Bus Inst 1/3', 'amount': 100000, 'dueDate': '2026-02-01'},
        {'label': 'Bus Inst 2/3', 'amount': 100000, 'dueDate': '2026-03-01'},
        {'label': 'Bus Inst 3/3', 'amount': 100000, 'dueDate': '2026-04-01'},
      ],
    },
  ];

  @override
  void close({bool force = false}) {}

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    if (options.path == '/api/v1/finance/fee-structures' && options.method == 'GET') {
      return ResponseBody.fromString(
        jsonEncode({'items': items}),
        200,
        headers: {Headers.contentTypeHeader: [Headers.jsonContentType]},
      );
    }
    if (options.path == '/api/v1/finance/fee-structures' && options.method == 'POST') {
      final data = Map<String, dynamic>.from(options.data as Map);
      postedBodies.add(data);
      final created = {
        'id': 'fee-created-${items.length + 1}',
        ...data,
        'status': 'ACTIVE',
      };
      items.insert(0, created);
      return ResponseBody.fromString(
        jsonEncode(created),
        201,
        headers: {Headers.contentTypeHeader: [Headers.jsonContentType]},
      );
    }
    if (options.path == '/api/v1/finance/invoices' && options.method == 'GET') {
      return ResponseBody.fromString(
        jsonEncode({
          'items': [
            {
              'id': 'inv-board-1',
              'studentId': 'st-1',
              'studentName': 'Asha Hassan',
              'admissionNo': 'ADM-2026-01',
              'studentType': 'BOARDING',
              'invoiceNo': 'INV-2026-0001-P1',
              'feeCategory': 'BOARDING',
              'installmentLabel': 'Form I Boarding Tuition — Installment 1/3',
              'amountDue': 500000,
              'amountPaid': 0,
              'dueDate': '2026-02-01',
              'status': 'PENDING',
            },
            {
              'id': 'inv-day-1',
              'studentId': 'st-2',
              'studentName': 'Musa Juma',
              'admissionNo': 'ADM-2026-02',
              'studentType': 'DAY_SCHOLAR',
              'invoiceNo': 'INV-2026-0002-P1',
              'feeCategory': 'TUITION',
              'installmentLabel': 'Form I Day Tuition — Installment 1/2',
              'amountDue': 450000,
              'amountPaid': 0,
              'dueDate': '2026-02-01',
              'status': 'PENDING',
            },
            {
              'id': 'inv-trans-1',
              'studentId': 'st-2',
              'studentName': 'Musa Juma',
              'admissionNo': 'ADM-2026-02',
              'studentType': 'DAY_SCHOLAR',
              'invoiceNo': 'INV-2026-0003-P1',
              'feeCategory': 'TRANSPORT',
              'installmentLabel': 'Day Scholar Bus Transport — Bus Inst 1/3',
              'amountDue': 100000,
              'amountPaid': 0,
              'dueDate': '2026-02-01',
              'status': 'PENDING',
            },
          ],
        }),
        200,
        headers: {Headers.contentTypeHeader: [Headers.jsonContentType]},
      );
    }
    if (options.path == '/api/v1/finance/payments' && options.method == 'POST') {
      final data = Map<String, dynamic>.from(options.data as Map);
      postedPayments.add(data);
      return ResponseBody.fromString(
        jsonEncode({'id': 'pay-101', ...data}),
        200,
        headers: {Headers.contentTypeHeader: [Headers.jsonContentType]},
      );
    }
    if (options.path == '/api/v1/parent/children' && options.method == 'GET') {
      return ResponseBody.fromString(
        jsonEncode({
          'items': [
            {'id': 'st-2', 'fullName': 'Musa Juma', 'className': 'Form I'},
          ],
        }),
        200,
        headers: {Headers.contentTypeHeader: [Headers.jsonContentType]},
      );
    }
    if (options.path == '/api/v1/parent/children/st-2/fees' && options.method == 'GET') {
      return ResponseBody.fromString(
        jsonEncode({
          'summary': {
            'totalFeesTzs': 550000,
            'amountPaidTzs': 100000,
            'balanceTzs': 450000,
            'bankControlNumber': '991230004567',
          },
          'invoices': [
            {
              'id': 'inv-trans-1',
              'invoiceNo': 'INV-2026-0003-P1',
              'feeCategory': 'TRANSPORT',
              'installmentLabel': 'Day Scholar Bus Transport — Bus Inst 1/3',
              'amountDue': 100000,
              'amountPaid': 100000,
              'dueDate': '2026-02-01',
              'status': 'PAID',
            },
            {
              'id': 'inv-day-1',
              'invoiceNo': 'INV-2026-0002-P1',
              'feeCategory': 'TUITION',
              'installmentLabel': 'Form I Day Tuition — Installment 1/2',
              'amountDue': 450000,
              'amountPaid': 0,
              'dueDate': '2026-02-01',
              'status': 'PENDING',
            },
          ],
          'payments': [
            {
              'id': 'pay-101',
              'invoiceId': 'inv-trans-1',
              'invoiceNo': 'INV-2026-0003-P1',
              'amount': 100000,
              'method': 'CASH',
              'controlNumber': '991230004567',
              'paidAt': '2026-02-01T09:00:00Z',
            },
          ],
        }),
        200,
        headers: {Headers.contentTypeHeader: [Headers.jsonContentType]},
      );
    }
    return ResponseBody.fromString(
      jsonEncode({'items': []}),
      200,
      headers: {Headers.contentTypeHeader: [Headers.jsonContentType]},
    );
  }
}

Widget _wrapTestApp({
  required Widget child,
  required Dio dio,
  AuthSession? session,
  bool wrapScroll = true,
}) {
  return ProviderScope(
    overrides: [
      dioProvider.overrideWithValue(dio),
      if (session != null) authSessionProvider.overrideWith((ref) => session),
    ],
    child: MaterialApp(
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      builder: (context, inner) => ResponsiveBreakpoints.builder(
        child: inner!,
        breakpoints: const [
          Breakpoint(start: 0, end: 599, name: MOBILE),
          Breakpoint(start: 600, end: 1023, name: TABLET),
          Breakpoint(start: 1024, end: 1920, name: DESKTOP),
          Breakpoint(start: 1921, end: double.infinity, name: '4K'),
        ],
      ),
      home: Scaffold(body: wrapScroll ? SingleChildScrollView(child: child) : child),
    ),
  );
}

void main() {
  const chiefSession = AuthSession(
    userId: 'usr-chief',
    email: 'chief@kimara.tz',
    fullName: 'Chief Accountant',
    roles: {UserRole.chiefAccountant},
    accessToken: 'tok',
    refreshToken: 'ref',
    institutionId: 'sch-1',
    activeRoleCode: 'chiefAccountant',
  );

  testWidgets('FinanceCategoriesPage filters Boarding vs Day vs Transport and allows Chief Accountant to create installment plans', (tester) async {
    tester.view.physicalSize = const Size(1280, 960);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final adapter = _FakeFeePlanAdapter();
    final dio = Dio(BaseOptions(baseUrl: 'http://localhost'))..httpClientAdapter = adapter;

    await tester.pumpWidget(
      _wrapTestApp(
        child: const FinanceCategoriesPage(),
        dio: dio,
        session: chiefSession,
        wrapScroll: false,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Form I Boarding Tuition'), findsOneWidget);
    expect(find.text('Form I Day Tuition'), findsOneWidget);
    expect(find.text('Day Scholar Bus Transport'), findsOneWidget);
    expect(find.text('New Fee / Charge Plan'), findsOneWidget);

    await tester.tap(find.text('Transport Installments'));
    await tester.pumpAndSettle();
    expect(find.text('Day Scholar Bus Transport'), findsOneWidget);
    expect(find.text('Form I Boarding Tuition'), findsNothing);

    await tester.tap(find.text('New Fee / Charge Plan'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextField, 'Plan Name (e.g. Form I Boarding Tuition / Bus Transport)'),
      'Form I Practical Exam Fee',
    );
    await tester.enterText(find.widgetWithText(TextField, 'Total Amount (TZS)'), '120000');
    await tester.enterText(find.widgetWithText(TextField, 'Installments (1–12)'), '2');
    await tester.pumpAndSettle();
    expect(find.textContaining('Installment Breakdown Preview'), findsOneWidget);

    await tester.tap(find.text('Create Plan'));
    await tester.pumpAndSettle();
    expect(adapter.postedBodies.length, 1);
    expect(adapter.postedBodies.first['name'], 'Form I Practical Exam Fee');
    expect(adapter.postedBodies.first['installmentCount'], 2);
  });

  testWidgets('StudentFinanceAssignmentFields auto-matches Day + Transport plans and loads all matching installments', (tester) async {
    tester.view.physicalSize = const Size(1280, 960);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final adapter = _FakeFeePlanAdapter();
    final dio = Dio(BaseOptions(baseUrl: 'http://localhost'))..httpClientAdapter = adapter;
    var capturedCharges = <Map<String, dynamic>>[];

    const dayStudent = StudentDetail(
      id: 'stu-day-1',
      admissionNo: 'ADM-2026-01',
      fullName: 'Musa Juma',
      firstName: 'Musa',
      lastName: 'Juma',
      studentType: 'DAY_SCHOLAR',
      className: 'Form I',
      streamName: 'A',
      academicYear: '2026',
      studentStatus: 'PENDING_ASSIGNMENT',
      academicApprovalStatus: 'ACCEPTED',
      transportApprovalStatus: 'ACCEPTED',
      transportRequired: true,
      boardingApprovalStatus: 'NOT_APPLICABLE',
      financeApprovalStatus: 'PENDING',
    );

    await tester.pumpWidget(
      _wrapTestApp(
        dio: dio,
        session: chiefSession,
        child: StudentFinanceAssignmentFields(
          student: dayStudent,
          onChargesChanged: (charges) => capturedCharges = charges,
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Only Day Tuition & Day Transport match (not Form I Boarding Tuition)
    expect(find.text('Load All Matching Plans (2)'), findsOneWidget);
    expect(find.textContaining('Form I Day Tuition'), findsOneWidget);
    expect(find.textContaining('Day Scholar Bus Transport'), findsOneWidget);
    expect(find.textContaining('Form I Boarding Tuition'), findsNothing);

    await tester.tap(find.text('Load All Matching Plans (2)'));
    await tester.pumpAndSettle();

    expect(capturedCharges.length, 2);
    expect(capturedCharges[0]['label'], 'Form I Day Tuition');
    expect((capturedCharges[0]['installments'] as List).length, 2);
    expect(capturedCharges[1]['label'], 'Day Scholar Bus Transport');
    expect((capturedCharges[1]['installments'] as List).length, 3);
  });

  testWidgets('FinancePaymentPage lets Cashier search by name or admission number and pay specific Day/Boarding/Transport installment', (tester) async {
    tester.view.physicalSize = const Size(1280, 960);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final adapter = _FakeFeePlanAdapter();
    final dio = Dio(BaseOptions(baseUrl: 'http://localhost'))..httpClientAdapter = adapter;
    const cashierSession = AuthSession(
      userId: 'usr-cashier',
      email: 'cashier@kimara.tz',
      fullName: 'Front Cashier',
      roles: {UserRole.cashier},
      accessToken: 'tok',
      refreshToken: 'ref',
      institutionId: 'sch-1',
      activeRoleCode: 'cashier',
    );

    final router = GoRouter(
      initialLocation: '/finance/payments',
      routes: [
        GoRoute(
          path: '/finance/payments',
          builder: (_, __) => const Scaffold(body: FinancePaymentPage()),
        ),
        GoRoute(
          path: '/finance/receipt/:id',
          builder: (_, state) => Scaffold(body: Text('Receipt ${state.pathParameters['id']}')),
        ),
      ],
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          dioProvider.overrideWithValue(dio),
          authSessionProvider.overrideWith((ref) => cashierSession),
        ],
        child: MaterialApp.router(
          routerConfig: router,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          builder: (context, inner) => ResponsiveBreakpoints.builder(
            child: inner!,
            breakpoints: const [
              Breakpoint(start: 0, end: 599, name: MOBILE),
              Breakpoint(start: 600, end: 1023, name: TABLET),
              Breakpoint(start: 1024, end: 1920, name: DESKTOP),
              Breakpoint(start: 1921, end: double.infinity, name: '4K'),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Filter by student admission number
    await tester.enterText(
      find.widgetWithText(TextField, 'Search Student Name or Admission No.'),
      'ADM-2026-02',
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('Musa Juma'), findsWidgets);
    expect(find.textContaining('Asha Hassan'), findsNothing);

    // Filter to Transport installment only
    await tester.tap(find.widgetWithText(ChoiceChip, 'Transport'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Bus Inst 1/3'), findsOneWidget);
    expect(find.textContaining('Day Tuition'), findsNothing);

    // Select transport installment card and enter partial payment amount
    await tester.tap(find.textContaining('Bus Inst 1/3'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextFormField, 'Amount (TZS)'), '60000');
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(FilledButton, 'Save & print receipt'));
    await tester.pumpAndSettle();

    expect(adapter.postedPayments.length, 1);
    expect(adapter.postedPayments.first['invoiceId'], 'inv-trans-1');
    expect(adapter.postedPayments.first['amount'], 60000.0);
    expect(find.text('Receipt inv-trans-1'), findsOneWidget);
  });

  testWidgets('ParentFeesPage shows invoices and receipt links and Parent role allows /finance/receipt', (tester) async {
    expect(dedicatedRoleAllowsPath(UserRole.parent, '/finance/receipt/inv-trans-1'), isTrue);
    expect(dedicatedRoleAllowsPath(UserRole.parent, '/finance/invoices'), isTrue);

    tester.view.physicalSize = const Size(1280, 960);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final adapter = _FakeFeePlanAdapter();
    final dio = Dio(BaseOptions(baseUrl: 'http://localhost'))..httpClientAdapter = adapter;
    const parentSession = AuthSession(
      userId: 'usr-parent',
      email: 'parent@kimara.tz',
      fullName: 'Parent User',
      roles: {UserRole.parent},
      accessToken: 'tok',
      refreshToken: 'ref',
      institutionId: 'sch-1',
      activeRoleCode: 'parent',
    );

    await tester.pumpWidget(
      _wrapTestApp(
        child: const ParentFeesPage(),
        dio: dio,
        session: parentSession,
        wrapScroll: false,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('991230004567'), findsOneWidget);
    expect(find.text('Day Scholar Bus Transport — Bus Inst 1/3'), findsOneWidget);
    expect(find.text('Form I Day Tuition — Installment 1/2'), findsOneWidget);
    expect(find.text('Official Payment Receipts'), findsOneWidget);
    expect(find.text('Receipt'), findsOneWidget);
    expect(find.text('View / PDF'), findsOneWidget);
  });
}
