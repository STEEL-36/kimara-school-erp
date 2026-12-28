import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/core/auth/role_access.dart';
import 'package:school_erp_app/src/core/auth/user_role.dart';
import 'package:school_erp_app/src/features/authentication/providers/auth_provider.dart';
import 'package:school_erp_app/src/features/dashboard/data/dashboard_repository.dart';

final adminDashboardProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  final session = ref.watch(authSessionProvider);
  final repo = ref.watch(dashboardRepositoryProvider);
  if (session == null) return <String, dynamic>{};
  if (session.roles.contains(UserRole.parent)) {
    return repo.loadParentOverview();
  }
  if (session.roles.contains(UserRole.administration) ||
      session.roles.contains(UserRole.superAdmin)) {
    return repo.loadAdminOverview();
  }
  if (isHrOfficerOnly(session.roles)) {
    return repo.loadHrOverview();
  }
  return repo.loadRoleOverview();
});

final academicMasterDashboardProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  final repo = ref.watch(dashboardRepositoryProvider);
  return repo.loadAcademicMasterOverview();
});

final classTeacherDashboardProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  final repo = ref.watch(dashboardRepositoryProvider);
  return repo.loadClassTeacherOverview();
});

final subjectTeacherDashboardProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  final repo = ref.watch(dashboardRepositoryProvider);
  return repo.loadSubjectTeacherOverview();
});

final headDriverDashboardProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  final repo = ref.watch(dashboardRepositoryProvider);
  return repo.loadHeadDriverOverview();
});

final accountsStaffDashboardProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  final repo = ref.watch(dashboardRepositoryProvider);
  return repo.loadAccountsStaffOverview();
});

final driverDashboardProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  final repo = ref.watch(dashboardRepositoryProvider);
  return repo.loadDriverOverview();
});

final headBoardingDashboardProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  final repo = ref.watch(dashboardRepositoryProvider);
  return repo.loadHeadBoardingOverview();
});

final boardingGuardianDashboardProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  final repo = ref.watch(dashboardRepositoryProvider);
  return repo.loadBoardingGuardianOverview();
});

final disciplineOfficerDashboardProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  final repo = ref.watch(dashboardRepositoryProvider);
  return repo.loadDisciplineOfficerOverview();
});

final headChefDashboardProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  final repo = ref.watch(dashboardRepositoryProvider);
  return repo.loadHeadChefOverview();
});

final schoolDoctorDashboardProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  final repo = ref.watch(dashboardRepositoryProvider);
  return repo.loadSchoolDoctorOverview();
});

final schoolNurseDashboardProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  final repo = ref.watch(dashboardRepositoryProvider);
  return repo.loadSchoolNurseOverview();
});

final headSecurityDashboardProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  final repo = ref.watch(dashboardRepositoryProvider);
  return repo.loadHeadSecurityOverview();
});

final securityGuardDashboardProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  final repo = ref.watch(dashboardRepositoryProvider);
  return repo.loadSecurityGuardOverview();
});

final schoolSecretaryDashboardProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  final repo = ref.watch(dashboardRepositoryProvider);
  return repo.loadSchoolSecretaryOverview();
});

final printingOfficerDashboardProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  final repo = ref.watch(dashboardRepositoryProvider);
  return repo.loadPrintingOfficerOverview();
});

