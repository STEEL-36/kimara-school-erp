import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:school_erp_app/src/config/modules/module_configs.dart';
import 'package:school_erp_app/src/core/config/deployment_config.dart';
import 'package:school_erp_app/src/core/auth/auth_session.dart';
import 'package:school_erp_app/src/core/auth/role_access.dart';
import 'package:school_erp_app/src/core/auth/user_role.dart';
import 'package:school_erp_app/src/features/academics/presentation/academic_unit_dashboards.dart';
import 'package:school_erp_app/src/features/academics/presentation/curriculum_management_page.dart';
import 'package:school_erp_app/src/features/academics/presentation/student_academic_management_page.dart';
import 'package:school_erp_app/src/features/academics/presentation/teacher_allocation_page.dart';
import 'package:school_erp_app/src/features/academics/presentation/academic_analytics_page.dart';
import 'package:school_erp_app/src/features/academics/presentation/academic_communications_page.dart';
import 'package:school_erp_app/src/features/academics/presentation/academic_year_management_page.dart';
import 'package:school_erp_app/src/features/academics/presentation/academic_master_dashboard_page.dart';
import 'package:school_erp_app/src/features/academics/presentation/academics_hub_page.dart';
import 'package:school_erp_app/src/features/academics/presentation/attendance_register_page.dart';
import 'package:school_erp_app/src/features/academics/presentation/examinations_management_page.dart';
import 'package:school_erp_app/src/features/academics/presentation/grading_schemes_page.dart';
import 'package:school_erp_app/src/features/academics/presentation/alumni_graduates_page.dart';
import 'package:school_erp_app/src/features/academics/presentation/alumni_detail_page.dart';
import 'package:school_erp_app/src/features/academics/presentation/marks_approval_page.dart';
import 'package:school_erp_app/src/features/academics/presentation/promotions_page.dart';
import 'package:school_erp_app/src/features/academics/presentation/report_cards_page.dart';
import 'package:school_erp_app/src/features/academics/presentation/result_processing_page.dart';
import 'package:school_erp_app/src/features/academics/presentation/subject_groups_page.dart';
import 'package:school_erp_app/src/features/academics/presentation/timetable_builder_page.dart';
import 'package:school_erp_app/src/features/timetable/presentation/timetable_engine_detail_page.dart';
import 'package:school_erp_app/src/features/timetable/presentation/timetable_engine_hub_page.dart';
import 'package:school_erp_app/src/features/timetable/presentation/timetable_schedule_view_page.dart';
import 'package:school_erp_app/src/features/automation/presentation/automation_hub_page.dart';
import 'package:school_erp_app/src/features/hr/presentation/hr_employee_enrollment_confirmation_page.dart';
import 'package:school_erp_app/src/features/hr/presentation/hr_employee_form_page.dart';
import 'package:school_erp_app/src/features/hr/presentation/hr_employees_batch_upload_page.dart';
import 'package:school_erp_app/src/features/hr/presentation/hr_extra_pages.dart';
import 'package:school_erp_app/src/features/hr/presentation/hr_dashboard_page.dart';
import 'package:school_erp_app/src/features/hr/presentation/hr_home_page.dart';
import 'package:school_erp_app/src/features/hr/presentation/hr_hub_page.dart';
import 'package:school_erp_app/src/features/class_teacher/presentation/class_teacher_academic_page.dart';
import 'package:school_erp_app/src/features/class_teacher/presentation/class_teacher_analytics_page.dart';
import 'package:school_erp_app/src/features/class_teacher/presentation/class_teacher_attendance_page.dart';
import 'package:school_erp_app/src/features/class_teacher/presentation/class_teacher_discipline_page.dart';
import 'package:school_erp_app/src/features/class_teacher/presentation/class_teacher_exams_page.dart';
import 'package:school_erp_app/src/features/class_teacher/presentation/class_teacher_dashboard_page.dart';
import 'package:school_erp_app/src/features/class_teacher/presentation/class_teacher_home_page.dart';
import 'package:school_erp_app/src/features/class_teacher/presentation/class_teacher_hub_page.dart';
import 'package:school_erp_app/src/features/class_teacher/presentation/class_teacher_parents_page.dart';
import 'package:school_erp_app/src/features/class_teacher/presentation/class_teacher_promotions_page.dart';
import 'package:school_erp_app/src/features/class_teacher/presentation/class_teacher_remarks_page.dart';
import 'package:school_erp_app/src/features/class_teacher/presentation/class_teacher_students_page.dart';
import 'package:school_erp_app/src/features/class_teacher/presentation/class_teacher_welfare_page.dart';
import 'package:school_erp_app/src/features/subject_teacher/presentation/subject_teacher_analytics_page.dart';
import 'package:school_erp_app/src/features/subject_teacher/presentation/subject_teacher_assessments_page.dart';
import 'package:school_erp_app/src/features/subject_teacher/presentation/subject_teacher_assignments_page.dart';
import 'package:school_erp_app/src/features/subject_teacher/presentation/subject_teacher_attendance_page.dart';
import 'package:school_erp_app/src/features/subject_teacher/presentation/subject_teacher_communication_page.dart';
import 'package:school_erp_app/src/features/subject_teacher/presentation/subject_teacher_diary_page.dart';
import 'package:school_erp_app/src/features/subject_teacher/presentation/subject_teacher_discipline_page.dart';
import 'package:school_erp_app/src/features/subject_teacher/presentation/subject_teacher_parents_page.dart';
import 'package:school_erp_app/src/features/subject_teacher/presentation/subject_teacher_remarks_page.dart';
import 'package:school_erp_app/src/features/subject_teacher/presentation/subject_teacher_student_leave_page.dart';
import 'package:school_erp_app/src/features/subject_teacher/presentation/subject_teacher_timetable_page.dart';
import 'package:school_erp_app/src/features/subject_teacher/presentation/subject_teacher_exams_page.dart';
import 'package:school_erp_app/src/features/subject_teacher/presentation/subject_teacher_homework_page.dart';
import 'package:school_erp_app/src/features/subject_teacher/presentation/subject_teacher_dashboard_page.dart';
import 'package:school_erp_app/src/features/subject_teacher/presentation/subject_teacher_home_page.dart';
import 'package:school_erp_app/src/features/subject_teacher/presentation/subject_teacher_hub_page.dart';
import 'package:school_erp_app/src/features/subject_teacher/presentation/subject_teacher_lessons_page.dart';
import 'package:school_erp_app/src/features/subject_teacher/presentation/subject_teacher_marks_page.dart';
import 'package:school_erp_app/src/features/subject_teacher/presentation/subject_teacher_materials_page.dart';
import 'package:school_erp_app/src/features/subject_teacher/presentation/subject_teacher_reports_page.dart';
import 'package:school_erp_app/src/features/subject_teacher/presentation/subject_teacher_students_page.dart';
import 'package:school_erp_app/src/features/subject_teacher/presentation/subject_teacher_syllabus_page.dart';
import 'package:school_erp_app/src/features/head_driver/presentation/head_driver_hub_page.dart';
import 'package:school_erp_app/src/features/head_driver/presentation/head_driver_operations_pages.dart';
import 'package:school_erp_app/src/features/head_driver/presentation/head_driver_support_pages.dart';
import 'package:school_erp_app/src/features/driver/presentation/driver_hub_page.dart';
import 'package:school_erp_app/src/features/driver/presentation/driver_operations_pages.dart';
import 'package:school_erp_app/src/features/driver/presentation/driver_support_pages.dart';
import 'package:school_erp_app/src/features/head_boarding/presentation/head_boarding_hub_page.dart';
import 'package:school_erp_app/src/features/head_boarding/presentation/head_boarding_operations_pages.dart';
import 'package:school_erp_app/src/features/head_boarding/presentation/head_boarding_student_leave_page.dart';
import 'package:school_erp_app/src/features/head_boarding/presentation/head_boarding_welfare_pages.dart';
import 'package:school_erp_app/src/features/boarding_guardian/presentation/boarding_guardian_hub_page.dart';
import 'package:school_erp_app/src/features/boarding_guardian/presentation/boarding_guardian_pages.dart';
import 'package:school_erp_app/src/features/discipline_officer/presentation/discipline_officer_dashboard_page.dart';
import 'package:school_erp_app/src/features/discipline_officer/presentation/discipline_officer_home_page.dart';
import 'package:school_erp_app/src/features/discipline_officer/presentation/discipline_officer_hub_page.dart';
import 'package:school_erp_app/src/features/discipline_officer/presentation/discipline_officer_pages.dart';
import 'package:school_erp_app/src/features/head_chef/presentation/head_chef_hub_page.dart';
import 'package:school_erp_app/src/features/head_chef/presentation/head_chef_pages.dart';
import 'package:school_erp_app/src/features/school_doctor/presentation/school_doctor_hub_page.dart';
import 'package:school_erp_app/src/features/school_doctor/presentation/school_doctor_pages.dart';
import 'package:school_erp_app/src/features/school_nurse/presentation/school_nurse_hub_page.dart';
import 'package:school_erp_app/src/features/school_nurse/presentation/school_nurse_pages.dart';
import 'package:school_erp_app/src/features/head_security/presentation/head_security_hub_page.dart';
import 'package:school_erp_app/src/features/head_security/presentation/head_security_pages.dart';
import 'package:school_erp_app/src/features/security_guard/presentation/security_guard_hub_page.dart';
import 'package:school_erp_app/src/features/security_guard/presentation/security_guard_pages.dart';
import 'package:school_erp_app/src/features/school_secretary/presentation/school_secretary_hub_page.dart';
import 'package:school_erp_app/src/features/school_secretary/presentation/school_secretary_pages.dart';
import 'package:school_erp_app/src/features/school_director/presentation/school_director_dashboard_page.dart';
import 'package:school_erp_app/src/features/school_director/presentation/school_director_hub_page.dart';
import 'package:school_erp_app/src/features/school_director/presentation/school_director_pages.dart';
import 'package:school_erp_app/src/features/headmaster/presentation/headmaster_hub_page.dart';
import 'package:school_erp_app/src/features/headmaster/presentation/headmaster_support_staff_picker_page.dart';
import 'package:school_erp_app/src/features/headmaster/presentation/headmaster_school_statistics_page.dart';
import 'package:school_erp_app/src/features/headmaster/presentation/headmaster_pages.dart';
import 'package:school_erp_app/src/features/printing_officer/presentation/printing_officer_hub_page.dart';
import 'package:school_erp_app/src/features/printing_officer/presentation/printing_officer_pages.dart';
import 'package:school_erp_app/src/features/parent/presentation/parent_pages.dart';
import 'package:school_erp_app/src/features/authentication/presentation/change_password_page.dart';
import 'package:school_erp_app/src/features/authentication/presentation/login_page.dart';
import 'package:school_erp_app/src/features/authentication/providers/auth_provider.dart';
import 'package:school_erp_app/src/features/boarding/presentation/boarding_hub_page.dart';
import 'package:school_erp_app/src/features/dashboard/presentation/dashboard_page.dart';
import 'package:school_erp_app/src/features/enterprise_suite/presentation/enterprise_suite_page.dart';
import 'package:school_erp_app/src/features/enterprise_suite/presentation/enterprise_operations_hub_page.dart';
import 'package:school_erp_app/src/features/enterprise_suite/presentation/staff_material_request_page.dart';
import 'package:school_erp_app/src/features/enterprise_suite/presentation/necta_results_page.dart';
import 'package:school_erp_app/src/features/enterprise_suite/presentation/public_apply_verify_page.dart';
import 'package:school_erp_app/src/features/enterprise_suite/presentation/student_portal_page.dart';
import 'package:school_erp_app/src/features/discipline/presentation/discipline_hub_page.dart';
import 'package:school_erp_app/src/features/discipline/presentation/staff_discipline_report_page.dart';
import 'package:school_erp_app/src/features/finance/presentation/fee_receipt_page.dart';
import 'package:school_erp_app/src/features/finance/presentation/finance_categories_page.dart';
import 'package:school_erp_app/src/features/finance/presentation/finance_hub_page.dart';
import 'package:school_erp_app/src/features/finance/presentation/finance_invoices_page.dart';
import 'package:school_erp_app/src/features/finance/presentation/finance_payment_page.dart';
import 'package:school_erp_app/src/features/finance/presentation/finance_extended_pages.dart';
import 'package:school_erp_app/src/features/finance/presentation/finance_sod_workspace_page.dart';
import 'package:school_erp_app/src/features/finance/presentation/finance_statements_page.dart';
import 'package:school_erp_app/src/features/school_director/presentation/school_director_audit_page.dart';
import 'package:school_erp_app/src/features/health/presentation/health_hub_page.dart';
import 'package:school_erp_app/src/features/kitchen/presentation/kitchen_hub_page.dart';
import 'package:school_erp_app/src/features/communication_center/presentation/communication_center_approvals_page.dart';
import 'package:school_erp_app/src/features/communication_center/presentation/communication_center_audit_page.dart';
import 'package:school_erp_app/src/features/communication_center/presentation/communication_center_compose_page.dart';
import 'package:school_erp_app/src/features/communication_center/presentation/communication_center_hub_page.dart';
import 'package:school_erp_app/src/features/communication_center/presentation/communication_center_inbox_page.dart';
import 'package:school_erp_app/src/features/communication_center/presentation/notification_center_page.dart';
import 'package:school_erp_app/src/features/parents/presentation/parents_hub_page.dart';
import 'package:school_erp_app/src/features/security/presentation/security_hub_page.dart';
import 'package:school_erp_app/src/features/students/presentation/student_admission_confirmation_page.dart';
import 'package:school_erp_app/src/features/students/presentation/student_record_page.dart';
import 'package:school_erp_app/src/features/students/domain/student_detail.dart';
import 'package:school_erp_app/src/features/students/presentation/student_pending_assignments_page.dart';
import 'package:school_erp_app/src/features/students/presentation/students_admit_page.dart';
import 'package:school_erp_app/src/features/students/presentation/students_edit_page.dart';
import 'package:school_erp_app/src/features/students/presentation/students_batch_upload_page.dart';
import 'package:school_erp_app/src/features/system_owner/presentation/system_owner_platform_analytics_page.dart';
import 'package:school_erp_app/src/features/system_owner/presentation/system_owner_pages.dart';
import 'package:school_erp_app/src/features/system_owner/presentation/system_owner_school_control_panel_page.dart';
import 'package:school_erp_app/src/features/system_owner/presentation/system_owner_workflow_pages.dart';
import 'package:school_erp_app/src/features/student_leave/presentation/staff_leave_pending_page.dart';
import 'package:school_erp_app/src/features/student_leave/presentation/student_leave_detail_page.dart';
import 'package:school_erp_app/src/features/student_leave/presentation/student_leave_reports_page.dart';
import 'package:school_erp_app/src/features/students/presentation/students_hub_page.dart';
import 'package:school_erp_app/src/features/students/presentation/students_page.dart';
import 'package:school_erp_app/src/features/transport/presentation/transport_hub_page.dart';
import 'package:school_erp_app/src/features/workflow/presentation/systems_workflows_page.dart';
import 'package:school_erp_app/src/features/workflow/presentation/workflow_analytics_page.dart';
import 'package:school_erp_app/src/features/workflow/presentation/workflow_hub_page.dart';
import 'package:school_erp_app/src/features/workflow/presentation/workflow_page.dart';
import 'package:school_erp_app/src/features/workflow/presentation/workflow_policy_settings_page.dart';
import 'package:school_erp_app/src/features/workflow/presentation/workflow_timeline_page.dart';
import 'package:school_erp_app/src/shared/layouts/adaptive_shell.dart';
import 'package:school_erp_app/src/shared/presentation/academics_section_page.dart';
import 'package:school_erp_app/src/shared/presentation/module_section_page.dart';
import 'package:school_erp_app/src/features/audit/presentation/compliance_center_page.dart';
import 'package:school_erp_app/src/features/executive/presentation/executive_command_center_page.dart';
import 'package:school_erp_app/src/features/import/presentation/data_import_center_page.dart';
import 'package:school_erp_app/src/features/onboarding/presentation/school_onboarding_wizard_page.dart';
import 'package:school_erp_app/src/features/settings/presentation/enterprise_settings_center_page.dart';
import 'package:school_erp_app/src/features/settings/presentation/appearance_settings_page.dart';
import 'package:school_erp_app/src/features/settings/presentation/school_brand_colors_page.dart';
import 'package:school_erp_app/src/features/settings/presentation/school_document_branding_page.dart';
import 'package:school_erp_app/src/features/settings/presentation/institution_setup_pages.dart';
import 'package:school_erp_app/src/features/ops/presentation/ops_health_dashboard_page.dart';
import 'package:school_erp_app/src/features/calendar/presentation/calendar_page.dart';
import 'package:school_erp_app/src/features/reports/presentation/enterprise_reporting_hub_page.dart';
import 'package:school_erp_app/src/features/reports/presentation/reports_page.dart';
import 'package:school_erp_app/src/features/administration/presentation/school_administration_hub_page.dart';
import 'package:school_erp_app/src/features/administration/presentation/school_staff_accounts_page.dart';

bool _routerRefreshNeeded(AuthSession? prev, AuthSession? next) {
  if ((prev == null) != (next == null)) return true;
  if (prev == null || next == null) return false;
  return prev.userId != next.userId ||
      prev.mustChangePassword != next.mustChangePassword ||
      prev.activeSchoolId != next.activeSchoolId ||
      prev.activeAcademicUnit != next.activeAcademicUnit ||
      prev.activeRoleCode != next.activeRoleCode ||
      prev.roles != next.roles;
}

final appRouterProvider = Provider<GoRouter>((ref) {
  final refresh = ValueNotifier<int>(0);
  ref.listen(authSessionProvider, (prev, next) {
    if (_routerRefreshNeeded(prev, next)) refresh.value++;
  });
  if (kIsWeb) {
    ref.listen(sessionRestoreProvider, (prev, next) {
      if (prev?.isLoading == true && !next.isLoading) refresh.value++;
    });
  }
  ref.onDispose(refresh.dispose);

  return GoRouter(
    initialLocation: '/login',
    refreshListenable: refresh,
    redirect: (context, state) {
      final session = ref.read(authSessionProvider);
      final path = state.uri.path;
      final loggingIn = path == '/login';
      final isPublicPortal = path == '/apply' || path == '/verify-document';
      final changingPassword = path == '/change-password';

      if (isPublicPortal) return null;

      if (session == null) {
        if (kIsWeb && ref.read(sessionRestoreProvider).isLoading) return null;
        return loggingIn ? null : '/login';
      }

      if (session.accessToken.isEmpty) {
        return loggingIn ? null : '/login';
      }

      if (session.mustChangePassword) {
        return changingPassword ? null : '/change-password';
      }

      if (changingPassword) {
        return homeRouteForSession(session);
      }

      if (loggingIn) {
        return homeRouteForSession(session);
      }

      if (!canAccessRoute(
        session.roles,
        path,
        extraModuleAccess: session.extraModuleAccess,
      )) {
        return homeRouteForSession(session);
      }

      if (DeploymentConfig.singleInstitution && path.startsWith('/system-owner/schools')) {
        return '/settings';
      }

      return null;
    },
    routes: [
      GoRoute(
        path: '/login',
        builder: (_, __) => const LoginPage(),
      ),
      GoRoute(
        path: '/apply',
        builder: (_, __) => const PublicApplyAndVerifyPage(initialTab: 0),
      ),
      GoRoute(
        path: '/verify-document',
        builder: (_, state) => PublicApplyAndVerifyPage(
          initialTab: 1,
          initialCode: state.uri.queryParameters['code'],
        ),
      ),
      GoRoute(
        path: '/change-password',
        builder: (_, __) => const ChangePasswordPage(),
      ),
      ShellRoute(
        builder: (_, __, child) => AdaptiveShell(child: child),
        routes: [
          GoRoute(path: '/dashboard', builder: (_, __) => const DashboardPage()),
          GoRoute(path: '/academic-master', builder: (_, __) => const AcademicMasterDashboardPage()),
          GoRoute(
            path: '/class-teacher',
            builder: (_, __) => const ClassTeacherHomePage(),
            routes: [
              GoRoute(path: 'dashboard', builder: (_, __) => const ClassTeacherDashboardPage()),
              GoRoute(path: 'modules', builder: (_, __) => const ClassTeacherHubPage()),
              GoRoute(path: 'students', builder: (_, __) => const ClassTeacherStudentsPage()),
              GoRoute(path: 'attendance', builder: (_, __) => const ClassTeacherAttendancePage()),
              GoRoute(path: 'academic', builder: (_, __) => const ClassTeacherAcademicPage()),
              GoRoute(path: 'remarks', builder: (_, __) => const ClassTeacherRemarksPage()),
              GoRoute(path: 'discipline', builder: (_, __) => const ClassTeacherDisciplinePage()),
              GoRoute(path: 'parents', builder: (_, __) => const ClassTeacherParentsPage()),
              GoRoute(path: 'welfare', builder: (_, __) => const ClassTeacherWelfarePage()),
              GoRoute(path: 'exams', builder: (_, __) => const ClassTeacherExamsPage()),
              GoRoute(path: 'promotions', builder: (_, __) => const ClassTeacherPromotionsPage()),
              GoRoute(path: 'analytics', builder: (_, __) => const ClassTeacherAnalyticsPage()),
            ],
          ),
          GoRoute(
            path: '/subject-teacher',
            builder: (_, __) => const SubjectTeacherHomePage(),
            routes: [
              GoRoute(path: 'dashboard', builder: (_, __) => const SubjectTeacherDashboardPage()),
              GoRoute(path: 'modules', builder: (_, __) => const SubjectTeacherHubPage()),
              GoRoute(path: 'timetable', builder: (_, __) => const SubjectTeacherTimetablePage()),
              GoRoute(path: 'assignments', builder: (_, __) => const SubjectTeacherAssignmentsPage()),
              GoRoute(path: 'remarks', builder: (_, __) => const SubjectTeacherRemarksPage()),
              GoRoute(path: 'parents', builder: (_, __) => const SubjectTeacherParentsPage()),
              GoRoute(path: 'discipline', builder: (_, __) => const SubjectTeacherDisciplinePage()),
              GoRoute(path: 'diary', builder: (_, __) => const SubjectTeacherDiaryPage()),
              GoRoute(path: 'student-leave', builder: (_, __) => const SubjectTeacherStudentLeavePage()),
              GoRoute(path: 'students', builder: (_, __) => const SubjectTeacherStudentsPage()),
              GoRoute(path: 'lessons', builder: (_, __) => const SubjectTeacherLessonsPage()),
              GoRoute(path: 'syllabus', builder: (_, __) => const SubjectTeacherSyllabusPage()),
              GoRoute(path: 'attendance', builder: (_, __) => const SubjectTeacherAttendancePage()),
              GoRoute(path: 'homework', builder: (_, __) => const SubjectTeacherHomeworkPage()),
              GoRoute(path: 'assessments', builder: (_, __) => const SubjectTeacherAssessmentsPage()),
              GoRoute(path: 'marks', builder: (_, __) => const SubjectTeacherMarksPage()),
              GoRoute(path: 'analytics', builder: (_, __) => const SubjectTeacherAnalyticsPage()),
              GoRoute(path: 'exams', builder: (_, __) => const SubjectTeacherExamsPage()),
              GoRoute(path: 'materials', builder: (_, __) => const SubjectTeacherMaterialsPage()),
              GoRoute(path: 'communication', builder: (_, __) => const SubjectTeacherCommunicationPage()),
              GoRoute(path: 'reports', builder: (_, __) => const SubjectTeacherReportsPage()),
            ],
          ),
          GoRoute(
            path: '/head-driver',
            builder: (_, __) => const HeadDriverHubPage(),
            routes: [
              GoRoute(path: 'vehicles', builder: (_, __) => const HeadDriverVehiclesPage()),
              GoRoute(path: 'maintenance', builder: (_, __) => const HeadDriverMaintenancePage()),
              GoRoute(path: 'drivers', builder: (_, __) => const HeadDriverDriversPage()),
              GoRoute(path: 'routes', builder: (_, __) => const HeadDriverRoutesPage()),
              GoRoute(path: 'students', builder: (_, __) => const HeadDriverStudentsPage()),
              GoRoute(path: 'trips', builder: (_, __) => const HeadDriverTripsPage()),
              GoRoute(path: 'fuel', builder: (_, __) => const HeadDriverFuelPage()),
              GoRoute(path: 'incidents', builder: (_, __) => const HeadDriverIncidentsPage()),
              GoRoute(path: 'compliance', builder: (_, __) => const HeadDriverCompliancePage()),
              GoRoute(path: 'reports', builder: (_, __) => const HeadDriverReportsPage()),
              GoRoute(path: 'communication', builder: (_, __) => const HeadDriverCommunicationPage()),
            ],
          ),
          GoRoute(
            path: '/driver',
            builder: (_, __) => const DriverHubPage(),
            routes: [
              GoRoute(path: 'vehicle', builder: (_, __) => const DriverVehiclePage()),
              GoRoute(path: 'route', builder: (_, __) => const DriverRoutePage()),
              GoRoute(path: 'inspection', builder: (_, __) => const DriverInspectionPage()),
              GoRoute(path: 'passengers', builder: (_, __) => const DriverPassengersPage()),
              GoRoute(path: 'trip', builder: (_, __) => const DriverTripPage()),
              GoRoute(path: 'fuel', builder: (_, __) => const DriverFuelPage()),
              GoRoute(path: 'incidents', builder: (_, __) => const DriverIncidentsPage()),
              GoRoute(path: 'maintenance', builder: (_, __) => const DriverMaintenancePage()),
              GoRoute(path: 'messages', builder: (_, __) => const DriverMessagesPage()),
              GoRoute(path: 'reports', builder: (_, __) => const DriverReportsPage()),
            ],
          ),
          GoRoute(
            path: '/head-boarding',
            builder: (_, __) => const HeadBoardingHubPage(),
            routes: [
              GoRoute(path: 'hostels', builder: (_, __) => const HeadBoardingHostelsPage()),
              GoRoute(path: 'allocations', builder: (_, __) => const HeadBoardingAllocationsPage()),
              GoRoute(path: 'transfers', builder: (_, __) => const HeadBoardingTransfersPage()),
              GoRoute(path: 'students', builder: (_, __) => const HeadBoardingStudentsPage()),
              GoRoute(path: 'check-in-out', builder: (_, __) => const HeadBoardingCheckInOutPage()),
              GoRoute(path: 'attendance', builder: (_, __) => const HeadBoardingAttendancePage()),
              GoRoute(path: 'leave', builder: (_, __) => const HeadBoardingStudentLeavePage()),
              GoRoute(path: 'welfare', builder: (_, __) => const HeadBoardingWelfarePage()),
              GoRoute(path: 'health', builder: (_, __) => const HeadBoardingHealthPage()),
              GoRoute(path: 'discipline', builder: (_, __) => const HeadBoardingDisciplinePage()),
              GoRoute(path: 'visitors', builder: (_, __) => const HeadBoardingVisitorsPage()),
              GoRoute(path: 'maintenance', builder: (_, __) => const HeadBoardingMaintenancePage()),
              GoRoute(path: 'lost-found', builder: (_, __) => const HeadBoardingLostFoundPage()),
              GoRoute(path: 'communication', builder: (_, __) => const HeadBoardingCommunicationPage()),
              GoRoute(path: 'reports', builder: (_, __) => const HeadBoardingReportsPage()),
              GoRoute(
                path: 'pending-admissions',
                builder: (_, __) => const StudentPendingAssignmentsPage(area: StudentAssignmentArea.boardingDormitory),
              ),
            ],
          ),
          GoRoute(
            path: '/boarding-guardian',
            builder: (_, __) => const BoardingGuardianHubPage(),
            routes: [
              GoRoute(path: 'students', builder: (_, __) => const BoardingGuardianStudentsPage()),
              GoRoute(path: 'attendance', builder: (_, __) => const BoardingGuardianAttendancePage()),
              GoRoute(path: 'welfare', builder: (_, __) => const BoardingGuardianWelfarePage()),
              GoRoute(path: 'health', builder: (_, __) => const BoardingGuardianHealthPage()),
              GoRoute(path: 'discipline', builder: (_, __) => const BoardingGuardianDisciplinePage()),
              GoRoute(path: 'inspection', builder: (_, __) => const BoardingGuardianInspectionPage()),
              GoRoute(path: 'leave', builder: (_, __) => const BoardingGuardianLeavePage()),
              GoRoute(path: 'visitors', builder: (_, __) => const BoardingGuardianVisitorsPage()),
              GoRoute(path: 'maintenance', builder: (_, __) => const BoardingGuardianMaintenancePage()),
              GoRoute(path: 'reports', builder: (_, __) => const BoardingGuardianReportsPage()),
              GoRoute(
                path: 'pending-admissions',
                builder: (_, __) => const StudentPendingAssignmentsPage(area: StudentAssignmentArea.boardingBed),
              ),
            ],
          ),
          GoRoute(
            path: '/discipline-officer',
            builder: (_, __) => const DisciplineOfficerHomePage(),
            routes: [
              GoRoute(path: 'dashboard', builder: (_, __) => const DisciplineOfficerDashboardPage()),
              GoRoute(path: 'modules', builder: (_, __) => const DisciplineOfficerHubPage()),
              GoRoute(path: 'cases', builder: (_, __) => const DisciplineOfficerCasesPage()),
              GoRoute(path: 'investigations', builder: (_, __) => const DisciplineOfficerInvestigationsPage()),
              GoRoute(path: 'behavior', builder: (_, __) => const DisciplineOfficerBehaviorPage()),
              GoRoute(path: 'warnings', builder: (_, __) => const DisciplineOfficerWarningsPage()),
              GoRoute(path: 'suspensions', builder: (_, __) => const DisciplineOfficerSuspensionsPage()),
              GoRoute(path: 'expulsions', builder: (_, __) => const DisciplineOfficerExpulsionsPage()),
              GoRoute(path: 'referrals', builder: (_, __) => const DisciplineOfficerReferralsPage()),
              GoRoute(path: 'communications', builder: (_, __) => const DisciplineOfficerCommunicationsPage()),
              GoRoute(path: 'positive-conduct', builder: (_, __) => const DisciplineOfficerPositiveConductPage()),
              GoRoute(path: 'rules', builder: (_, __) => const DisciplineOfficerRulesPage()),
              GoRoute(path: 'reports', builder: (_, __) => const DisciplineOfficerReportsPage()),
            ],
          ),
          GoRoute(
            path: '/head-chef',
            builder: (_, __) => const HeadChefHubPage(),
            routes: [
              GoRoute(path: 'meal-plans', builder: (_, __) => const HeadChefMealPlansPage()),
              GoRoute(path: 'menus', builder: (_, __) => const HeadChefMenusPage()),
              GoRoute(path: 'meal-allocation', builder: (_, __) => const HeadChefMealAllocationPage()),
              GoRoute(path: 'special-diets', builder: (_, __) => const HeadChefSpecialDietsPage()),
              GoRoute(path: 'inventory', builder: (_, __) => const HeadChefInventoryPage()),
              GoRoute(path: 'stock-requests', builder: (_, __) => const HeadChefStockRequestsPage()),
              GoRoute(path: 'staff', builder: (_, __) => const HeadChefStaffPage()),
              GoRoute(path: 'preparation', builder: (_, __) => const HeadChefPreparationPage()),
              GoRoute(path: 'hygiene', builder: (_, __) => const HeadChefHygienePage()),
              GoRoute(path: 'equipment', builder: (_, __) => const HeadChefEquipmentPage()),
              GoRoute(path: 'meal-service', builder: (_, __) => const HeadChefMealServicePage()),
              GoRoute(path: 'wastage', builder: (_, __) => const HeadChefWastagePage()),
              GoRoute(path: 'communications', builder: (_, __) => const HeadChefCommunicationsPage()),
              GoRoute(path: 'reports', builder: (_, __) => const HeadChefReportsPage()),
            ],
          ),
          GoRoute(
            path: '/school-doctor',
            builder: (_, __) => const SchoolDoctorHubPage(),
            routes: [
              GoRoute(path: 'profiles', builder: (_, __) => const SchoolDoctorProfilesPage()),
              GoRoute(path: 'visits', builder: (_, __) => const SchoolDoctorVisitsPage()),
              GoRoute(path: 'sick-bay', builder: (_, __) => const SchoolDoctorSickBayPage()),
              GoRoute(path: 'referrals', builder: (_, __) => const SchoolDoctorReferralsPage()),
              GoRoute(path: 'medical-leave', builder: (_, __) => const SchoolDoctorMedicalLeavePage()),
              GoRoute(path: 'medication', builder: (_, __) => const SchoolDoctorMedicationPage()),
              GoRoute(path: 'emergencies', builder: (_, __) => const SchoolDoctorEmergenciesPage()),
              GoRoute(path: 'screenings', builder: (_, __) => const SchoolDoctorScreeningsPage()),
              GoRoute(path: 'chronic-conditions', builder: (_, __) => const SchoolDoctorChronicPage()),
              GoRoute(path: 'sports-clearance', builder: (_, __) => const SchoolDoctorSportsClearancePage()),
              GoRoute(path: 'communications', builder: (_, __) => const SchoolDoctorCommunicationsPage()),
              GoRoute(path: 'reports', builder: (_, __) => const SchoolDoctorReportsPage()),
            ],
          ),
          GoRoute(
            path: '/school-nurse',
            builder: (_, __) => const SchoolNurseHubPage(),
            routes: [
              GoRoute(path: 'visits', builder: (_, __) => const SchoolNurseVisitsPage()),
              GoRoute(path: 'sick-bay', builder: (_, __) => const SchoolNurseSickBayPage()),
              GoRoute(path: 'medication', builder: (_, __) => const SchoolNurseMedicationPage()),
              GoRoute(path: 'profiles', builder: (_, __) => const SchoolNurseProfilesPage()),
              GoRoute(path: 'referrals', builder: (_, __) => const SchoolNurseReferralsPage()),
              GoRoute(path: 'medical-leave', builder: (_, __) => const SchoolNurseMedicalLeavePage()),
              GoRoute(path: 'chronic-conditions', builder: (_, __) => const SchoolNurseChronicPage()),
              GoRoute(path: 'emergencies', builder: (_, __) => const SchoolNurseEmergenciesPage()),
              GoRoute(path: 'communications', builder: (_, __) => const SchoolNurseCommunicationsPage()),
              GoRoute(path: 'daily-log', builder: (_, __) => const SchoolNurseDailyLogPage()),
            ],
          ),
          GoRoute(
            path: '/head-security',
            builder: (_, __) => const HeadSecurityHubPage(),
            routes: [
              GoRoute(path: 'personnel', builder: (_, __) => const HeadSecurityPersonnelPage()),
              GoRoute(path: 'rosters', builder: (_, __) => const HeadSecurityRostersPage()),
              GoRoute(path: 'access-control', builder: (_, __) => const HeadSecurityAccessControlPage()),
              GoRoute(path: 'visitors', builder: (_, __) => const HeadSecurityVisitorsPage()),
              GoRoute(path: 'vehicles', builder: (_, __) => const HeadSecurityVehiclesPage()),
              GoRoute(path: 'incidents', builder: (_, __) => const HeadSecurityIncidentsPage()),
              GoRoute(path: 'investigations', builder: (_, __) => const HeadSecurityInvestigationsPage()),
              GoRoute(path: 'student-safety', builder: (_, __) => const HeadSecurityStudentSafetyPage()),
              GoRoute(path: 'emergencies', builder: (_, __) => const HeadSecurityEmergenciesPage()),
              GoRoute(path: 'drills', builder: (_, __) => const HeadSecurityDrillsPage()),
              GoRoute(path: 'cctv', builder: (_, __) => const HeadSecurityCctvPage()),
              GoRoute(path: 'patrols', builder: (_, __) => const HeadSecurityPatrolsPage()),
              GoRoute(path: 'lost-found', builder: (_, __) => const HeadSecurityLostFoundPage()),
              GoRoute(path: 'equipment', builder: (_, __) => const HeadSecurityEquipmentPage()),
              GoRoute(path: 'communications', builder: (_, __) => const HeadSecurityCommunicationsPage()),
              GoRoute(path: 'reports', builder: (_, __) => const HeadSecurityReportsPage()),
            ],
          ),
          GoRoute(
            path: '/security-guard',
            builder: (_, __) => const SecurityGuardHubPage(),
            routes: [
              GoRoute(path: 'duty', builder: (_, __) => const SecurityGuardDutyPage()),
              GoRoute(path: 'visitors', builder: (_, __) => const SecurityGuardVisitorsPage()),
              GoRoute(path: 'student-exits', builder: (_, __) => const SecurityGuardStudentExitsPage()),
              GoRoute(path: 'vehicles', builder: (_, __) => const SecurityGuardVehiclesPage()),
              GoRoute(path: 'patrols', builder: (_, __) => const SecurityGuardPatrolsPage()),
              GoRoute(path: 'incidents', builder: (_, __) => const SecurityGuardIncidentsPage()),
              GoRoute(path: 'emergencies', builder: (_, __) => const SecurityGuardEmergenciesPage()),
              GoRoute(path: 'missing-students', builder: (_, __) => const SecurityGuardMissingStudentsPage()),
              GoRoute(path: 'lost-found', builder: (_, __) => const SecurityGuardLostFoundPage()),
              GoRoute(path: 'equipment', builder: (_, __) => const SecurityGuardEquipmentPage()),
              GoRoute(path: 'communications', builder: (_, __) => const SecurityGuardCommunicationsPage()),
              GoRoute(path: 'reports', builder: (_, __) => const SecurityGuardReportsPage()),
            ],
          ),
          GoRoute(
            path: '/school-secretary',
            builder: (_, __) => const SchoolSecretaryHubPage(),
            routes: [
              GoRoute(path: 'students', builder: (_, __) => const SchoolSecretaryStudentsPage()),
              GoRoute(path: 'staff', builder: (_, __) => const SchoolSecretaryStaffPage()),
              GoRoute(path: 'correspondence', builder: (_, __) => const SchoolSecretaryCorrespondencePage()),
              GoRoute(path: 'meetings', builder: (_, __) => const SchoolSecretaryMeetingsPage()),
              GoRoute(path: 'visitors', builder: (_, __) => const SchoolSecretaryVisitorsPage()),
              GoRoute(path: 'documents', builder: (_, __) => const SchoolSecretaryDocumentsPage()),
              GoRoute(path: 'certificates', builder: (_, __) => const SchoolSecretaryCertificatesPage()),
              GoRoute(path: 'communications', builder: (_, __) => const SchoolSecretaryCommunicationsPage()),
              GoRoute(path: 'admissions', builder: (_, __) => const SchoolSecretaryAdmissionsPage()),
              GoRoute(path: 'reports', builder: (_, __) => const SchoolSecretaryReportsPage()),
            ],
          ),
          GoRoute(
            path: '/headmaster',
            builder: (_, __) => const HeadmasterHubPage(),
            routes: [
              GoRoute(path: 'lower', builder: (_, __) => const LowerHeadmasterDashboardPage()),
              GoRoute(path: 'secondary', builder: (_, __) => const SecondaryHeadmasterDashboardPage()),
              GoRoute(path: 'admissions', builder: (_, __) => const HeadmasterAdmissionsPage()),
              GoRoute(path: 'students', builder: (_, __) => const HeadmasterStudentsPage()),
              GoRoute(path: 'academics', builder: (_, __) => const HeadmasterAcademicsPage()),
              GoRoute(path: 'staff', builder: (_, __) => const HeadmasterStaffPage()),
              GoRoute(path: 'discipline', builder: (_, __) => const HeadmasterDisciplinePage()),
              GoRoute(path: 'communications', builder: (_, __) => const HeadmasterCommunicationsPage()),
              GoRoute(path: 'hostel', builder: (_, __) => const HeadmasterHostelPage()),
              GoRoute(path: 'security', builder: (_, __) => const HeadmasterSecurityPage()),
              GoRoute(path: 'health', builder: (_, __) => const HeadmasterHealthPage()),
              GoRoute(path: 'transport', builder: (_, __) => const HeadmasterTransportPage()),
              GoRoute(path: 'kitchen', builder: (_, __) => const HeadmasterKitchenPage()),
              GoRoute(path: 'reports', builder: (_, __) => const HeadmasterReportsPage()),
              GoRoute(path: 'approvals', builder: (_, __) => const HeadmasterApprovalsPage()),
              GoRoute(path: 'statistics', builder: (_, __) => const HeadmasterSchoolStatisticsPage()),
              GoRoute(path: 'report-cards', builder: (_, __) => const HeadmasterReportCardsPage()),
              GoRoute(path: 'audit', builder: (_, __) => const HeadmasterAuditPage()),
              GoRoute(
                path: 'modules',
                builder: (_, __) => const HeadmasterHubPage(initialSupportExpanded: true),
              ),
              GoRoute(
                path: 'support/staff/:moduleId',
                builder: (_, state) => HeadmasterSupportStaffPickerPage(
                  moduleId: state.pathParameters['moduleId'] ?? '',
                ),
              ),
            ],
          ),
          GoRoute(
            path: '/institution-director',
            redirect: (_, __) => '/school-director',
          ),
          GoRoute(
            path: '/school-director',
            builder: (_, __) => const SchoolDirectorHubPage(),
            routes: [
              GoRoute(path: 'institution', builder: (_, __) => const SchoolDirectorDashboardPage()),
              GoRoute(path: 'approvals', builder: (_, __) => const SchoolDirectorApprovalsPage()),
              GoRoute(path: 'analytics', builder: (_, __) => const SchoolDirectorAnalyticsPage()),
              GoRoute(path: 'departments', builder: (_, __) => const SchoolDirectorDepartmentsPage()),
              GoRoute(path: 'communications', builder: (_, __) => const SchoolDirectorCommunicationsPage()),
              GoRoute(path: 'strategic-planning', builder: (_, __) => const SchoolDirectorStrategicPlanningPage()),
              GoRoute(path: 'risk-compliance', builder: (_, __) => const SchoolDirectorRiskCompliancePage()),
              GoRoute(path: 'admissions', builder: (_, __) => const SchoolDirectorAdmissionsPage()),
              GoRoute(path: 'reports', builder: (_, __) => const SchoolDirectorReportsPage()),
              GoRoute(path: 'audit', builder: (_, __) => const SchoolDirectorAuditPage()),
            ],
          ),
          GoRoute(
            path: '/printing-officer',
            builder: (_, __) => const PrintingOfficerHubPage(),
            routes: [
              GoRoute(path: 'queue', builder: (_, __) => const PrintingOfficerQueuePage()),
              GoRoute(path: 'printers', builder: (_, __) => const PrintingOfficerPrintersPage()),
              GoRoute(path: 'inventory', builder: (_, __) => const PrintingOfficerInventoryPage()),
              GoRoute(path: 'scanning', builder: (_, __) => const PrintingOfficerScanningPage()),
              GoRoute(path: 'logs', builder: (_, __) => const PrintingOfficerLogsPage()),
              GoRoute(path: 'reports', builder: (_, __) => const PrintingOfficerReportsPage()),
            ],
          ),
          GoRoute(
            path: '/students',
            builder: (_, __) => const StudentsHubPage(),
            routes: [
              GoRoute(path: 'directory', builder: (_, __) => const StudentsPage()),
              GoRoute(path: 'admit', builder: (_, __) => const StudentsAdmitPage()),
              GoRoute(path: 'batch', builder: (_, __) => const StudentsBatchUploadPage()),
              GoRoute(
                path: ':studentId/edit',
                builder: (_, state) => StudentEditPage(
                  studentId: state.pathParameters['studentId'] ?? '',
                ),
              ),
              GoRoute(
                path: ':studentId/admission-confirmation',
                builder: (_, state) => StudentAdmissionConfirmationPage(
                  studentId: state.pathParameters['studentId'] ?? '',
                ),
              ),
              GoRoute(
                path: ':studentId',
                builder: (_, state) => StudentRecordPage(
                  studentId: state.pathParameters['studentId'] ?? '',
                ),
              ),
            ],
          ),
          GoRoute(
            path: '/academics',
            builder: (_, __) => const AcademicsHubPage(),
            routes: [
              GoRoute(path: 'classes', builder: (_, __) => const AcademicsSectionPage(tabIndex: 0)),
              GoRoute(path: 'subjects', builder: (_, __) => const AcademicsSectionPage(tabIndex: 1)),
              GoRoute(path: 'timetable', builder: (_, __) => const AcademicsSectionPage(tabIndex: 2)),
              GoRoute(path: 'attendance/register', builder: (_, __) => const AttendanceRegisterPage()),
              GoRoute(path: 'attendance', builder: (_, __) => const AcademicsSectionPage(tabIndex: 3)),
              GoRoute(path: 'exams', builder: (_, __) => const AcademicsSectionPage(tabIndex: 4)),
              GoRoute(
                path: 'pending-admissions',
                builder: (_, __) => const StudentPendingAssignmentsPage(area: StudentAssignmentArea.academic),
              ),
              GoRoute(path: 'students', builder: (_, __) => const StudentAcademicManagementPage()),
              GoRoute(path: 'academic-year', builder: (_, __) => const AcademicYearManagementPage()),
              GoRoute(path: 'lower', builder: (_, __) => const LowerAcademicDashboardPage()),
              GoRoute(path: 'secondary', builder: (_, __) => const SecondaryAcademicDashboardPage()),
              GoRoute(path: 'curriculum', builder: (_, __) => const CurriculumManagementPage()),
              GoRoute(path: 'subject-groups', builder: (_, __) => const SubjectGroupsPage()),
              GoRoute(path: 'teachers', builder: (_, __) => const TeacherAllocationPage()),
              GoRoute(path: 'teacher-allocation', builder: (_, __) => const TeacherAllocationPage()),
              GoRoute(path: 'timetable-builder', builder: (_, __) => const TimetableBuilderPage()),
              GoRoute(path: 'timetable-engine', builder: (_, __) => const TimetableEngineHubPage()),
              GoRoute(
                path: 'timetable-engine/:timetableId',
                builder: (_, state) => TimetableEngineDetailPage(
                  timetableId: state.pathParameters['timetableId'] ?? '',
                ),
              ),
              GoRoute(path: 'examinations', builder: (_, __) => const ExaminationsManagementPage()),
              GoRoute(path: 'marks', builder: (_, __) => const MarksApprovalPage()),
              GoRoute(path: 'grading', builder: (_, __) => const GradingSchemesPage()),
              GoRoute(path: 'results', builder: (_, __) => const ResultProcessingPage()),
              GoRoute(path: 'report-cards', builder: (_, __) => const ReportCardsPage()),
              GoRoute(path: 'promotions', builder: (_, __) => const PromotionsPage()),
              GoRoute(path: 'alumni', builder: (_, __) => const AlumniGraduatesPage()),
              GoRoute(
                path: 'alumni/:studentId',
                builder: (_, state) => AlumniDetailPage(studentId: state.pathParameters['studentId'] ?? ''),
              ),
              GoRoute(path: 'analytics', builder: (_, __) => const AcademicAnalyticsPage()),
              GoRoute(path: 'communications', builder: (_, __) => const AcademicCommunicationsPage()),
            ],
          ),
          GoRoute(
            path: '/finance',
            builder: (_, __) => const FinanceHubPage(),
            routes: [
              GoRoute(path: 'operations', builder: (_, __) => const FinanceSodWorkspacePage()),
              GoRoute(path: 'invoices', builder: (_, __) => const FinanceInvoicesPage()),
              GoRoute(
                path: 'payments',
                builder: (_, state) => FinancePaymentPage(
                  initialInvoiceId: state.uri.queryParameters['invoiceId'],
                ),
              ),
              GoRoute(path: 'categories', builder: (_, __) => const FinanceCategoriesPage()),
              GoRoute(path: 'scholarships', builder: (_, __) => const FinanceScholarshipsPage()),
              GoRoute(path: 'journal', builder: (_, __) => const FinanceJournalPage()),
              GoRoute(path: 'chart-of-accounts', builder: (_, __) => const FinanceChartOfAccountsPage()),
              GoRoute(path: 'billing-runs', builder: (_, __) => const FinanceBillingRunsPage()),
              GoRoute(path: 'statements', builder: (_, __) => const FinanceStatementsPage()),
              GoRoute(
                path: 'pending-admissions',
                builder: (_, __) => const StudentPendingAssignmentsPage(area: StudentAssignmentArea.finance),
              ),
              GoRoute(
                path: 'receipt/:invoiceId',
                builder: (_, state) => FeeReceiptPage(
                  invoiceId: state.pathParameters['invoiceId'] ?? '',
                ),
              ),
            ],
          ),
          GoRoute(
            path: '/hr',
            builder: (_, __) => const HrHomePage(),
            routes: [
              GoRoute(path: 'dashboard', builder: (_, __) => const HrDashboardPage()),
              GoRoute(path: 'modules', builder: (_, __) => const HrHubPage()),
              GoRoute(
                path: 'employees',
                builder: (_, __) => const HrEmployeesPage(),
                routes: [
                  GoRoute(path: 'new', builder: (_, __) => const HrEmployeeFormPage()),
                  GoRoute(path: 'batch', builder: (_, __) => const HrEmployeesBatchUploadPage()),
                  GoRoute(
                    path: ':employeeId/edit',
                    builder: (_, state) => HrEmployeeFormPage(employeeId: state.pathParameters['employeeId']),
                  ),
                  GoRoute(
                    path: ':employeeId/enrollment-confirmation',
                    builder: (_, state) => HrEmployeeEnrollmentConfirmationPage(
                      employeeId: state.pathParameters['employeeId'] ?? '',
                    ),
                  ),
                  GoRoute(
                    path: ':employeeId',
                    builder: (_, state) => HrEmployeeDetailPage(employeeId: state.pathParameters['employeeId'] ?? ''),
                  ),
                ],
              ),
              GoRoute(path: 'payroll', builder: (_, __) => const HrPayrollPage()),
              GoRoute(
                path: 'payroll/:runId/payslips',
                builder: (_, state) => HrPayslipsPage(
                  payrollRunId: state.pathParameters['runId'] ?? '',
                  periodLabel: state.uri.queryParameters['label'] ?? 'Payroll',
                ),
              ),
              GoRoute(path: 'attendance', builder: (_, __) => const HrAttendancePage()),
              GoRoute(path: 'performance', builder: (_, __) => const HrPerformancePage()),
              GoRoute(path: 'disciplinary', builder: (_, __) => const HrDisciplinaryPage()),
              GoRoute(path: 'training', builder: (_, __) => const HrTrainingPage()),
              GoRoute(path: 'leave', builder: (_, __) => const HrLeavePage()),
              GoRoute(path: 'self-service', builder: (_, __) => const HrSelfServicePage()),
              GoRoute(path: 'reports', builder: (_, __) => const HrReportsPage()),
            ],
          ),
          GoRoute(
            path: '/boarding',
            builder: (_, __) => const BoardingHubPage(),
            routes: [
              GoRoute(
                path: 'dormitories',
                builder: (_, __) => const ModuleSectionPage(config: ModuleConfigs.boarding, tabIndex: 0),
              ),
              GoRoute(
                path: 'allocations',
                builder: (_, __) => const ModuleSectionPage(config: ModuleConfigs.boarding, tabIndex: 1),
              ),
              GoRoute(
                path: 'pending-admissions',
                builder: (_, __) => const StudentPendingAssignmentsPage(area: StudentAssignmentArea.boardingDormitory),
              ),
            ],
          ),
          GoRoute(
            path: '/health',
            builder: (_, __) => const HealthHubPage(),
            routes: [
              GoRoute(
                path: 'records',
                builder: (_, __) => const ModuleSectionPage(config: ModuleConfigs.health, tabIndex: 0),
              ),
              GoRoute(
                path: 'visits',
                builder: (_, __) => const ModuleSectionPage(config: ModuleConfigs.health, tabIndex: 1),
              ),
            ],
          ),
          GoRoute(
            path: '/security',
            builder: (_, __) => const SecurityHubPage(),
            routes: [
              GoRoute(
                path: 'gate-passes',
                builder: (_, __) => const ModuleSectionPage(config: ModuleConfigs.security, tabIndex: 0),
              ),
              GoRoute(
                path: 'visitors',
                builder: (_, __) => const ModuleSectionPage(config: ModuleConfigs.security, tabIndex: 1),
              ),
            ],
          ),
          GoRoute(
            path: '/discipline',
            builder: (_, __) => const DisciplineHubPage(),
            routes: [
              GoRoute(
                path: 'cases',
                builder: (_, __) => const ModuleSectionPage(config: ModuleConfigs.discipline, tabIndex: 0),
              ),
              GoRoute(
                path: 'report',
                builder: (_, __) => const StaffDisciplineReportPage(),
              ),
            ],
          ),
          GoRoute(
            path: '/transport',
            builder: (_, __) => const TransportHubPage(),
            routes: [
              GoRoute(
                path: 'vehicles',
                builder: (_, __) => const ModuleSectionPage(config: ModuleConfigs.transport, tabIndex: 0),
              ),
              GoRoute(
                path: 'routes',
                builder: (_, __) => const ModuleSectionPage(config: ModuleConfigs.transport, tabIndex: 1),
              ),
              GoRoute(
                path: 'pending-admissions',
                builder: (_, __) => const StudentPendingAssignmentsPage(area: StudentAssignmentArea.transport),
              ),
            ],
          ),
          GoRoute(
            path: '/kitchen',
            builder: (_, __) => const KitchenHubPage(),
            routes: [
              GoRoute(
                path: 'meals',
                builder: (_, __) => const ModuleSectionPage(config: ModuleConfigs.kitchen, tabIndex: 0),
              ),
              GoRoute(
                path: 'inventory',
                builder: (_, __) => const ModuleSectionPage(config: ModuleConfigs.kitchen, tabIndex: 1),
              ),
            ],
          ),
          GoRoute(
            path: '/parent',
            builder: (_, __) => const ParentHubPage(),
            routes: [
              GoRoute(path: 'leave', builder: (_, __) => const ParentLeavePage()),
              GoRoute(path: 'profile', builder: (_, __) => const ParentProfilePage()),
              GoRoute(path: 'attendance', builder: (_, __) => const ParentAttendancePage()),
              GoRoute(path: 'timetable', builder: (_, __) => const ParentChildTimetablePage()),
              GoRoute(path: 'academics', builder: (_, __) => const ParentAcademicsPage()),
              GoRoute(path: 'fees', builder: (_, __) => const ParentFeesPage()),
              GoRoute(path: 'health', builder: (_, __) => const ParentHealthPage()),
              GoRoute(path: 'discipline', builder: (_, __) => const ParentDisciplinePage()),
              GoRoute(path: 'transport', builder: (_, __) => const ParentTransportPage()),
              GoRoute(path: 'announcements', builder: (_, __) => const ParentAnnouncementsPage()),
              GoRoute(path: 'messages', builder: (_, __) => const ParentMessagesPage()),
              GoRoute(path: 'events', builder: (_, __) => const ParentEventsPage()),
              GoRoute(path: 'contact', builder: (_, __) => const ParentContactPage()),
            ],
          ),
          GoRoute(
            path: '/communication-center',
            builder: (_, __) => const CommunicationCenterHubPage(),
            routes: [
              GoRoute(path: 'inbox', builder: (_, __) => const CommunicationCenterInboxPage()),
              GoRoute(
                path: 'inbox/:category',
                builder: (_, state) => CommunicationCenterInboxPage(
                  initialCategory: state.pathParameters['category'],
                ),
              ),
              GoRoute(path: 'approvals', builder: (_, __) => const CommunicationCenterApprovalsPage()),
              GoRoute(
                path: 'compose/:mode',
                builder: (_, state) => CommunicationCenterComposePage(
                  mode: state.pathParameters['mode'] ?? 'announcement',
                ),
              ),
              GoRoute(path: 'audit', builder: (_, __) => const CommunicationCenterAuditPage()),
            ],
          ),
          GoRoute(path: '/notifications', builder: (_, __) => const NotificationCenterPage()),
          GoRoute(
            path: '/parents',
            builder: (_, __) => const ParentsHubPage(),
            routes: [
              GoRoute(
                path: 'directory',
                builder: (_, __) => const ModuleSectionPage(config: ModuleConfigs.parents, tabIndex: 0),
              ),
            ],
          ),
          GoRoute(
            path: '/student-leave',
            redirect: (_, __) => '/student-leave/pending',
            routes: [
              GoRoute(path: 'pending', builder: (_, __) => const StaffLeavePendingPage()),
              GoRoute(path: 'reports', builder: (_, __) => const StudentLeaveReportsPage()),
              GoRoute(
                path: ':leaveId',
                builder: (_, state) => StudentLeaveDetailPage(
                  leaveId: state.pathParameters['leaveId'] ?? '',
                ),
                routes: [
                  GoRoute(
                    path: 'review',
                    builder: (_, state) => StaffLeaveReviewPage(
                      leaveId: state.pathParameters['leaveId'] ?? '',
                    ),
                  ),
                ],
              ),
            ],
          ),
          GoRoute(
            path: '/workflow',
            builder: (_, __) => const WorkflowHubPage(),
            routes: [
              GoRoute(path: 'requests', builder: (_, __) => const WorkflowPage()),
              GoRoute(
                path: 'systems',
                builder: (_, state) => SystemsWorkflowsPage(
                  highlightPipelineId: state.uri.queryParameters['pipeline'],
                ),
              ),
            ],
          ),
          GoRoute(
            path: '/workflow/timeline/:requestId',
            builder: (_, state) => WorkflowTimelinePage(
              requestId: state.pathParameters['requestId'] ?? '',
            ),
          ),
          GoRoute(path: '/workflow/analytics', builder: (_, __) => const WorkflowAnalyticsPage()),
          GoRoute(path: '/workflow/policy-settings', builder: (_, __) => const WorkflowPolicySettingsPage()),
          GoRoute(path: '/audit', builder: (_, __) => const ComplianceCenterPage()),
          GoRoute(path: '/executive', builder: (_, __) => const ExecutiveCommandCenterPage()),
          GoRoute(path: '/calendar', builder: (_, __) => const CalendarPage()),
          GoRoute(
            path: '/reports',
            builder: (_, __) => const ReportsPage(),
            routes: [
              GoRoute(path: 'enterprise', builder: (_, __) => const EnterpriseReportingHubPage()),
            ],
          ),
          GoRoute(
            path: '/system-owner',
            builder: (_, __) => const SystemOwnerHubPage(),
            routes: [
              GoRoute(path: 'dashboard', builder: (_, __) => const SystemOwnerPlatformAnalyticsPage()),
              GoRoute(path: 'analytics', builder: (_, __) => const SystemOwnerPlatformAnalyticsPage()),
              GoRoute(path: 'schools', builder: (_, __) => const SystemOwnerSchoolsPage()),
              GoRoute(path: 'schools/create', builder: (_, __) => const SystemOwnerSchoolCreatePage()),
              GoRoute(
                path: 'schools/:schoolId',
                builder: (_, state) => SystemOwnerSchoolControlPanelPage(
                  schoolId: state.pathParameters['schoolId'] ?? '',
                ),
              ),
              GoRoute(
                path: 'schools/:schoolId/overview',
                builder: (_, state) => SystemOwnerSchoolDetailPage(
                  schoolId: state.pathParameters['schoolId'] ?? '',
                  title: null,
                  subtitle: null,
                ),
              ),
              GoRoute(
                path: 'schools/:schoolId/structure',
                builder: (_, state) => SystemOwnerSchoolStructureSetupPage(
                  schoolId: state.pathParameters['schoolId'] ?? '',
                ),
              ),
              GoRoute(
                path: 'schools/:schoolId/profile',
                builder: (_, state) => InstitutionProfileEditPage(
                  schoolId: state.pathParameters['schoolId'],
                ),
              ),
            ],
          ),
          GoRoute(
            path: '/automation',
            builder: (_, __) => const AutomationHubPage(),
            routes: [
              GoRoute(path: 'rules', builder: (_, __) => const AutomationRulesPage()),
              GoRoute(
                path: 'rules/:ruleId',
                builder: (_, state) => AutomationRuleDetailPage(ruleId: state.pathParameters['ruleId'] ?? ''),
              ),
              GoRoute(path: 'executions', builder: (_, __) => const AutomationExecutionsPage()),
              GoRoute(path: 'audit', builder: (_, __) => const AutomationAuditPage()),
            ],
          ),
          GoRoute(
            path: '/settings',
            builder: (_, __) => const EnterpriseSettingsCenterPage(),
            routes: [
              GoRoute(path: 'appearance', builder: (_, __) => const AppearanceSettingsPage()),
              GoRoute(path: 'branding', builder: (_, __) => const SchoolBrandingCenterPage(), routes: [
                GoRoute(path: 'documents', builder: (_, __) => const SchoolDocumentBrandingPage()),
              ]),
              GoRoute(path: 'institution', builder: (_, __) => const InstitutionSetupHubPage()),
              GoRoute(path: 'institution/structure', builder: (_, __) => const InstitutionStructureSetupPage()),
              GoRoute(path: 'institution/profile', builder: (_, __) => const InstitutionProfileEditPage()),
            ],
          ),
          GoRoute(path: '/ops/health', builder: (_, __) => const OpsHealthDashboardPage()),
          GoRoute(path: '/enterprise-suite', builder: (_, __) => const EnterpriseSuitePage()),
          GoRoute(path: '/enterprise-hub', builder: (_, __) => const EnterpriseOperationsHubPage()),
          GoRoute(path: '/necta-results', builder: (_, __) => const NectaResultsPage()),
          GoRoute(path: '/student', builder: (_, __) => const StudentPortalPage()),
          GoRoute(path: '/librarian', builder: (_, __) => const EnterpriseSuitePage(initialTabIndex: 0)),
          GoRoute(path: '/storekeeper', builder: (_, __) => const EnterpriseOperationsHubPage(initialTabIndex: 4)),
          GoRoute(path: '/store/request-materials', builder: (_, __) => const StaffMaterialRequestPage()),
          GoRoute(path: '/import', builder: (_, __) => const DataImportCenterPage()),
          GoRoute(path: '/onboarding', builder: (_, __) => const SchoolOnboardingWizardPage()),
          GoRoute(
            path: '/school-admin',
            builder: (_, __) => const SchoolAdminHubPage(),
            routes: [
              GoRoute(path: 'staff-accounts', builder: (_, __) => const SchoolStaffAccountsPage()),
              GoRoute(path: 'staff-accounts/create', builder: (_, __) => const CreateStaffAccountPage()),
              GoRoute(path: 'staff-accounts/create-hr', builder: (_, __) => const CreateStaffAccountPage()),
              GoRoute(path: 'staff-accounts/assign-profiles', builder: (_, __) => const AssignEmployeeProfilesPage()),
            ],
          ),
        ],
      ),
    ],
  );
});

bool canAccessRole(Set<UserRole> roles, UserRole required) => roles.contains(required);

