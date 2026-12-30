import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/core/auth/role_access.dart';
import 'package:school_erp_app/src/core/auth/role_aliases.dart';
import 'package:school_erp_app/src/core/auth/user_role.dart';
import 'package:school_erp_app/src/core/navigation/dedicated_role_access.dart';
import 'package:school_erp_app/src/features/administration/presentation/school_administration_hub_page.dart';
import 'package:school_erp_app/src/features/system_owner/presentation/system_owner_platform_analytics_page.dart';
import 'package:school_erp_app/src/core/navigation/fedena_modules.dart';
import 'package:school_erp_app/src/features/academics/presentation/academic_master_dashboard_page.dart';
import 'package:school_erp_app/src/features/class_teacher/presentation/class_teacher_dashboard_page.dart';
import 'package:school_erp_app/src/features/subject_teacher/presentation/subject_teacher_dashboard_page.dart';
import 'package:school_erp_app/src/features/head_driver/presentation/head_driver_dashboard_page.dart';
import 'package:school_erp_app/src/features/driver/presentation/driver_dashboard_page.dart';
import 'package:school_erp_app/src/features/finance/presentation/accounts_staff_dashboard_page.dart';
import 'package:school_erp_app/src/features/finance/presentation/finance_sod_workspace_page.dart';
import 'package:school_erp_app/src/features/head_boarding/presentation/head_boarding_dashboard_page.dart';
import 'package:school_erp_app/src/features/boarding_guardian/presentation/boarding_guardian_dashboard_page.dart';
import 'package:school_erp_app/src/features/discipline_officer/presentation/discipline_officer_dashboard_page.dart';
import 'package:school_erp_app/src/features/head_chef/presentation/head_chef_dashboard_page.dart';
import 'package:school_erp_app/src/features/school_doctor/presentation/school_doctor_dashboard_page.dart';
import 'package:school_erp_app/src/features/school_nurse/presentation/school_nurse_dashboard_page.dart';
import 'package:school_erp_app/src/features/head_security/presentation/head_security_dashboard_page.dart';
import 'package:school_erp_app/src/features/security_guard/presentation/security_guard_dashboard_page.dart';
import 'package:school_erp_app/src/features/school_secretary/presentation/school_secretary_dashboard_page.dart';
import 'package:school_erp_app/src/features/school_director/presentation/school_director_dashboard_page.dart';
import 'package:school_erp_app/src/features/headmaster/presentation/headmaster_dashboard_page.dart';
import 'package:school_erp_app/src/features/hr/presentation/hr_dashboard_page.dart';
import 'package:school_erp_app/src/features/parent/presentation/parent_dashboard_page.dart';
import 'package:school_erp_app/src/features/printing_officer/presentation/printing_officer_dashboard_page.dart';
import 'package:school_erp_app/src/features/enterprise_suite/presentation/enterprise_suite_page.dart';
import 'package:school_erp_app/src/features/enterprise_suite/presentation/enterprise_operations_hub_page.dart';
import 'package:school_erp_app/src/features/enterprise_suite/presentation/student_portal_page.dart';
import 'package:school_erp_app/src/features/authentication/providers/auth_provider.dart';
import 'package:school_erp_app/src/features/dashboard/presentation/dashboard_dashlets.dart';
import 'package:school_erp_app/src/features/dashboard/providers/dashboard_provider.dart';
import 'package:school_erp_app/src/features/school_director/providers/school_director_provider.dart';
import 'package:school_erp_app/src/features/workflow/providers/workflow_provider.dart';
import 'package:school_erp_app/src/shared/widgets/erp_empty_state.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';
import 'package:school_erp_app/src/shared/widgets/erp_section_card.dart';
import 'package:school_erp_app/src/shared/widgets/erp_skeleton.dart';
import 'package:school_erp_app/src/shared/widgets/erp_stat_card.dart';
import 'package:school_erp_app/src/shared/widgets/fedena_module_tile.dart';
import 'package:school_erp_app/src/core/school/providers/school_context_provider.dart';
import 'package:school_erp_app/src/shared/widgets/sis_quick_actions.dart';
import 'package:school_erp_app/src/shared/widgets/sis_welcome_banner.dart';
import 'package:school_erp_app/src/theme/app_colors.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';
import 'package:school_erp_app/src/theme/sis_theme.dart'; // SisAdaptiveColors extension

class DashboardPage extends ConsumerWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(authSessionProvider);

    if (session != null &&
        session.roles.contains(UserRole.superAdmin) &&
        session.activeSchoolId.isEmpty &&
        session.schoolIds.isEmpty) {
      return const SystemOwnerPlatformAnalyticsPage();
    }

    if (session != null && !hasElevatedSchoolAccess(session.roles)) {
      final rawRole = userRoleFromCode(session.primaryRoleCode);
      final dedicated = _dedicatedDashboardForRole(
        rawRole != null ? canonicalDashboardRole(rawRole) : null,
      );
      if (dedicated != null) return dedicated;
    }

    if (session != null && isHrOfficerOnly(session.roles)) {
      return const HrDashboardPage();
    }

    if (session != null && isSchoolAdminMonitor(session.roles)) {
      return const SchoolAdminHubPage();
    }

    final overviewAsync = ref.watch(adminDashboardProvider);
    final role = session?.primaryRoleCode ?? UserRole.administration.name;
    final isExecutive = role == UserRole.administration.name || role == UserRole.superAdmin.name;
    final workflowAsync = ref.watch(workflowRequestsProvider((role: role, stage: null)));

    return overviewAsync.when(
      loading: () => ErpPageScaffold(
        title: context.l10n.home,
        subtitle: context.l10n.loadingOverview,
        child: const ErpDashboardSkeleton(),
      ),
      error: (error, _) => ErpPageScaffold(
        title: context.l10n.home,
        child: ErpEmptyState(
          title: context.l10n.couldNotLoadDashboard,
          error: error,
          icon: Icons.cloud_off_outlined,
          action: FilledButton(
            onPressed: () => ref.invalidate(adminDashboardProvider),
            child: Text(context.l10n.retry),
          ),
        ),
      ),
      data: (overview) {
        final firstName = session?.fullName.split(' ').first ?? 'there';
        final enabledModules = ref.watch(schoolEnabledModuleCodesProvider);
        final modules = fedenaDashboardModules(session?.roles ?? {}, enabledModules: enabledModules);

        final l10n = context.l10n;
        final stats = _adminStats(overview, l10n);
        final quickActions = [
          (icon: Icons.person_add_alt_1_outlined, label: l10n.studentsLabel, route: '/students'),
          (icon: Icons.fact_check_outlined, label: l10n.attendanceLabel, route: '/academics/attendance/register'),
          (icon: Icons.payments_outlined, label: l10n.collectFees, route: '/finance/invoices'),
          (icon: Icons.account_tree_outlined, label: l10n.systems, route: '/workflow/systems'),
          (icon: Icons.hub_outlined, label: l10n.approvals, route: '/workflow'),
        ];

        return ErpPageScaffold(
          title: l10n.home,
          subtitle: l10n.institutionOverviewTasks,
          scrollBody: true,
          actions: [
            if (isExecutive)
              FilledButton.icon(
                onPressed: () => context.go('/reports'),
                icon: const Icon(Icons.assessment_outlined, size: 18),
                label: Text(l10n.navReports),
              ),
          ],
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SisWelcomeBanner(
                greeting: l10n.goodDayName(firstName),
                message: l10n.dashboardAttentionMessage,
              ),
              const SizedBox(height: AppSpacing.xl),
              Text(
                l10n.keyMetrics,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: context.sisTextPrimary,
                    ),
              ),
              const SizedBox(height: AppSpacing.md),
              LayoutBuilder(
                builder: (context, constraints) {
                  final cols = constraints.maxWidth > 960 ? 4 : (constraints.maxWidth > 560 ? 2 : 1);
                  final w = cols == 1
                      ? double.infinity
                      : (constraints.maxWidth - AppSpacing.md * (cols - 1)) / cols;
                  return Wrap(
                    spacing: AppSpacing.md,
                    runSpacing: AppSpacing.md,
                    children: stats
                        .map(
                          (s) => SizedBox(
                            width: w,
                            child: ErpStatCard(
                              label: s.label,
                              value: s.value,
                              icon: s.icon,
                              accentColor: s.color,
                              hint: s.hint,
                              trendDelta: s.trend,
                            ),
                          ),
                        )
                        .toList(),
                  );
                },
              ),
              const SizedBox(height: AppSpacing.xl),
              Text(
                l10n.quickActionsTitle,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: context.sisTextPrimary,
                    ),
              ),
              const SizedBox(height: AppSpacing.md),
              SisQuickActions(actions: quickActions),
              const SizedBox(height: AppSpacing.xxl),
              LayoutBuilder(
                builder: (context, constraints) {
                  final wide = constraints.maxWidth > 900;
                  final main = Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      workflowAsync.when(
                        loading: () => ErpSectionCard(
                          title: l10n.pendingApprovals,
                          child: const ErpListSkeleton(itemCount: 3),
                        ),
                        error: (e, _) => ErpSectionCard(
                          title: l10n.pendingApprovals,
                          child: Text(context.l10n.unableToLoad('$e')),
                        ),
                        data: (items) {
                          final pending = items.where((e) => (e['status'] ?? '') == 'PENDING').take(5).toList();
                          return ErpSectionCard(
                            title: l10n.pendingApprovals,
                            subtitle: l10n.needsActionCount(pending.length),
                            trailing: TextButton(onPressed: () => context.go('/workflow'), child: Text(l10n.viewAll)),
                            child: pending.isEmpty
                                ? Text(l10n.noPendingUpToDate)
                                : Column(
                                    children: pending.map((row) {
                                      return ListTile(
                                        contentPadding: EdgeInsets.zero,
                                        leading: CircleAvatar(
                                          backgroundColor: context.sisPrimaryContainer,
                                          child: Icon(Icons.hub_outlined, size: 18, color: context.sisPrimary),
                                        ),
                                        title: Text(l10n.requestIdLabel('${row['requestId']}')),
                                        subtitle: Text(
                                          '${row['requestType'] ?? row['workflowType'] ?? l10n.workflowFallback} · ${row['currentStage'] ?? '—'}',
                                        ),
                                        trailing: const Icon(Icons.chevron_right, size: 20),
                                        onTap: () => context.go('/workflow/timeline/${row['requestId']}'),
                                      );
                                    }).toList(),
                                  ),
                          );
                        },
                      ),
                      if (isExecutive) ...[
                        const SizedBox(height: AppSpacing.lg),
                        const _ExecutiveEnrollmentTrend(),
                      ],
                    ],
                  );

                  final side = Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (isExecutive) DashboardDashlets(role: role),
                      const SizedBox(height: AppSpacing.lg),
                      ErpSectionCard(
                        title: l10n.browseModules,
                        subtitle: l10n.workspacesForRoleCount(modules.length),
                        child: FedenaModuleGrid(
                          showTitle: false,
                          useListLayout: true,
                          modules: modules.take(8).toList(),
                          onModuleTap: (route) => context.go(route),
                        ),
                      ),
                    ],
                  );

                  if (wide) {
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(flex: 3, child: main),
                        const SizedBox(width: AppSpacing.lg),
                        Expanded(flex: 2, child: side),
                      ],
                    );
                  }
                  return Column(
                    children: [main, const SizedBox(height: AppSpacing.xl), side],
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }

  static Widget? _dedicatedDashboardForRole(UserRole? role) => switch (role) {
        UserRole.parent => const ParentDashboardPage(),
        UserRole.academicMaster => const AcademicMasterDashboardPage(),
        UserRole.classTeacher => const ClassTeacherDashboardPage(),
        UserRole.subjectTeacher => const SubjectTeacherDashboardPage(),
        UserRole.headDriver => const HeadDriverDashboardPage(),
        UserRole.driver => const DriverDashboardPage(),
        UserRole.headBoarding => const HeadBoardingDashboardPage(),
        UserRole.boardingGuardian => const BoardingGuardianDashboardPage(),
        UserRole.disciplineOfficer => const DisciplineOfficerDashboardPage(),
        UserRole.headChef => const HeadChefDashboardPage(),
        UserRole.schoolDoctor => const SchoolDoctorDashboardPage(),
        UserRole.schoolNurse => const SchoolNurseDashboardPage(),
        UserRole.headSecurity => const HeadSecurityDashboardPage(),
        UserRole.securityGuard => const SecurityGuardDashboardPage(),
        UserRole.schoolSecretary => const SchoolSecretaryDashboardPage(),
        UserRole.headmaster => const HeadmasterDashboardPage(),
        UserRole.schoolDirector => const SchoolDirectorDashboardPage(),
        UserRole.institutionDirector => const SchoolDirectorDashboardPage(),
        UserRole.printingOfficer => const PrintingOfficerDashboardPage(),
        UserRole.accountsStaff => const AccountsStaffDashboardPage(),
        UserRole.cashier => const FinanceSodWorkspacePage(),
        UserRole.procurementAccountant => const FinanceSodWorkspacePage(),
        UserRole.chiefAccountant => const FinanceSodWorkspacePage(),
        UserRole.student => const StudentPortalPage(),
        UserRole.librarian => const EnterpriseSuitePage(initialTabIndex: 0),
        UserRole.storekeeper => const EnterpriseOperationsHubPage(initialTabIndex: 4),
        UserRole.teacher => null,
        _ => null,
      };

  static List<({String label, String value, IconData icon, Color color, String? hint, double? trend})> _adminStats(
    Map<String, dynamic> overview,
    dynamic l10n,
  ) {
    return [
      (
        label: l10n.attendanceLabel,
        value: '${overview['attendanceRate'] ?? '--'}%',
        icon: Icons.fact_check_outlined,
        color: AppColors.success,
        hint: l10n.hrdashToday,
        trend: 1.8,
      ),
      (
        label: l10n.financeOutstandingFees,
        value: 'TZS ${overview['feeBalanceTzs'] ?? '--'}',
        icon: Icons.payments_outlined,
        color: AppColors.info,
        hint: l10n.receivables,
        trend: -4.2,
      ),
      (
        label: l10n.navBoarding,
        value: '${overview['boardingOccupancy'] ?? '--'}%',
        icon: Icons.night_shelter_outlined,
        color: AppColors.secondary,
        hint: l10n.occupancy,
        trend: 0.6,
      ),
      (
        label: l10n.alerts,
        value: '${overview['medicalAlerts'] ?? overview['gateClearanceAlerts'] ?? '--'}',
        icon: Icons.notifications_active_outlined,
        color: AppColors.warning,
        hint: l10n.hmActive,
        trend: null,
      ),
    ];
  }
}

class _ExecutiveEnrollmentTrend extends ConsumerWidget {
  const _ExecutiveEnrollmentTrend();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final async = ref.watch(schoolDirectorDashboardProvider);
    return ErpSectionCard(
      title: l10n.enrollmentTrend,
      subtitle: l10n.lastSixPeriods,
      child: async.when(
        loading: () => const SizedBox(height: 200, child: Center(child: CircularProgressIndicator())),
        error: (e, _) => Text(l10n.unableToLoadEnrollmentTrend('$e')),
        data: (data) {
          final enrollment = data['enrollment'] as Map<String, dynamic>? ?? {};
          final trend = (enrollment['trend'] as List?)?.cast<Map<String, dynamic>>() ?? [];
          if (trend.isEmpty) {
            return SizedBox(height: 120, child: Center(child: Text(l10n.noEnrollmentHistoryYet)));
          }
          final values = trend.map((p) => (p['value'] as num?)?.toDouble() ?? 0).toList();
          final maxY = values.isEmpty ? 1.0 : values.reduce((a, b) => a > b ? a : b);
          return SizedBox(
            height: 200,
            child: BarChart(
              BarChartData(
                borderData: FlBorderData(show: false),
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  getDrawingHorizontalLine: (_) => FlLine(color: context.sisBorder, strokeWidth: 1),
                ),
                titlesData: const FlTitlesData(show: false),
                maxY: maxY <= 0 ? 1 : maxY * 1.1,
                barGroups: [
                  for (var i = 0; i < values.length; i++)
                    BarChartGroupData(
                      x: i,
                      barRods: [
                        BarChartRodData(
                          toY: values[i],
                          width: 16,
                          borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ],
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
