/// Tanzanian NIDA (National Identification Number / NIN) helpers.
///
/// Official NIN is 20 digits, commonly printed as `YYYYMMDD-XXXXX-XXXXX-XX`.
class TanzanianNida {
  TanzanianNida._();

  static const digitCount = 20;
  static const formattedExample = '19850315-00001-00001-12';
  static final RegExp _digitsOnly = RegExp(r'\D');

  static String digitsOnly(String value) => value.replaceAll(_digitsOnly, '');

  static bool isValid(String? value) {
    if (value == null || value.trim().isEmpty) return true;
    return digitsOnly(value).length == digitCount;
  }

  static bool isValidRequired(String? value) {
    if (value == null || value.trim().isEmpty) return false;
    return digitsOnly(value).length == digitCount;
  }

  /// Returns dashed format or null when not exactly 20 digits.
  static String? format(String value) {
    final digits = digitsOnly(value);
    if (digits.length != digitCount) return null;
    return '${digits.substring(0, 8)}-'
        '${digits.substring(8, 13)}-'
        '${digits.substring(13, 18)}-'
        '${digits.substring(18, 20)}';
  }

  /// Normalizes to dashed format; returns trimmed input when invalid length.
  static String normalize(String value) => format(value) ?? value.trim();

  static String? normalizeOrNull(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    return normalize(value);
  }
}
