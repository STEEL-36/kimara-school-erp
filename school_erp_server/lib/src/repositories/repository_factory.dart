import 'package:dotenv/dotenv.dart';
import 'package:school_erp_server/src/database/mysql_database.dart';
import 'package:school_erp_server/src/repositories/academic_structure_repository.dart';
import 'package:school_erp_server/src/repositories/attendance_records_repository.dart';
import 'package:school_erp_server/src/repositories/teacher_qualification_repository.dart';
import 'package:school_erp_server/src/repositories/automation_repository.dart';
import 'package:school_erp_server/src/repositories/mysql/mysql_academic_structure_repository.dart';
import 'package:school_erp_server/src/repositories/catalog_class_teacher_repository.dart';
import 'package:school_erp_server/src/repositories/catalog_store.dart';
import 'package:school_erp_server/src/repositories/class_teacher_repository.dart';
import 'package:school_erp_server/src/repositories/communication_center_repository.dart';
import 'package:school_erp_server/src/repositories/hr_repository.dart';
import 'package:school_erp_server/src/repositories/mysql/mysql_automation_repository.dart';
import 'package:school_erp_server/src/repositories/mysql/mysql_communication_center_repository.dart';
import 'package:school_erp_server/src/repositories/mysql/mysql_hr_repository.dart';
import 'package:school_erp_server/src/repositories/mysql/mysql_staff_assignment_repository.dart';
import 'package:school_erp_server/src/repositories/mysql/mysql_subject_teacher_repository.dart';
import 'package:school_erp_server/src/repositories/catalog_discipline_officer_repository.dart';
import 'package:school_erp_server/src/repositories/mysql/mysql_head_boarding_repository.dart';
import 'package:school_erp_server/src/repositories/catalog_head_chef_repository.dart';
import 'package:school_erp_server/src/repositories/catalog_head_driver_repository.dart';
import 'package:school_erp_server/src/repositories/catalog_boarding_guardian_repository.dart';
import 'package:school_erp_server/src/repositories/catalog_head_security_repository.dart';
import 'package:school_erp_server/src/repositories/catalog_headmaster_repository.dart';
import 'package:school_erp_server/src/repositories/catalog_printing_officer_repository.dart';
import 'package:school_erp_server/src/repositories/catalog_school_health_repository.dart';
import 'package:school_erp_server/src/repositories/catalog_school_secretary_repository.dart';
import 'package:school_erp_server/src/repositories/boarding_guardian_repository.dart';
import 'package:school_erp_server/src/repositories/discipline_officer_repository.dart';
import 'package:school_erp_server/src/repositories/headmaster_repository.dart';
import 'package:school_erp_server/src/repositories/printing_officer_repository.dart';
import 'package:school_erp_server/src/repositories/catalog_school_director_repository.dart';
import 'package:school_erp_server/src/repositories/catalog_security_guard_repository.dart';
import 'package:school_erp_server/src/repositories/catalog_school_driver_repository.dart';
import 'package:school_erp_server/src/repositories/school_director_repository.dart';
import 'package:school_erp_server/src/repositories/security_guard_repository.dart';
import 'package:school_erp_server/src/repositories/school_driver_repository.dart';
import 'package:school_erp_server/src/repositories/school_secretary_repository.dart';
import 'package:school_erp_server/src/repositories/head_boarding_repository.dart';
import 'package:school_erp_server/src/repositories/head_chef_repository.dart';
import 'package:school_erp_server/src/repositories/head_driver_repository.dart';
import 'package:school_erp_server/src/repositories/head_security_repository.dart';
import 'package:school_erp_server/src/repositories/school_health_repository.dart';
import 'package:school_erp_server/src/repositories/mysql/mysql_school_config_repository.dart';
import 'package:school_erp_server/src/repositories/school_config_repository.dart';
import 'package:school_erp_server/src/auth/mysql_mfa_repository.dart';
import 'package:school_erp_server/src/auth/mfa_service.dart';
import 'package:school_erp_server/src/repositories/mysql/mysql_student_leave_repository.dart';
import 'package:school_erp_server/src/repositories/mysql/mysql_timetable_repository.dart';
import 'package:school_erp_server/src/repositories/student_leave_repository.dart';
import 'package:school_erp_server/src/repositories/subject_teacher_repository.dart';
import 'package:school_erp_server/src/repositories/timetable_repository.dart';
import 'package:school_erp_server/src/repositories/academic_unit_assignment_repository.dart';
import 'package:school_erp_server/src/repositories/mysql/mysql_academic_unit_assignment_repository.dart';

bool useMysqlRepositories(DotEnv env) =>
    (env['USE_MYSQL_REPOSITORIES'] ?? 'false').toLowerCase() == 'true';

AcademicUnitAssignmentRepository buildAcademicUnitAssignmentRepository(DotEnv env) {
  if (useMysqlRepositories(env)) {
    return MysqlAcademicUnitAssignmentRepository(MysqlDatabase.shared(env));
  }
  return InMemoryAcademicUnitAssignmentRepository.shared;
}

AcademicStructureRepository buildAcademicStructureRepository(DotEnv env, String schoolId) {
  if (useMysqlRepositories(env)) {
    return MysqlAcademicStructureRepository(MysqlDatabase.shared(env), schoolId);
  }
  return InMemoryAcademicStructureRepository();
}

TeacherQualificationRepository buildTeacherQualificationRepository(DotEnv env) {
  if (useMysqlRepositories(env)) {
    return MysqlTeacherQualificationRepository(env);
  }
  return InMemoryTeacherQualificationRepository();
}

HrRepository buildHrRepository(DotEnv env) {
  if (useMysqlRepositories(env)) {
    return MysqlHrRepository(MysqlDatabase.shared(env));
  }
  return InMemoryHrRepository.shared;
}

TimetableRepository buildTimetableRepository(DotEnv env) {
  if (useMysqlRepositories(env)) {
    return MysqlTimetableRepository(MysqlDatabase.shared(env));
  }
  return InMemoryTimetableRepository.shared;
}

StudentLeaveRepository buildStudentLeaveRepository(DotEnv env) {
  if (useMysqlRepositories(env)) {
    return MysqlStudentLeaveRepository(MysqlDatabase.shared(env));
  }
  return InMemoryStudentLeaveRepository.shared;
}

CommunicationCenterRepository buildCommunicationCenterRepository(DotEnv env) {
  if (useMysqlRepositories(env)) {
    return MysqlCommunicationCenterRepository(MysqlDatabase.shared(env));
  }
  return InMemoryCommunicationCenterRepository.shared;
}

AutomationRepository buildAutomationRepository(DotEnv env) {
  if (useMysqlRepositories(env)) {
    return MysqlAutomationRepository(MysqlDatabase.shared(env));
  }
  return InMemoryAutomationRepository.shared;
}

AttendanceRecordsRepository buildAttendanceRecordsRepository(DotEnv env) {
  if (useMysqlRepositories(env)) {
    return MysqlAttendanceRecordsRepository(MysqlDatabase.shared(env));
  }
  return InMemoryAttendanceRecordsRepository.shared;
}

ClassTeacherRepository buildClassTeacherRepository(DotEnv env, CatalogStore catalog) {
  if (useMysqlRepositories(env)) {
    final lookup = MysqlStaffAssignmentLookup(MysqlDatabase.shared(env));
    return CatalogClassTeacherRepository(catalog, lookupAssignment: lookup.classAssignment);
  }
  return CatalogClassTeacherRepository(
    catalog,
    lookupAssignment: (userId) => InMemoryClassTeacherRepository().getAssignment(userId),
  );
}

SchoolConfigRepository buildSchoolConfigRepository(DotEnv env) {
  if (useMysqlRepositories(env)) {
    return MysqlSchoolConfigRepository(MysqlDatabase.shared(env));
  }
  return InMemorySchoolConfigRepository.shared;
}

HeadDriverRepository buildHeadDriverRepository(DotEnv env, CatalogStore catalog) {
  if (useMysqlRepositories(env)) {
    return CatalogHeadDriverRepository(catalog);
  }
  return InMemoryHeadDriverRepository.shared;
}

HeadBoardingRepository buildHeadBoardingRepository(DotEnv env, CatalogStore catalog) {
  if (useMysqlRepositories(env)) {
    return MysqlHeadBoardingRepository(
      MysqlDatabase.shared(env),
      allowDemoSeed: (env['DEMO_BOARDING_SEED'] ?? 'false').toLowerCase() == 'true',
    );
  }
  return InMemoryHeadBoardingRepository.shared;
}

DisciplineOfficerRepository buildDisciplineOfficerRepository(DotEnv env, CatalogStore catalog) {
  if (useMysqlRepositories(env)) {
    return CatalogDisciplineOfficerRepository(catalog);
  }
  return InMemoryDisciplineOfficerRepository.shared;
}

HeadChefRepository buildHeadChefRepository(DotEnv env, CatalogStore catalog) {
  if (useMysqlRepositories(env)) {
    return CatalogHeadChefRepository(catalog);
  }
  return InMemoryHeadChefRepository.shared;
}

SchoolHealthRepository buildSchoolHealthRepository(DotEnv env, CatalogStore catalog) {
  if (useMysqlRepositories(env)) {
    return CatalogSchoolHealthRepository(catalog);
  }
  return InMemorySchoolHealthRepository.shared;
}

HeadSecurityRepository buildHeadSecurityRepository(DotEnv env, CatalogStore catalog) {
  if (useMysqlRepositories(env)) {
    return CatalogHeadSecurityRepository(catalog);
  }
  return InMemoryHeadSecurityRepository.shared;
}

SchoolSecretaryRepository buildSchoolSecretaryRepository(DotEnv env, CatalogStore catalog) {
  if (useMysqlRepositories(env)) {
    return CatalogSchoolSecretaryRepository(catalog);
  }
  return InMemorySchoolSecretaryRepository.shared;
}

PrintingOfficerRepository buildPrintingOfficerRepository(DotEnv env, CatalogStore catalog) {
  if (useMysqlRepositories(env)) {
    return CatalogPrintingOfficerRepository(catalog);
  }
  return InMemoryPrintingOfficerRepository.shared;
}

HeadmasterRepository buildHeadmasterRepository(DotEnv env, CatalogStore catalog) {
  if (useMysqlRepositories(env)) {
    return CatalogHeadmasterRepository(catalog);
  }
  return InMemoryHeadmasterRepository.shared;
}

BoardingGuardianRepository buildBoardingGuardianRepository(DotEnv env, CatalogStore catalog) {
  if (useMysqlRepositories(env)) {
    return CatalogBoardingGuardianRepository(catalog);
  }
  if ((env['TEST_FIXTURES'] ?? 'false').toLowerCase() == 'true') {
    InMemoryBoardingGuardianRepository.seedDevFixtures();
  }
  return InMemoryBoardingGuardianRepository();
}

SchoolDriverRepository buildSchoolDriverRepository(DotEnv env, CatalogStore catalog) {
  if (useMysqlRepositories(env)) {
    return CatalogSchoolDriverRepository(catalog);
  }
  return InMemorySchoolDriverRepository();
}

SecurityGuardRepository buildSecurityGuardRepository(DotEnv env, CatalogStore catalog) {
  if (useMysqlRepositories(env)) {
    return CatalogSecurityGuardRepository(catalog);
  }
  return InMemorySecurityGuardRepository();
}

SchoolDirectorRepository buildSchoolDirectorRepository(DotEnv env, CatalogStore catalog) {
  if (useMysqlRepositories(env)) {
    return CatalogSchoolDirectorRepository(catalog);
  }
  return InMemorySchoolDirectorRepository.shared;
}

MfaService buildMfaService(DotEnv env) {
  final enforce = (env['ENFORCE_PRIVILEGED_MFA'] ?? 'false').toLowerCase() == 'true';
  if (useMysqlRepositories(env)) {
    return MfaService(
      repository: MysqlMfaRepository(MysqlDatabase.shared(env)),
      enforcePrivilegedMfa: enforce,
    );
  }
  return MfaService(enforcePrivilegedMfa: enforce);
}

SubjectTeacherRepository buildSubjectTeacherRepository(DotEnv env) {
  if (useMysqlRepositories(env)) {
    final db = MysqlDatabase.shared(env);
    final lookup = MysqlStaffAssignmentLookup(db);
    return MysqlSubjectTeacherRepository(db, lookup.subjectAssignments);
  }
  return InMemorySubjectTeacherRepository();
}
