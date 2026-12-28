/// Heuristics for choosing phone/date form widgets from API or config field keys.
bool isPhoneFieldKey(String key) {
  final k = key.toLowerCase();
  return k.contains('phone') ||
      k.contains('mobile') ||
      k == 'contact' ||
      k.endsWith('tel') ||
      k.contains('whatsapp');
}

bool isDateFieldKey(String key) {
  final k = key.toLowerCase();
  if (k == 'present' || k == 'absent' || k == 'late' || k == 'updatedat') return false;
  return k.contains('date') || k.contains('expiry') || k == 'deadline';
}

String labelizeFormFieldKey(String key) {
  if (key.isEmpty) return key;
  final spaced = key.replaceAllMapped(RegExp(r'([a-z])([A-Z])'), (m) => '${m[1]} ${m[2]}');
  return spaced[0].toUpperCase() + spaced.substring(1);
}
