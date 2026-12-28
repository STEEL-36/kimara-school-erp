import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/core/school/academic_unit_class_options.dart';
import 'package:school_erp_app/src/core/school/providers/school_context_provider.dart';
import 'package:school_erp_app/src/features/students/domain/student_registration.dart';
import 'package:school_erp_app/src/features/school_director/providers/selected_school_provider.dart';

List<String> _resolveAcademicClassOptions(Ref ref) {
  final rawUnit = ref.watch(activeAcademicUnitProvider);
  if (rawUnit == null || rawUnit.isEmpty) {
    final levels = ref.watch(enabledAcademicLevelsProvider);
    if (levels.isNotEmpty) return levels.map((l) => l.className).toList();
    final configured = ref.watch(allAcademicLevelNamesProvider);
    if (configured.isNotEmpty) return configured;
    return [
      ...AdmissionOptions.lowerClasses,
      ...AdmissionOptions.secondaryClasses,
    ];
  }

  final unit = resolveActiveAcademicUnit(rawUnit);

  final levels = ref.watch(enabledAcademicLevelsProvider);
  if (levels.isNotEmpty) {
    final filtered = filterAcademicLevelsForUnit(levels, unit);
    if (filtered.isNotEmpty) return filtered;
  }

  final configured = ref.watch(allAcademicLevelNamesProvider);
  if (configured.isNotEmpty) {
    final filtered = filterClassNamesForAcademicUnit(configured, unit);
    if (filtered.isNotEmpty) return filtered;
  }

  return fallbackClassNamesForAcademicUnit(unit);
}

/// Class names for the active academic unit (Lower vs Secondary).
final academicClassOptionsProvider = Provider<List<String>>(_resolveAcademicClassOptions);

/// Admission and student forms — same unit-scoped class list.
final admissionClassOptionsProvider = academicClassOptionsProvider;
