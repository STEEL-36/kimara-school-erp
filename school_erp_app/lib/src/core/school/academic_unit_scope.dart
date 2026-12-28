import 'package:school_erp_app/src/core/school/academic_unit_class_options.dart';

/// Client-side filter: when [unit] is set, keep only rows for that academic unit.
List<T> scopeListByActiveUnit<T>({
  required String? unit,
  required List<T> items,
  required String Function(T) classNameOf,
}) {
  if (unit == null || unit.isEmpty) return items;
  return items.where((i) => classNameBelongsToAcademicUnit(classNameOf(i), unit)).toList();
}

bool classBelongsToActiveUnit(String? unit, String className) {
  if (unit == null || unit.isEmpty) return true;
  return classNameBelongsToAcademicUnit(className, unit);
}
