/// HR job titles mapped to system role codes for employee enrollment.
class HrDesignation {
  const HrDesignation({required this.label, required this.roleId});
  final String label;
  final String roleId;
}

const hrDesignations = <HrDesignation>[
  HrDesignation(label: 'Headmaster', roleId: 'headmaster'),
  HrDesignation(label: 'School Director', roleId: 'schoolDirector'),
  HrDesignation(label: 'Academic Master', roleId: 'academicMaster'),
  HrDesignation(label: 'Academic Staff', roleId: 'academicStaff'),
  HrDesignation(label: 'Class Teacher', roleId: 'classTeacher'),
  HrDesignation(label: 'Subject Teacher', roleId: 'subjectTeacher'),
  HrDesignation(label: 'Chief Accountant', roleId: 'chiefAccountant'),
  HrDesignation(label: 'Procurement Accountant', roleId: 'procurementAccountant'),
  HrDesignation(label: 'Cashier', roleId: 'cashier'),
  HrDesignation(label: 'Accountant', roleId: 'accountsStaff'),
  HrDesignation(label: 'HR Officer', roleId: 'hrStaff'),
  HrDesignation(label: 'School Doctor', roleId: 'schoolDoctor'),
  HrDesignation(label: 'School Nurse', roleId: 'schoolNurse'),
  HrDesignation(label: 'Health Officer', roleId: 'healthOfficer'),
  HrDesignation(label: 'Secretary', roleId: 'schoolSecretary'),
  HrDesignation(label: 'Printing Officer', roleId: 'printingOfficer'),
  HrDesignation(label: 'Head Matron', roleId: 'headBoarding'),
  HrDesignation(label: 'Head Patron', roleId: 'headBoarding'),
  HrDesignation(label: 'Matron', roleId: 'boardingGuardian'),
  HrDesignation(label: 'Patron', roleId: 'boardingGuardian'),
  HrDesignation(label: 'Head Driver', roleId: 'headDriver'),
  HrDesignation(label: 'Driver', roleId: 'driver'),
  HrDesignation(label: 'Head of Security', roleId: 'headSecurity'),
  HrDesignation(label: 'Security Officer', roleId: 'securityOfficer'),
  HrDesignation(label: 'Security Guard', roleId: 'securityGuard'),
  HrDesignation(label: 'Discipline Officer', roleId: 'disciplineOfficer'),
  HrDesignation(label: 'Head Chef', roleId: 'headChef'),
  HrDesignation(label: 'Kitchen Staff', roleId: 'kitchenStaff'),
  HrDesignation(label: 'ICT Officer', roleId: 'academicStaff'),
  HrDesignation(label: 'Librarian', roleId: 'academicStaff'),
];

String? _normalizeRoleId(String? roleId) {
  if (roleId == null || roleId.isEmpty) return null;
  return switch (roleId) {
    'headmatron' => 'headBoarding',
    'matron' => 'boardingGuardian',
    'patron' => 'boardingGuardian',
    'nurse' => 'schoolNurse',
    'accountant' => 'accountsStaff',
    'cashier' => 'cashier',
    'procurementaccountant' => 'procurementAccountant',
    'chiefaccountant' => 'chiefAccountant',
    'teacher' => 'subjectTeacher',
    'headsecurity' => 'headSecurity',
    'securityguard' => 'securityGuard',
    'headdriver' => 'headDriver',
    'headchef' => 'headChef',
    'ictofficer' => 'academicStaff',
    'librarian' => 'academicStaff',
    _ => roleId,
  };
}

HrDesignation? hrDesignationForRoleId(String? roleId) {
  final normalized = _normalizeRoleId(roleId);
  if (normalized == null) return null;
  for (final d in hrDesignations) {
    if (d.roleId == normalized) return d;
  }
  return null;
}

HrDesignation? hrDesignationForLabel(String? label) {
  if (label == null || label.isEmpty) return null;
  final lower = label.toLowerCase();
  for (final d in hrDesignations) {
    if (d.label.toLowerCase() == lower) return d;
  }
  // Legacy labels from older forms.
  return switch (lower) {
    'head matron / patron' => hrDesignationForRoleId('headBoarding'),
    'head matron' => hrDesignationForRoleId('headBoarding'),
    'head patron' => hrDesignationForRoleId('headBoarding'),
    'matron / patron' => hrDesignationForRoleId('boardingGuardian'),
    'matron' => hrDesignationForRoleId('boardingGuardian'),
    'patron' => hrDesignationForRoleId('boardingGuardian'),
    'nurse' => hrDesignationForRoleId('schoolNurse'),
    'accountant' => hrDesignationForRoleId('accountsStaff'),
    'cashier' => hrDesignationForRoleId('cashier'),
    'procurement accountant' => hrDesignationForRoleId('procurementAccountant'),
    'chief accountant' => hrDesignationForRoleId('chiefAccountant'),
    'teacher' => hrDesignationForRoleId('subjectTeacher'),
    _ => null,
  };
}

String hrDesignationLabel(String? roleId, {String? fallbackLabel}) {
  return hrDesignationForRoleId(roleId)?.label ??
      hrDesignationForLabel(fallbackLabel)?.label ??
      fallbackLabel ??
      roleId ??
      'Staff';
}
