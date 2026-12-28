/// Regional-indicator flag emoji from ISO 3166-1 alpha-2 (e.g. TZ → 🇹🇿).
String countryFlagEmoji(String isoCode) {
  if (isoCode.length != 2) return '🏳️';
  final upper = isoCode.toUpperCase();
  final a = upper.codeUnitAt(0);
  final b = upper.codeUnitAt(1);
  if (a < 65 || a > 90 || b < 65 || b > 90) return '🏳️';
  return String.fromCharCodes([0x1F1E6 + (a - 65), 0x1F1E6 + (b - 65)]);
}

const otherCountryFlag = '🌐';
