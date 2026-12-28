import 'package:school_erp_server/src/models/erp_role.dart';

class RbacService {
  bool canFinalApprove(ErpRole role) => role == ErpRole.administration;

  bool _isOperationalLead(ErpRole role) =>
      _isStaff(role) ||
      role == ErpRole.headmaster ||
      role == ErpRole.headmasterLower ||
      role == ErpRole.headmasterSecondary ||
      role == ErpRole.institutionDirector ||
      role == ErpRole.schoolDirector;

  bool _isAcademicLead(ErpRole role) =>
      _isOperationalLead(role) ||
      role == ErpRole.academicMaster ||
      role == ErpRole.academicMasterLower ||
      role == ErpRole.academicMasterSecondary;

  bool canViewStudents(ErpRole role) {
    return {
      ErpRole.superAdmin,
      ErpRole.administration,
      ErpRole.headmaster,
      ErpRole.headmasterLower,
      ErpRole.headmasterSecondary,
      ErpRole.academicMaster,
      ErpRole.academicMasterLower,
      ErpRole.academicMasterSecondary,
      ErpRole.academicStaff,
      ErpRole.teacher,
      ErpRole.teacherLower,
      ErpRole.teacherSecondary,
      ErpRole.classTeacher,
      ErpRole.subjectTeacher,
      ErpRole.headBoarding,
      ErpRole.boardingGuardian,
      ErpRole.disciplineOfficer,
      ErpRole.schoolDoctor,
      ErpRole.schoolNurse,
      ErpRole.accountsStaff,
      ErpRole.parent,
      ErpRole.institutionDirector,
      ErpRole.schoolDirector,
    }.contains(role);
  }

  bool canManageStudents(ErpRole role) {
    return _isOperationalLead(role) ||
        {
          ErpRole.academicMaster,
          ErpRole.academicMasterLower,
          ErpRole.academicMasterSecondary,
          ErpRole.academicStaff,
        }.contains(role);
  }

  bool canAssignAcademicStudents(ErpRole role) => canManageAcademics(role);

  bool canAssignTransportStudents(ErpRole role) => canManageTransport(role);

  bool canAssignFinanceStudents(ErpRole role) => canManageFinance(role);

  bool canAssignBoardingStudents(ErpRole role) =>
      canAssignBoardingDormitoryStudents(role) || canAssignBoardingBedStudents(role);

  bool canAssignBoardingDormitoryStudents(ErpRole role) =>
      _isOperationalLead(role) || role == ErpRole.headBoarding;

  bool canAssignBoardingBedStudents(ErpRole role) =>
      _isOperationalLead(role) || role == ErpRole.boardingGuardian;

  bool canViewAdminDashboard(ErpRole role) {
    return {
      ErpRole.superAdmin,
      ErpRole.administration,
      ErpRole.academicMaster,
      ErpRole.accountsStaff,
      ErpRole.boardingGuardian,
      ErpRole.securityOfficer,
      ErpRole.healthOfficer,
    }.contains(role);
  }

  bool canAccessFinance(ErpRole role) {
    return {
      ErpRole.superAdmin,
      ErpRole.administration,
      ErpRole.headmaster,
      ErpRole.headmasterLower,
      ErpRole.headmasterSecondary,
      ErpRole.accountsStaff,
      ErpRole.parent,
    }.contains(role);
  }

  /// Finance writes (fee structures, billing runs, adjustments, staff-recorded payments).
  bool canManageFinance(ErpRole role) {
    return {
      ErpRole.superAdmin,
      ErpRole.administration,
      ErpRole.accountsStaff,
    }.contains(role);
  }

  /// Parents may pay only their own linked student invoices.
  bool canPayOwnInvoices(ErpRole role) => role == ErpRole.parent;

  /// Headmaster-only sign-off before report cards reach parents.
  bool canApproveReportCardRelease(ErpRole role) => canManageHeadmaster(role);

  bool canReviewWorkflow(ErpRole role) {
    return {
      ErpRole.teacher,
      ErpRole.classTeacher,
      ErpRole.academicMaster,
      ErpRole.headmaster,
      ErpRole.boardingGuardian,
      ErpRole.headBoarding,
      ErpRole.healthOfficer,
      ErpRole.schoolDoctor,
      ErpRole.schoolNurse,
      ErpRole.securityOfficer,
      ErpRole.securityGuard,
      ErpRole.headSecurity,
      ErpRole.administration,
    }.contains(role);
  }

  bool _isStaff(ErpRole role) =>
      role == ErpRole.superAdmin || role == ErpRole.administration;

  bool canAccessAcademics(ErpRole role) {
    return _isAcademicLead(role) ||
        {
          ErpRole.academicStaff,
          ErpRole.teacher,
          ErpRole.teacherLower,
          ErpRole.teacherSecondary,
          ErpRole.classTeacher,
          ErpRole.subjectTeacher,
        }.contains(role);
  }

  bool canManageAcademics(ErpRole role) {
    return _isOperationalLead(role) ||
        role == ErpRole.academicMaster ||
        role == ErpRole.academicMasterLower ||
        role == ErpRole.academicMasterSecondary;
  }

  /// Head of Department — first marks approval gate before Academic Master.
  bool canApproveMarksAsHod(ErpRole role) {
    return _isOperationalLead(role) ||
        role == ErpRole.academicMaster ||
        role == ErpRole.academicMasterLower ||
        role == ErpRole.academicMasterSecondary ||
        role == ErpRole.academicStaff;
  }

  bool canManageTeacherAllocation(ErpRole role) =>
      canManageAcademics(role) || role == ErpRole.hrStaff;

  bool canAccessInstitutionDirector(ErpRole role) =>
      _isStaff(role) || role == ErpRole.institutionDirector || role == ErpRole.schoolDirector;

  bool canManageInstitutionDirector(ErpRole role) =>
      role == ErpRole.institutionDirector || role == ErpRole.schoolDirector || role == ErpRole.superAdmin;

  bool canMarkAttendance(ErpRole role) => canAccessAcademics(role);

  bool canAccessBoarding(ErpRole role) {
    return _isOperationalLead(role) || {ErpRole.headBoarding, ErpRole.boardingGuardian, ErpRole.classTeacher}.contains(role);
  }

  bool canManageBoarding(ErpRole role) => _isOperationalLead(role) || role == ErpRole.headBoarding;

  bool canAccessHeadBoarding(ErpRole role) => _isOperationalLead(role) || role == ErpRole.headBoarding;

  bool canManageHeadBoarding(ErpRole role) => role == ErpRole.headBoarding || _isOperationalLead(role);

  bool canAccessBoardingGuardian(ErpRole role) => _isOperationalLead(role) || role == ErpRole.boardingGuardian;

  bool canManageBoardingGuardian(ErpRole role) => role == ErpRole.boardingGuardian || _isOperationalLead(role);

  bool canAccessHealth(ErpRole role) {
    return _isOperationalLead(role) ||
        {ErpRole.healthOfficer, ErpRole.schoolDoctor, ErpRole.schoolNurse, ErpRole.classTeacher, ErpRole.teacher}.contains(role);
  }

  bool canAccessSchoolDoctor(ErpRole role) => _isOperationalLead(role) || role == ErpRole.schoolDoctor;

  bool canManageSchoolDoctor(ErpRole role) => role == ErpRole.schoolDoctor || _isOperationalLead(role);

  bool canAccessSchoolNurse(ErpRole role) => _isOperationalLead(role) || role == ErpRole.schoolNurse;

  bool canManageSchoolNurse(ErpRole role) => role == ErpRole.schoolNurse || _isOperationalLead(role);

  bool canAccessSecurity(ErpRole role) {
    return _isOperationalLead(role) ||
        role == ErpRole.securityOfficer ||
        role == ErpRole.headSecurity ||
        role == ErpRole.securityGuard;
  }

  bool canAccessHeadSecurity(ErpRole role) => _isOperationalLead(role) || role == ErpRole.headSecurity;

  bool canManageHeadSecurity(ErpRole role) => role == ErpRole.headSecurity || _isOperationalLead(role);

  bool canAccessSecurityGuard(ErpRole role) => _isOperationalLead(role) || role == ErpRole.securityGuard;

  bool canManageSecurityGuard(ErpRole role) => role == ErpRole.securityGuard || _isOperationalLead(role);

  bool canAccessDiscipline(ErpRole role) {
    return _isOperationalLead(role) ||
        {ErpRole.academicMaster, ErpRole.classTeacher, ErpRole.teacher, ErpRole.disciplineOfficer}.contains(role);
  }

  bool canAccessDisciplineOfficer(ErpRole role) => _isOperationalLead(role) || role == ErpRole.disciplineOfficer;

  bool canManageDisciplineOfficer(ErpRole role) => role == ErpRole.disciplineOfficer || _isOperationalLead(role);

  bool canAccessTransport(ErpRole role) {
    return _isOperationalLead(role) || {ErpRole.headDriver, ErpRole.driver}.contains(role);
  }

  bool canAccessKitchen(ErpRole role) {
    return _isOperationalLead(role) || {ErpRole.headChef, ErpRole.kitchenStaff}.contains(role);
  }

  bool canAccessHeadChef(ErpRole role) => _isOperationalLead(role) || role == ErpRole.headChef;

  bool canManageHeadChef(ErpRole role) => role == ErpRole.headChef || _isOperationalLead(role);

  bool canManageParents(ErpRole role) {
    return _isOperationalLead(role) || role == ErpRole.academicMaster;
  }

  bool canManageHealth(ErpRole role) =>
      _isOperationalLead(role) || {ErpRole.healthOfficer, ErpRole.schoolDoctor, ErpRole.schoolNurse}.contains(role);

  bool canManageSecurity(ErpRole role) =>
      _isOperationalLead(role) ||
      role == ErpRole.securityOfficer ||
      role == ErpRole.headSecurity ||
      role == ErpRole.securityGuard;

  bool canManageDiscipline(ErpRole role) =>
      _isOperationalLead(role) || {ErpRole.academicMaster, ErpRole.classTeacher, ErpRole.disciplineOfficer}.contains(role);

  bool canAccessClassTeacher(ErpRole role) =>
      _isOperationalLead(role) || role == ErpRole.classTeacher;

  bool canManageClassTeacher(ErpRole role) => role == ErpRole.classTeacher || _isOperationalLead(role);

  bool canAccessSubjectTeacher(ErpRole role) =>
      _isOperationalLead(role) || role == ErpRole.subjectTeacher;

  bool canManageSubjectTeacher(ErpRole role) => role == ErpRole.subjectTeacher || _isOperationalLead(role);

  bool canAccessHeadDriver(ErpRole role) => _isOperationalLead(role) || role == ErpRole.headDriver;

  bool canManageHeadDriver(ErpRole role) => role == ErpRole.headDriver || _isOperationalLead(role);

  bool canAccessDriver(ErpRole role) => _isOperationalLead(role) || role == ErpRole.driver;

  bool canManageDriver(ErpRole role) => role == ErpRole.driver || _isOperationalLead(role);

  bool canManageTransport(ErpRole role) => canManageHeadDriver(role);

  bool canManagePlatformSchools(ErpRole role) => role == ErpRole.superAdmin;

  bool canManageSchoolBranding(ErpRole role) => canManagePlatformSchools(role);

  bool canManageSchoolSettings(ErpRole role) => canManagePlatformSchools(role);

  bool canViewSchoolRuntimeConfig(ErpRole role) =>
      _isStaff(role) ||
      role == ErpRole.institutionDirector ||
      role == ErpRole.schoolDirector ||
      role == ErpRole.headmaster ||
      role == ErpRole.headmasterLower ||
      role == ErpRole.headmasterSecondary;

  bool canAccessModuleForSchool({
    required ErpRole role,
    required String moduleCode,
    required Set<String> enabledModules,
  }) {
    if (_isStaff(role)) return true;
    return enabledModules.contains(moduleCode);
  }

  bool isRoleVisibleForSchool({
    required ErpRole role,
    required Map<String, bool> roleVisibility,
  }) {
    if (_isStaff(role)) return true;
    return roleVisibility[role.name] ?? true;
  }

  bool canManageKitchen(ErpRole role) => _isOperationalLead(role) || role == ErpRole.headChef || role == ErpRole.kitchenStaff;

  bool canManageNotifications(ErpRole role) => _isOperationalLead(role);

  bool canAccessSchoolSecretary(ErpRole role) => _isOperationalLead(role) || role == ErpRole.schoolSecretary;

  bool canManageSchoolSecretary(ErpRole role) => role == ErpRole.schoolSecretary || _isOperationalLead(role);

  bool canAccessPrintingOfficer(ErpRole role) => _isOperationalLead(role) || role == ErpRole.printingOfficer;

  bool canManagePrintingOfficer(ErpRole role) => role == ErpRole.printingOfficer || _isOperationalLead(role);

  bool canAccessSchoolDirector(ErpRole role) => canAccessInstitutionDirector(role);

  bool canManageSchoolDirector(ErpRole role) => canManageInstitutionDirector(role);

  bool canAccessHeadmaster(ErpRole role) => _isOperationalLead(role);

  bool canManageHeadmaster(ErpRole role) =>
      role == ErpRole.headmaster ||
      role == ErpRole.headmasterLower ||
      role == ErpRole.headmasterSecondary ||
      role == ErpRole.superAdmin;

  bool canAccessParent(ErpRole role) => role == ErpRole.parent;

  bool canAccessCommunicationCenter(ErpRole role) => true;

  bool canPublishCommunicationAnnouncements(ErpRole role) =>
      canManageNotifications(role) ||
      role == ErpRole.headmaster ||
      role == ErpRole.headmasterLower ||
      role == ErpRole.headmasterSecondary ||
      role == ErpRole.academicMaster ||
      role == ErpRole.classTeacher ||
      role == ErpRole.schoolSecretary ||
      role == ErpRole.institutionDirector ||
      role == ErpRole.schoolDirector;

  bool canBroadcastEmergencyAlert(ErpRole role) =>
      role == ErpRole.headmaster ||
      role == ErpRole.headmasterLower ||
      role == ErpRole.headmasterSecondary ||
      role == ErpRole.headSecurity ||
      role == ErpRole.administration ||
      role == ErpRole.superAdmin ||
      role == ErpRole.institutionDirector ||
      role == ErpRole.schoolDirector;

  bool canAccessHr(ErpRole role) =>
      _isOperationalLead(role) ||
      role == ErpRole.hrStaff ||
      role == ErpRole.accountsStaff ||
      role == ErpRole.schoolSecretary ||
      role == ErpRole.institutionDirector ||
      role == ErpRole.schoolDirector;

  bool canManageHr(ErpRole role) =>
      role == ErpRole.administration ||
      role == ErpRole.superAdmin ||
      role == ErpRole.headmaster ||
      role == ErpRole.headmasterLower ||
      role == ErpRole.headmasterSecondary ||
      role == ErpRole.institutionDirector ||
      role == ErpRole.schoolDirector;

  /// Only School Administrators (and Platform SuperAdmin) create/assign staff login accounts.
  bool canManageSchoolStaffAccounts(ErpRole role) =>
      role == ErpRole.administration || role == ErpRole.superAdmin;

  bool canProcessPayroll(ErpRole role) =>
      role == ErpRole.hrStaff ||
      role == ErpRole.accountsStaff ||
      role == ErpRole.administration ||
      role == ErpRole.superAdmin;

  bool canAccessAutomation(ErpRole role) =>
      _isOperationalLead(role) ||
      role == ErpRole.institutionDirector ||
      role == ErpRole.schoolDirector ||
      role == ErpRole.headmaster ||
      role == ErpRole.headmasterLower ||
      role == ErpRole.headmasterSecondary;

  bool canManageAutomation(ErpRole role) =>
      role == ErpRole.superAdmin ||
      role == ErpRole.administration ||
      role == ErpRole.institutionDirector ||
      role == ErpRole.schoolDirector;

  bool canAccessStudentPortal(ErpRole role) =>
      role == ErpRole.student || role == ErpRole.parent || _isOperationalLead(role);

  bool canAccessLibrary(ErpRole role) =>
      _isOperationalLead(role) ||
      canAccessAcademics(role) ||
      role == ErpRole.librarian ||
      role == ErpRole.student ||
      role == ErpRole.parent;

  bool canManageLibrary(ErpRole role) =>
      _isOperationalLead(role) || role == ErpRole.librarian || canManageAcademics(role);

  bool canAccessStore(ErpRole role) =>
      _isOperationalLead(role) ||
      role == ErpRole.storekeeper ||
      canAccessFinance(role) ||
      role == ErpRole.schoolSecretary ||
      role == ErpRole.headChef;

  bool canManageStore(ErpRole role) =>
      _isOperationalLead(role) || role == ErpRole.storekeeper || canManageFinance(role);

  bool canManageFacilities(ErpRole role) =>
      _isOperationalLead(role) ||
      role == ErpRole.storekeeper ||
      role == ErpRole.headSecurity ||
      role == ErpRole.schoolSecretary;

  bool canAccessCounseling(ErpRole role) =>
      _isOperationalLead(role) ||
      role == ErpRole.schoolDoctor ||
      role == ErpRole.schoolNurse ||
      role == ErpRole.disciplineOfficer ||
      role == ErpRole.classTeacher;

  bool canManageAdmissions(ErpRole role) =>
      _isOperationalLead(role) ||
      role == ErpRole.schoolSecretary ||
      role == ErpRole.academicMaster;

  bool canManagePtm(ErpRole role) =>
      _isOperationalLead(role) ||
      canAccessAcademics(role) ||
      role == ErpRole.parent ||
      role == ErpRole.student;

  bool canManageStaffLeave(ErpRole role) =>
      _isOperationalLead(role) || role == ErpRole.hrStaff;
}
