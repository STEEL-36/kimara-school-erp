import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:responsive_framework/responsive_framework.dart';
import 'package:school_erp_app/l10n/app_localizations.dart';
import 'package:school_erp_app/src/features/headmaster/presentation/headmaster_pages.dart';
import 'package:school_erp_app/src/services/network/dio_provider.dart';

class _FakeHeadmasterDisciplineAdapter implements HttpClientAdapter {
  String expulsionStatus = 'PENDING';
  int decideCalls = 0;

  @override
  void close({bool force = false}) {}

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    if (options.path == '/api/v1/headmaster/discipline/expulsions/exp-1/decide' &&
        options.method == 'POST') {
      decideCalls++;
      final data = options.data as Map<String, dynamic>? ?? const {};
      expulsionStatus = data['approve'] == true ? 'APPROVED' : 'REJECTED';
      return ResponseBody.fromString(
        jsonEncode({'id': 'exp-1', 'status': expulsionStatus}),
        200,
        headers: {Headers.contentTypeHeader: [Headers.jsonContentType]},
      );
    }
    return ResponseBody.fromString(
      jsonEncode({
        'warnings': 2,
        'suspensionsPending': 1,
        'expulsionsPending': expulsionStatus == 'PENDING' ? 1 : 0,
        'investigationReports': 1,
        'expulsions': [
          {
            'id': 'exp-1',
            'studentId': 'stu-1',
            'studentName': 'Khalfan Rashid',
            'summary': 'Disciplinary board recommends expulsion',
            'recommendationDate': '2026-06-01',
            'status': expulsionStatus,
          },
        ],
        'cases': [
          {'id': 'dc-1', 'studentName': 'Khalfan Rashid', 'offence': 'Fighting', 'status': 'OPEN'},
        ],
      }),
      200,
      headers: {Headers.contentTypeHeader: [Headers.jsonContentType]},
    );
  }
}

void main() {
  testWidgets('HeadmasterDisciplinePage shows expulsion recommendations and approves them', (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final adapter = _FakeHeadmasterDisciplineAdapter();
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
          home: const Scaffold(body: HeadmasterDisciplinePage()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('Expulsion Recommendations (1)'), findsOneWidget);
    expect(find.textContaining('Khalfan Rashid · PENDING'), findsOneWidget);

    await tester.tap(find.text('Approve'));
    await tester.pumpAndSettle();

    expect(adapter.decideCalls, 1);
    expect(adapter.expulsionStatus, 'APPROVED');
  });
}
