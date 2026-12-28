import 'package:school_erp_server/src/models/hr_models.dart';

/// Canonical stored shape per leave type:
/// `{ "annual": { "entitled": 28, "used": 0, "remaining": 28 }, ... }`
Map<String, dynamic> normalizeLeaveBalancesStorage(Object? raw) {
  if (raw == null) return {};
  if (raw is List) {
    final out = <String, dynamic>{};
    for (final item in raw) {
      if (item is! Map) continue;
      final map = Map<String, dynamic>.from(item);
      final type = (map['leaveType'] ?? '').toString().trim().toLowerCase();
      if (type.isEmpty) continue;
      out[type] = _entryToStorage(map);
    }
    return out;
  }
  if (raw is Map) {
    final out = <String, dynamic>{};
    for (final entry in raw.entries) {
      final key = entry.key.toString().trim().toLowerCase();
      if (key.isEmpty) continue;
      out[key] = _entryToStorage(entry.value);
    }
    return out;
  }
  return {};
}

Map<String, dynamic> _entryToStorage(Object? value) {
  if (value is Map) {
    final map = Map<String, dynamic>.from(value);
    final entitled = _asNum(map['entitled']) ?? 0;
    final used = _asNum(map['used']) ?? 0;
    final remaining = _asNum(map['remaining']) ?? (entitled - used);
    return {
      'entitled': entitled,
      'used': used,
      'remaining': remaining,
    };
  }
  final entitled = _asNum(value) ?? 0;
  return {'entitled': entitled, 'used': 0, 'remaining': entitled};
}

List<Map<String, dynamic>> leaveBalancesToApiList(String employeeId, Map<String, dynamic> stored) {
  final normalized = normalizeLeaveBalancesStorage(stored);
  if (normalized.isEmpty) {
    return [
      LeaveBalance(employeeId: employeeId, leaveType: 'ANNUAL', entitled: 28, used: 5, remaining: 23).toJson(),
      LeaveBalance(employeeId: employeeId, leaveType: 'SICK', entitled: 14, used: 2, remaining: 12).toJson(),
    ];
  }
  return normalized.entries
      .map(
        (e) => LeaveBalance(
          employeeId: employeeId,
          leaveType: e.key.toUpperCase(),
          entitled: _asNum((e.value as Map)['entitled']) ?? 0,
          used: _asNum((e.value as Map)['used']) ?? 0,
          remaining: _asNum((e.value as Map)['remaining']) ?? 0,
        ).toJson(),
      )
      .toList();
}

num? _asNum(Object? value) {
  if (value == null) return null;
  if (value is num) return value;
  return num.tryParse(value.toString());
}
