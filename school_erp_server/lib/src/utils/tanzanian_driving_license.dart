class TanzanianDrivingLicense {
  TanzanianDrivingLicense._();

  static final RegExp _digitsOnly = RegExp(r'\D');
  static final RegExp _validPattern = RegExp(r'^DL/TZ/\d{8,9}$');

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

  static void assertValidField(String fieldName, String? value, {bool required = false}) {
    if (value == null || value.trim().isEmpty) {
      if (required) throw ArgumentError('$fieldName is required');
      return;
    }
    if (!isValid(value)) {
      throw ArgumentError(
        '$fieldName must be a valid Tanzania driving license (DL/TZ/ followed by 8 or 9 digits)',
      );
    }
  }
}
