import 'package:school_erp_app/src/core/school/domain/school_structure.dart';
import 'package:school_erp_app/src/features/students/domain/student_registration.dart';

bool isSecondaryAcademicBand(String band) {
  final code = band.trim().toUpperCase();
  return code == 'SECONDARY_O_LEVEL' || code == 'A_LEVEL' || code == 'SECONDARY';
}

/// Whether [className] belongs to Lower (pre/primary) or Secondary school unit.
bool classNameBelongsToAcademicUnit(String className, String unit) {
  final normalized = className.trim().toLowerCase();
  final isSecondary = normalized.contains('form') ||
      RegExp(r'^form\s*[1-6]').hasMatch(normalized) ||
      RegExp(r'^form\s*[ivx]+').hasMatch(normalized);
  return unit == 'SECONDARY' ? isSecondary : !isSecondary;
}

List<String> filterClassNamesForAcademicUnit(List<String> names, String unit) {
  return names.where((name) => classNameBelongsToAcademicUnit(name, unit)).toList();
}

List<String> filterAcademicLevelsForUnit(List<AcademicLevel> levels, String unit) {
  return levels
      .where((level) {
        if (level.academicBand.isNotEmpty) {
          final secondary = isSecondaryAcademicBand(level.academicBand);
          return unit == 'SECONDARY' ? secondary : !secondary;
        }
        return classNameBelongsToAcademicUnit(level.className, unit);
      })
      .map((level) => level.className)
      .toList();
}

List<String> fallbackClassNamesForAcademicUnit(String unit) {
  return unit == 'SECONDARY' ? AdmissionOptions.secondaryClasses : AdmissionOptions.lowerClasses;
}

String resolveActiveAcademicUnit(String? unit) {
  final normalized = unit?.trim().toUpperCase();
  if (normalized == 'SECONDARY') return 'SECONDARY';
  return 'LOWER';
}
