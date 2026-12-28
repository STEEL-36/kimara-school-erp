import 'package:school_erp_server/src/models/academic_unit.dart';
import 'package:school_erp_server/src/repositories/academic_unit_assignment_repository.dart';

/// Resolves which academic unit(s) a staff account belongs to.
class StaffAcademicUnitService {
  StaffAcademicUnitService(this._assignments);

  final AcademicUnitAssignmentRepository _assignments;

  static const institutionWideAcademicRoles = {'headmaster', 'academicMaster', 'teacher'};

  /// Must have an explicit unit assignment (or role suffix); never visible cross-unit.
  static const unitAssignedOnlyRoles = {
    'academicStaff',
    'classTeacher',
    'subjectTeacher',
    'disciplineOfficer',
    'schoolSecretary',
    'printingOfficer',
  };

  Future<Set<String>> unitsForStaff({
    required String userId,
    required List<String> roleCodes,
  }) async {
    final units = <String>{};
    for (final role in roleCodes) {
      final fromRole = academicUnitForRole(role);
      if (fromRole != null) units.add(fromRole);
    }
    units.addAll(await _assignments.unitsForUser(userId));
    return units;
  }

  /// When [filterUnit] is null, all staff are visible.
  Future<bool> staffBelongsToUnit({
    required String userId,
    required List<String> roleCodes,
    required String? filterUnit,
  }) async {
    if (filterUnit == null || filterUnit.isEmpty) return true;

    final staffUnits = await unitsForStaff(userId: userId, roleCodes: roleCodes);
    if (staffUnits.contains(filterUnit)) return true;

    if (staffUnits.isEmpty) {
      if (roleCodes.any(institutionWideAcademicRoles.contains)) return true;
      if (roleCodes.any(unitAssignedOnlyRoles.contains)) return false;
      return !roleCodes.any(isAcademicScopedRole);
    }

    return false;
  }
}
