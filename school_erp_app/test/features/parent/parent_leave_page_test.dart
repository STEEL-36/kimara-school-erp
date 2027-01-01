import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:responsive_framework/responsive_framework.dart';
import 'package:school_erp_app/l10n/app_localizations.dart';
import 'package:school_erp_app/src/features/parent/presentation/parent_dedicated_pages.dart';
import 'package:school_erp_app/src/features/parent/providers/parent_provider.dart';

void main() {
  testWidgets('ParentLeavePage renders leave request fields and existing leave stage/gate pass', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          parentLeaveListProvider.overrideWith(
            (ref) async => [
              {
                'id': 'lv-1',
                'reason': 'MEDICAL_APPOINTMENT',
                'departureDate': '2026-06-10',
                'returnDate': '2026-06-12',
                'currentStage': 'boardingGuardianReview',
                'gatePassNumber': 'GP-4411',
                'status': 'APPROVED',
              },
            ],
          ),
        ],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) => ResponsiveBreakpoints.builder(
            child: child!,
            breakpoints: const [
              Breakpoint(start: 0, end: 450, name: MOBILE),
              Breakpoint(start: 451, end: 800, name: TABLET),
              Breakpoint(start: 801, end: double.infinity, name: DESKTOP),
            ],
          ),
          home: const Scaffold(body: ParentLeavePage()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Details / explanation'), findsOneWidget);
    expect(find.text('Person picking up student (Optional)'), findsOneWidget);
    expect(find.text('Medical Appointment'), findsOneWidget);
    expect(find.textContaining('Gate pass: GP-4411'), findsOneWidget);
  });
}
