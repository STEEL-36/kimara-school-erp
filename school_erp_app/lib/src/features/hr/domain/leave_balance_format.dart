/// Canonical leave balance storage used by HR forms and API responses.
Map<String, dynamic> leaveBalanceStorageFromDays({
  required int annual,
  required int sick,
  required int maternity,
  required int compassion,
}) =>
    {
      'annual': _storageEntry(annual),
      'sick': _storageEntry(sick),
      'maternity': _storageEntry(maternity),
      'compassion': _storageEntry(compassion),
    };

Map<String, dynamic> _storageEntry(int entitled) => {
      'entitled': entitled,
      'used': 0,
      'remaining': entitled,
    };

/// Reads entitled days from legacy ints, canonical maps, or API list items.
int leaveEntitledDays(Object? raw, {int fallback = 0}) {
  if (raw is Map) {
    final map = Map<String, dynamic>.from(raw);
    final entitled = map['entitled'];
    if (entitled is num) return entitled.toInt();
    final remaining = map['remaining'];
    if (remaining is num) return remaining.toInt();
    return fallback;
  }
  if (raw is num) return raw.toInt();
  return int.tryParse('$raw') ?? fallback;
}

Map<String, int> leaveDaysFromProfile(Object? raw) {
  if (raw is List) {
    final out = <String, int>{};
    for (final item in raw) {
      if (item is! Map) continue;
      final map = Map<String, dynamic>.from(item);
      final type = (map['leaveType'] ?? '').toString().trim().toLowerCase();
      if (type.isEmpty) continue;
      out[type] = leaveEntitledDays(map, fallback: 0);
    }
    return out;
  }
  if (raw is Map) {
    return raw.map((key, value) => MapEntry(key.toString().toLowerCase(), leaveEntitledDays(value)));
  }
  return {};
}
