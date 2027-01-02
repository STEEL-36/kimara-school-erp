import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:responsive_framework/responsive_framework.dart';
import 'package:school_erp_app/l10n/app_localizations.dart';
import 'package:school_erp_app/src/features/finance/presentation/finance_statements_page.dart';
import 'package:school_erp_app/src/services/network/dio_provider.dart';

class _FakeFinanceAdapter implements HttpClientAdapter {
  @override
  void close({bool force = false}) {}

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final path = options.path;
    Map<String, dynamic> payload = {};
    if (path == '/api/v1/accounting/statements') {
      payload = {
        'incomeStatement': {'revenueTzs': 1250000, 'expensesTzs': 450000, 'netSurplusTzs': 800000},
        'balanceSheet': {'assetsTzs': 2000000, 'liabilitiesTzs': 200000, 'equityTzs': 1800000},
        'cashFlowStatement': {
          'operatingInflowsTzs': 1250000,
          'operatingOutflowsTzs': 450000,
          'investingCashFlowTzs': 0,
          'financingCashFlowTzs': 0,
          'netCashChangeTzs': 800000,
        },
        'trialBalance': {'isBalanced': true, 'totalDebitsTzs': 1700000, 'totalCreditsTzs': 1700000},
        'budgetVsActual': [
          {'department': 'Academics', 'accountCode': '5200', 'allocatedTzs': 600000, 'actualTzs': 450000, 'varianceTzs': 150000},
        ],
      };
    } else if (path == '/api/v1/accounting/periods') {
      payload = {
        'items': [
          {'periodKey': '2026-01', 'startDate': '2026-01-01', 'endDate': '2026-01-31', 'status': 'LOCKED', 'notes': 'Closed'},
        ],
      };
    } else if (path == '/api/v1/finance/ar-aging') {
      payload = {
        'buckets': {'current': 100000, 'days1to30': 50000, 'days31to60': 0, 'days61to90': 0, 'days90Plus': 25000},
        'items': [
          {'studentName': 'Amina Juma', 'invoiceNo': 'INV-101', 'dueDate': '2026-01-05', 'daysOverdue': 120, 'bucket': 'days90Plus', 'balanceTzs': 25000},
        ],
      };
    } else if (path == '/api/v1/finance/cash-closeouts') {
      payload = {'items': []};
    } else if (path == '/api/v1/finance/credits-refunds') {
      payload = {'items': []};
    } else if (path == '/api/v1/accounting/budgets' || path == '/api/v1/finance/accounts') {
      payload = {'items': []};
    }
    return ResponseBody.fromString(
      jsonEncode(payload),
      200,
      headers: {Headers.contentTypeHeader: [Headers.jsonContentType]},
    );
  }
}

void main() {
  testWidgets('FinanceStatementsPage renders statements, cash flow, periods & AR aging tabs', (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final dio = Dio(BaseOptions(baseUrl: 'http://localhost'))..httpClientAdapter = _FakeFinanceAdapter();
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
          home: const Scaffold(body: FinanceStatementsPage()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Financial Statements & Controls'), findsOneWidget);
    expect(find.text('TZS 1250000'), findsOneWidget);
    expect(find.text('Download Bank Payroll EFT CSV'), findsOneWidget);

    await tester.tap(find.text('Periods & Budgets'));
    await tester.pumpAndSettle();
    expect(find.text('2026-01 (2026-01-01 -> 2026-01-31)'), findsOneWidget);
    expect(find.text('Reopen'), findsOneWidget);

    await tester.tap(find.text('AR Aging & Refunds'));
    await tester.pumpAndSettle();
    expect(find.text('Send Overdue Fee Reminders'), findsOneWidget);
    expect(find.textContaining('Amina Juma'), findsOneWidget);
  });
}
