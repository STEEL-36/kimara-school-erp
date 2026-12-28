import 'package:school_erp_app/src/core/school/domain/school_structure.dart';

/// Role codes hidden when operational modules are disabled.
const _boardingRoles = {'headBoarding', 'boardingGuardian'};
const _healthRoles = {'schoolDoctor', 'schoolNurse', 'healthOfficer'};
const _transportRoles = {'headDriver', 'driver'};
const _securityRoles = {'headSecurity', 'securityGuard', 'securityOfficer'};

bool isRoleVisibleForStructure(String roleCode, SchoolStructure? structure, Set<String> visibleFromServer) {
  if (visibleFromServer.isNotEmpty) {
    return visibleFromServer.contains(roleCode);
  }
  if (structure == null) return true;

  if (_boardingRoles.contains(roleCode) && !structure.boardingEnabled) return false;
  if (_healthRoles.contains(roleCode) && !structure.healthEnabled) return false;
  if (_transportRoles.contains(roleCode) && !structure.transportEnabled) return false;
  if (_securityRoles.contains(roleCode) && !structure.securityEnabled) return false;
  if (roleCode == 'disciplineOfficer' && !structure.disciplineEnabled) return false;
  if (roleCode == 'academicMaster' && !structure.hasSecondary) return false;
  if (roleCode == 'subjectTeacher' && !structure.hasSecondary) return false;

  return true;
}
