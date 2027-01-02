import 'dart:async';

class _MutableSchoolScope {
  String? schoolId;
}

/// Request-scoped active school holder backed by Dart [Zone] values.
///
/// Allows singleton `Catalog*Repository` wrappers to stay tenant-isolated per
/// request without changing their public method signatures.
abstract final class TenantSchoolScope {
  static final _zoneKey = Object();

  static _MutableSchoolScope? _currentBox() => Zone.current[_zoneKey] as _MutableSchoolScope?;

  static String? get currentSchoolId {
    final v = _currentBox()?.schoolId?.trim();
    return (v != null && v.isNotEmpty) ? v : null;
  }

  static void setCurrentSchoolId(String? schoolId) {
    final box = _currentBox();
    if (box == null) return;
    final trimmed = schoolId?.trim();
    if (trimmed != null && trimmed.isNotEmpty) {
      box.schoolId = trimmed;
    }
  }

  static String resolveSchoolId(String fallbackSchoolId) =>
      currentSchoolId ?? fallbackSchoolId;

  static R runScoped<R>(R Function() body, {String? initialSchoolId}) {
    final box = _MutableSchoolScope()..schoolId = initialSchoolId;
    return runZoned(body, zoneValues: {_zoneKey: box});
  }

  static R runWithSchool<R>(String schoolId, R Function() body) =>
      runScoped(body, initialSchoolId: schoolId);
}
