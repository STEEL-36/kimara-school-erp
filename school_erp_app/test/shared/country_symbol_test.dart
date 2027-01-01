import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_erp_app/src/shared/utils/country_flags.dart';
import 'package:school_erp_app/src/shared/utils/world_countries.dart';
import 'package:school_erp_app/src/shared/widgets/erp_country_flag_label.dart';

void main() {
  test('countryIsoSymbol and nationalityIsoCode return ISO codes without emoji glyphs', () {
    expect(countryIsoSymbol('tz'), 'TZ');
    expect(countryFlagEmoji('ke'), 'KE');
    expect(nationalityIsoCode('Tanzanian'), 'TZ');
    expect(nationalityIsoCode('Kenya'), 'KE');
    expect(nationalityIsoCode(nationalityOtherOption), isNull);
    expect(otherCountryFlag, 'INTL');
  });

  testWidgets('ErpCountrySymbol renders flag icon + ISO text for countries and globe icon for Other', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              ErpCountrySymbol(isoCode: 'TZ'),
              ErpCountrySymbol(isOther: true),
            ],
          ),
        ),
      ),
    );

    expect(find.byIcon(Icons.outlined_flag_rounded), findsOneWidget);
    expect(find.byIcon(Icons.public_rounded), findsOneWidget);
    expect(find.text('TZ'), findsOneWidget);
  });
}
