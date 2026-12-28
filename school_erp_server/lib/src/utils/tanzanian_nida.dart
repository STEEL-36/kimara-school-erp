/// Tanzanian NIDA (National Identification Number / NIN) helpers.
class TanzanianNida {
  TanzanianNida._();

  static const digitCount = 20;
  static final RegExp _digitsOnly = RegExp(r'\D');

  static String digitsOnly(String value) => value.replaceAll(_digitsOnly, '');

  static bool isValid(String? value) {
    if (value == null || value.trim().isEmpty) return true;
    return digitsOnly(value).length == digitCount;
  }

  static String? format(String value) {
    final digits = digitsOnly(value);
    if (digits.length != digitCount) return null;
    return '${digits.substring(0, 8)}-'
        '${digits.substring(8, 13)}-'
        '${digits.substring(13, 18)}-'
        '${digits.substring(18, 20)}';
  }

  static String normalize(String value) => format(value) ?? value.trim();

  static String? normalizeOrNull(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    return normalize(value);
  }

  static void assertValidField(String fieldName, String? value, {bool required = false}) {
    if (value == null || value.trim().isEmpty) {
      if (required) {
        throw ArgumentError('$fieldName is required');
      }
      return;
    }
    if (!isValid(value)) {
      throw ArgumentError(
        '$fieldName must be a valid Tanzanian NIDA number (20 digits, format YYYYMMDD-XXXXX-XXXXX-XX)',
      );
    }
  }
}
