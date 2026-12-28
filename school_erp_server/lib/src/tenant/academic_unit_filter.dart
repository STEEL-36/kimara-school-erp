import 'package:school_erp_server/src/models/academic_unit.dart';
import 'package:school_erp_server/src/models/mark_sheet.dart';
import 'package:school_erp_server/src/models/promotion_report.dart';
import 'package:school_erp_server/src/models/result_bundle.dart';
import 'package:school_erp_server/src/models/subject_teacher.dart';
import 'package:school_erp_server/src/models/timetable_slot.dart';
import 'package:school_erp_server/src/tenant/academic_unit_context.dart';

/// When set, list endpoints should return only rows for this unit.
String? listFilterAcademicUnit(AcademicUnitContext tenant) {
  final unit = tenant.activeAcademicUnit?.trim();
  if (unit == null || unit.isEmpty) return null;
  return unit.toUpperCase();
}

bool classNameInAcademicUnit(String className, String unit) {
  return AcademicUnitCode.fromClassName(className).code == unit.trim().toUpperCase();
}

void assertClassInAcademicUnit(AcademicUnitContext tenant, String className) {
  final unit = listFilterAcademicUnit(tenant);
  if (unit == null || className.trim().isEmpty) return;
  if (!classNameInAcademicUnit(className, unit)) {
    throw AcademicUnitAccessDenied(
      'Class $className is not in the $unit academic unit',
    );
  }
}

List<T> filterByClassNameUnit<T>(
  List<T> items,
  String? unit,
  String Function(T) classNameOf,
) {
  if (unit == null || unit.isEmpty) return items;
  return items.where((i) => classNameInAcademicUnit(classNameOf(i), unit)).toList();
}

List<Map<String, dynamic>> filterStudentSummaryMaps(
  List<Map<String, dynamic>> items,
  String? unit,
) {
  if (unit == null || unit.isEmpty) return items;
  return items.where((s) => classNameInAcademicUnit('${s['className'] ?? ''}', unit)).toList();
}

List<SubjectTeacherAssignment> filterSubjectAssignments(
  List<SubjectTeacherAssignment> items,
  String? unit,
) {
  return filterByClassNameUnit(items, unit, (a) => a.className);
}

List<ReportCard> filterReportCards(List<ReportCard> items, String? unit) =>
    filterByClassNameUnit(items, unit, (c) => c.className);

List<MarkSheet> filterMarkSheets(List<MarkSheet> items, String? unit) =>
    filterByClassNameUnit(items, unit, (s) => s.className);

List<ResultBundle> filterResultBundles(List<ResultBundle> items, String? unit) =>
    filterByClassNameUnit(items, unit, (b) => b.className);

List<PromotionCandidate> filterPromotionCandidates(List<PromotionCandidate> items, String? unit) =>
    filterByClassNameUnit(items, unit, (c) => c.currentClass);

List<TimetableSlot> filterTimetableSlots(List<TimetableSlot> items, String? unit) =>
    filterByClassNameUnit(items, unit, (s) => s.className);

List<Map<String, dynamic>> filterClassMaps(List<Map<String, dynamic>> items, String? unit) =>
    filterByClassNameUnit(items, unit, (m) => '${m['className'] ?? ''}');
