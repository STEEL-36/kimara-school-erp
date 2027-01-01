/// Normalizes an ISO 3166-1 alpha-2 code (e.g. TZ) for vector flag symbols.
String countryIsoSymbol(String? isoCode) {
  final upper = (isoCode ?? '').trim().toUpperCase();
  if (upper.length != 2) return 'INTL';
  final a = upper.codeUnitAt(0);
  final b = upper.codeUnitAt(1);
  if (a < 65 || a > 90 || b < 65 || b > 90) return 'INTL';
  return upper;
}

/// Text symbol code for a country ISO (replaces platform-dependent emoji glyphs).
String countryFlagEmoji(String isoCode) => countryIsoSymbol(isoCode);

const otherCountryFlag = 'INTL';
