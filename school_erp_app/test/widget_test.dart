import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/app.dart';
import 'package:school_erp_app/src/core/school/domain/school.dart';
import 'package:school_erp_app/src/core/school/domain/school_context.dart';
import 'package:school_erp_app/src/core/school/providers/school_context_provider.dart';
import 'package:school_erp_app/src/features/authentication/presentation/login_page.dart';
import 'package:school_erp_app/src/features/system_owner/providers/system_owner_provider.dart';
import 'package:school_erp_app/src/features/white_label/providers/white_label_provider.dart';
import 'package:school_erp_app/src/services/network/connectivity_service.dart';

void main() {
  testWidgets('App boots', (WidgetTester tester) async {
    const testContext = SchoolContext(
      school: School(id: 'sch-test', code: 'TEST', name: 'Test School'),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          connectivityServiceProvider.overrideWith((ref) {
            final service = ConnectivityService();
            ref.onDispose(service.dispose);
            return service;
          }),
          schoolContextProvider.overrideWith((ref) async => testContext),
          schoolRuntimeConfigProvider.overrideWith((ref) async => <String, dynamic>{}),
          ssoConfigProvider.overrideWith((ref) async => <String, dynamic>{'enabled': false}),
          tenantResolutionProvider.overrideWith((ref) async => null),
          tenantBootstrapProvider.overrideWith((ref) async {}),
        ],
        child: const SchoolErpApp(),
      ),
    );
    await tester.pump();
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
