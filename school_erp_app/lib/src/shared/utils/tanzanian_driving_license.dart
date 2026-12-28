/// Tanzania driving licence helpers.
///
/// Accepted input:
/// - `DL/TZ/12345678`
/// - `DL/TZ/123456789`
/// - `12345678` or `123456789` (normalized to `DL/TZ/...`)
class TanzanianDrivingLicense {
  TanzanianDrivingLicense._();

  static final RegExp _digitsOnly = RegExp(r'\D');
  static final RegExp _validPattern = RegExp(r'^DL/TZ/\d{8,9}$');

  static const formattedExample = 'DL/TZ/12345678';
  static const formattedExampleAlt = 'DL/TZ/123456789';

  static String digitsOnly(String value) => value.replaceAll(_digitsOnly, '');

  static bool isValid(String? value) {
    if (value == null || value.trim().isEmpty) return true;
    return _validPattern.hasMatch(normalize(value));
  }

  static String normalize(String value) {
    final raw = value.trim().toUpperCase();
    final digits = digitsOnly(raw);
    if (digits.length < 8 || digits.length > 9) return raw;
    return 'DL/TZ/$digits';
  }

  static String? normalizeOrNull(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    return normalize(value);
  }
}
