import 'package:school_erp_app/src/features/headmaster/models/headmaster_support_session.dart';

const _roleApiPrefixes = <String, List<String>>{
  'academicMaster': ['/api/v1/academic-master', '/api/v1/academics', '/api/v1/academic-structure'],
  'classTeacher': ['/api/v1/class-teacher'],
  'subjectTeacher': ['/api/v1/subject-teacher'],
  'accountsStaff': ['/api/v1/finance'],
  'hrStaff': ['/api/v1/hr'],
  'headDriver': ['/api/v1/head-driver'],
  'driver': ['/api/v1/driver'],
  'headBoarding': ['/api/v1/head-boarding'],
  'boardingGuardian': ['/api/v1/boarding-guardian'],
  'schoolDoctor': ['/api/v1/school-doctor'],
  'schoolNurse': ['/api/v1/school-nurse'],
  'headSecurity': ['/api/v1/head-security'],
  'securityGuard': ['/api/v1/security-guard'],
  'disciplineOfficer': ['/api/v1/discipline-officer'],
  'headChef': ['/api/v1/head-chef'],
  'schoolSecretary': ['/api/v1/school-secretary'],
  'printingOfficer': ['/api/v1/printing-officer'],
};

bool shouldAttachHeadmasterSupportHeaders(String requestPath, HeadmasterSupportSession session) {
  final prefixes = _roleApiPrefixes[session.roleCode] ?? const <String>[];
  return prefixes.any(requestPath.startsWith);
}
