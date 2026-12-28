import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:responsive_framework/responsive_framework.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/core/l10n/school_director_module_l10n.dart';
import 'package:school_erp_app/src/features/authentication/providers/auth_provider.dart';
import 'package:school_erp_app/src/features/school_director/config/school_director_modules.dart';
import 'package:school_erp_app/src/features/school_director/data/school_director_repository.dart';
import 'package:school_erp_app/src/features/school_director/providers/school_director_provider.dart';
import 'package:school_erp_app/src/features/school_director/providers/selected_school_provider.dart';
import 'package:school_erp_app/src/shared/widgets/erp_empty_state.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';
import 'package:school_erp_app/src/shared/widgets/erp_section_card.dart';
import 'package:school_erp_app/src/shared/widgets/erp_skeleton.dart';
import 'package:school_erp_app/src/shared/widgets/erp_stat_card.dart';
import 'package:school_erp_app/src/shared/widgets/fedena_module_tile.dart';
import 'package:school_erp_app/src/design_system/analytics/operations_command_center_view.dart';
import 'package:school_erp_app/src/shared/widgets/sis_welcome_banner.dart';
import 'package:school_erp_app/src/theme/app_colors.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';
import 'package:school_erp_app/src/theme/sis_theme.dart';

class SchoolDirectorDashboardPage extends ConsumerWidget {
  const SchoolDirectorDashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(selectedSchoolBootstrapProvider);
    final isMobile = ResponsiveBreakpoints.of(context).isMobile;
    if (isMobile) return const SchoolDirectorMobileDashboardPage();
    return const _SchoolDirectorDesktopDashboardPage();
  }
}

class SchoolDirectorMobileDashboardPage extends ConsumerWidget {
  const SchoolDirectorMobileDashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final overviewAsync = ref.watch(schoolDirectorDashboardProvider);
    final session = ref.watch(authSessionProvider);
    final schoolName = ref.watch(selectedSchoolNameProvider);
    final firstName = session?.fullName.split(' ').first ?? l10n.sdDefaultName;

    return overviewAsync.when(
      loading: () => ErpPageScaffold(title: l10n.sdExecutiveTitle, subtitle: l10n.parentPortalLoading, child: const ErpDashboardSkeleton()),
      error: (e, _) => ErpPageScaffold(
        title: l10n.sdExecutiveTitle,
        showBack: false,
        child: ErpEmptyState(
          title: l10n.couldNotLoadDashboard,
          error: e,
          icon: Icons.cloud_off_outlined,
          action: FilledButton(onPressed: () => ref.invalidate(schoolDirectorDashboardProvider), child: Text(l10n.retry)),
        ),
      ),
      data: (data) {
        final mobile = data['mobileSummary'] as Map<String, dynamic>? ?? {};
        final pendingRaw = data['pendingApprovals'] ?? 0;
        final pending = pendingRaw is num ? pendingRaw.toInt() : int.tryParse('$pendingRaw') ?? 0;

        return ErpPageScaffold(
          title: l10n.sdExecutiveTitle,
          subtitle: schoolName,
          scrollBody: true,
          actions: [
            IconButton(tooltip: l10n.navAllModules, onPressed: () => context.go('/school-director'), icon: const Icon(Icons.apps_outlined)),
          ],
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SisWelcomeBanner(greeting: l10n.sdHelloGreeting(firstName), message: l10n.sdMobileWelcomeMessage),
              const SizedBox(height: AppSpacing.lg),
              if (pending > 0)
                Card(
                  color: AppColors.warning.withValues(alpha: 0.12),
                  child: ListTile(
                    leading: const Icon(Icons.pending_actions, color: AppColors.warning),
                    title: Text(l10n.sdApprovalsAwaiting(pending)),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => context.go('/school-director/approvals'),
                  ),
                ),
              const SizedBox(height: AppSpacing.md),
              _MobileKpiGrid(items: [
                _MobileKpi(l10n.sdSchoolPerformance, mobile['schoolPerformance'] as String? ?? '—', Icons.grade_outlined, SisTheme.primary),
                _MobileKpi(l10n.financeFeeCollection, mobile['feeCollectionStatus'] as String? ?? '—', Icons.payments_outlined, AppColors.info),
                _MobileKpi(l10n.sdEnrollment, mobile['studentEnrollment'] as String? ?? '—', Icons.school_outlined, AppColors.secondary),
                _MobileKpi(l10n.sdStaffAttendanceKpi, mobile['staffAttendance'] as String? ?? '—', Icons.groups_outlined, AppColors.warning),
                _MobileKpi(l10n.sdSecurityAlerts, '${mobile['securityAlerts'] ?? '—'}', Icons.security_outlined, AppColors.danger),
                _MobileKpi(l10n.sdEmergencies, '${mobile['emergencyNotifications'] ?? '—'}', Icons.emergency_outlined, AppColors.danger),
              ]),
              const SizedBox(height: AppSpacing.lg),
              ErpStatCard(
                label: l10n.sdKeyFinancialIndicator,
                value: mobile['keyFinancialIndicator'] as String? ?? '—',
                icon: Icons.trending_up_outlined,
                accentColor: SisTheme.primary,
              ),
              const SizedBox(height: AppSpacing.lg),
              TextButton.icon(
                onPressed: () => context.go('/communication-center'),
                icon: const Icon(Icons.notifications_outlined),
                label: Text(l10n.doViewAllAlerts),
              ),
              const SizedBox(height: AppSpacing.lg),
              ErpSectionCard(
                title: l10n.sdQuickAccess,
                child: Column(
                  children: [
                    _QuickLink(icon: Icons.fact_check_outlined, label: l10n.approvals, route: '/school-director/approvals'),
                    _QuickLink(icon: Icons.insights_outlined, label: l10n.sdModAnalyticsTitle, route: '/school-director/analytics'),
                    _QuickLink(icon: Icons.assessment_outlined, label: l10n.navReports, route: '/school-director/reports'),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _SchoolDirectorDesktopDashboardPage extends ConsumerWidget {
  const _SchoolDirectorDesktopDashboardPage();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final overviewAsync = ref.watch(schoolDirectorDashboardProvider);
    final session = ref.watch(authSessionProvider);
    final schoolName = ref.watch(selectedSchoolNameProvider);
    final firstName = session?.fullName.split(' ').first ?? l10n.sdDefaultName;

    return overviewAsync.when(
      loading: () => ErpPageScaffold(title: l10n.sdHubTitle, subtitle: l10n.sdLoadingExecutiveOverview, child: const ErpDashboardSkeleton()),
      error: (e, _) => ErpPageScaffold(
        title: l10n.sdHubTitle,
        showBack: false,
        child: ErpEmptyState(
          title: l10n.couldNotLoadDashboard,
          error: e,
          icon: Icons.cloud_off_outlined,
          action: FilledButton(onPressed: () => ref.invalidate(schoolDirectorDashboardProvider), child: Text(l10n.retry)),
        ),
      ),
      data: (data) {
        final summary = data['executiveSummary'] as Map<String, dynamic>? ?? {};
        final students = summary['students'] as Map<String, dynamic>? ?? {};
        final staff = summary['staff'] as Map<String, dynamic>? ?? {};
        final academics = summary['academics'] as Map<String, dynamic>? ?? {};
        final finance = summary['finance'] as Map<String, dynamic>? ?? {};
        final operations = summary['operations'] as Map<String, dynamic>? ?? {};
        final pendingApprovals = data['pendingApprovals'] ?? '—';
        final departmentHeads = (data['departmentHeads'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();

        return ErpPageScaffold(
          title: l10n.sdHubTitle,
          subtitle: l10n.sdDashboardSubtitle(schoolName),
          scrollBody: true,
          actions: [
            FilledButton.tonalIcon(
              onPressed: () => context.go('/school-director'),
              icon: const Icon(Icons.apps_outlined, size: 18),
              label: Text(l10n.navAllModules),
            ),
          ],
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SisWelcomeBanner(greeting: l10n.financeWelcome(firstName), message: l10n.sdWelcomeMessage),
              const SizedBox(height: AppSpacing.xl),
              Text(l10n.navStudents, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700, color: context.sisTextPrimary)),
              const SizedBox(height: AppSpacing.md),
              _KpiGrid(items: [
                _Kpi(l10n.sdTotalStudents, '${students['totalStudents'] ?? '—'}', Icons.school_outlined, SisTheme.primary),
                _Kpi(l10n.sdBoarding, '${students['boardingStudents'] ?? '—'}', Icons.night_shelter_outlined, AppColors.info),
                _Kpi(l10n.sdDayScholars, '${students['dayScholars'] ?? '—'}', Icons.wb_sunny_outlined, AppColors.secondary),
                _Kpi(l10n.sdNewAdmissions, '${students['newAdmissions'] ?? '—'}', Icons.person_add_outlined, AppColors.warning),
                _Kpi(l10n.sdWithdrawals, '${students['withdrawals'] ?? '—'}', Icons.exit_to_app_outlined, AppColors.danger),
              ]),
              const SizedBox(height: AppSpacing.xxl),
              Text(l10n.navStaff, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700, color: context.sisTextPrimary)),
              const SizedBox(height: AppSpacing.md),
              _KpiGrid(compact: true, items: [
                _Kpi(l10n.sdTotalEmployees, '${staff['totalEmployees'] ?? '—'}', Icons.groups_outlined, SisTheme.primary),
                _Kpi(l10n.sdTeachingStaff, '${staff['teachingStaff'] ?? '—'}', Icons.menu_book_outlined, AppColors.info),
                _Kpi(l10n.sdNonTeachingStaff, '${staff['nonTeachingStaff'] ?? '—'}', Icons.support_agent_outlined, AppColors.secondary),
                _Kpi(l10n.navAttendance, '${staff['staffAttendancePercent'] ?? '—'}%', Icons.fact_check_outlined, AppColors.warning),
              ]),
              const SizedBox(height: AppSpacing.xxl),
              Text(l10n.navAcademics, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700, color: context.sisTextPrimary)),
              const SizedBox(height: AppSpacing.md),
              _KpiGrid(compact: true, items: [
                _Kpi(l10n.sdSchoolAverage, '${academics['schoolAverage'] ?? '—'}%', Icons.grade_outlined, SisTheme.primary),
                _Kpi(l10n.sdPassRate, '${academics['passRate'] ?? '—'}%', Icons.check_circle_outline, AppColors.info),
                _Kpi(l10n.sdBestClass, '${academics['bestPerformingClass'] ?? '—'}', Icons.class_outlined, AppColors.secondary),
                _Kpi(l10n.sdBestSubject, '${academics['bestPerformingSubject'] ?? '—'}', Icons.subject_outlined, AppColors.warning),
              ]),
              const SizedBox(height: AppSpacing.xxl),
              Text(l10n.navFinance, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700, color: context.sisTextPrimary)),
              const SizedBox(height: AppSpacing.md),
              _KpiGrid(compact: true, items: [
                _Kpi(l10n.sdRevenue, _formatTzs(finance['totalRevenueTzs']), Icons.payments_outlined, SisTheme.primary),
                _Kpi(l10n.sdFeesCollected, _formatTzs(finance['feesCollectedTzs']), Icons.account_balance_wallet_outlined, AppColors.info),
                _Kpi(l10n.financeOutstanding, _formatTzs(finance['outstandingFeesTzs']), Icons.money_off_outlined, AppColors.warning),
                _Kpi(l10n.sdProfitLoss, _formatTzs(finance['profitLossTzs']), Icons.trending_up_outlined, AppColors.secondary),
              ]),
              const SizedBox(height: AppSpacing.xxl),
              Text(l10n.hmDisciplineAndOperations, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700, color: context.sisTextPrimary)),
              const SizedBox(height: AppSpacing.md),
              _KpiGrid(compact: true, items: [
                _Kpi(l10n.sdActiveVehicles, '${operations['vehiclesActive'] ?? '—'}', Icons.directions_bus_outlined, SisTheme.primary),
                _Kpi(l10n.sdHostelOccupancy, '${operations['hostelOccupancyPercent'] ?? '—'}%', Icons.hotel_outlined, AppColors.info),
                _Kpi(l10n.hmClinicVisitsToday, '${operations['clinicVisitsToday'] ?? '—'}', Icons.local_hospital_outlined, AppColors.secondary),
                _Kpi(l10n.sdSecurityIncidents, '${operations['securityIncidents'] ?? '—'}', Icons.security_outlined, AppColors.danger),
              ]),
              const SizedBox(height: AppSpacing.xxl),
              Text(l10n.sdPendingApprovalsSection, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700, color: context.sisTextPrimary)),
              const SizedBox(height: AppSpacing.md),
              _KpiGrid(compact: true, items: [
                _Kpi(l10n.sdAwaitingDecision, '$pendingApprovals', Icons.pending_actions_outlined, AppColors.danger),
              ]),
              const SizedBox(height: AppSpacing.lg),
              TextButton.icon(
                onPressed: () => context.go('/communication-center'),
                icon: const Icon(Icons.notifications_outlined),
                label: Text(l10n.doViewAllAlerts),
              ),
              OperationsCommandCenterView(
                commandCenter: data['commandCenter'] as Map<String, dynamic>?,
                variant: OperationsCenterVariant.director,
              ),
              const SizedBox(height: AppSpacing.xxl),
              ErpSectionCard(
                title: l10n.sdDepartmentHeads,
                child: Column(children: [
                  for (final h in departmentHeads)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(Icons.person_outline, color: h['status'] == 'ALERT' ? AppColors.danger : context.sisPrimary),
                      title: Text(h['name'] as String? ?? h['role'] as String? ?? ''),
                      subtitle: Text('${h['role'] ?? ''} · ${h['status'] ?? ''}'),
                      trailing: Icon(Icons.chevron_right, color: context.sisTextSecondary),
                      onTap: () {
                        final route = h['route'] as String?;
                        if (route != null && route.isNotEmpty) context.go(route);
                      },
                    ),
                  if (departmentHeads.isEmpty) Text(l10n.sdNoDepartmentHeads),
                ]),
              ),
              const SizedBox(height: AppSpacing.xxl),
              ErpSectionCard(
                title: l10n.sdQuickActions,
                child: Column(children: [
                  _QuickLink(icon: Icons.fact_check_outlined, label: l10n.sdReviewApprovals, route: '/school-director/approvals'),
                  _QuickLink(icon: Icons.insights_outlined, label: l10n.sdViewAnalytics, route: '/school-director/analytics'),
                  _QuickLink(icon: Icons.domain_outlined, label: l10n.sdMonitorDepartments, route: '/school-director/departments'),
                  _QuickLink(icon: Icons.assessment_outlined, label: l10n.sdExecutiveReports, route: '/school-director/reports'),
                ]),
              ),
              const SizedBox(height: AppSpacing.xxl),
              FedenaModuleGrid(
                showTitle: false,
                useListLayout: true,
                modules: SchoolDirectorModules.all
                    .map(
                      (m) => (
                        label: localizedSchoolDirectorModuleTitle(l10n, m.id),
                        icon: m.icon,
                        route: m.route,
                        subtitle: localizedSchoolDirectorModuleSubtitle(l10n, m.id),
                      ),
                    )
                    .toList(),
                onModuleTap: (route) => context.go(route),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _MobileKpi {
  const _MobileKpi(this.label, this.value, this.icon, this.color);
  final String label, value;
  final IconData icon;
  final Color color;
}

class _MobileKpiGrid extends StatelessWidget {
  const _MobileKpiGrid({required this.items});
  final List<_MobileKpi> items;

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, c) {
        final w = (c.maxWidth - AppSpacing.md) / 2;
        return Wrap(
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.md,
          children: items.map((k) => SizedBox(width: w, child: ErpStatCard(label: k.label, value: k.value, icon: k.icon, accentColor: k.color))).toList(),
        );
      });
}

String _formatTzs(dynamic value) {
  if (value == null) return '—';
  final n = value is num ? value.toInt() : int.tryParse('$value');
  if (n == null) return '$value';
  if (n >= 1000000) return '${(n / 1000000).toStringAsFixed(1)}M TZS';
  if (n >= 1000) return '${(n / 1000).toStringAsFixed(0)}K TZS';
  return '$n TZS';
}

class _Kpi {
  const _Kpi(this.label, this.value, this.icon, this.color);
  final String label, value;
  final IconData icon;
  final Color color;
}

class _KpiGrid extends StatelessWidget {
  const _KpiGrid({required this.items, this.compact = false});
  final List<_Kpi> items;
  final bool compact;
  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, c) {
        final cols = compact ? (c.maxWidth > 720 ? 4 : 2) : (c.maxWidth > 960 ? 3 : 2);
        final w = (c.maxWidth - AppSpacing.md * (cols - 1)) / cols;
        return Wrap(spacing: AppSpacing.md, runSpacing: AppSpacing.md, children: items.map((k) => SizedBox(width: w, child: ErpStatCard(label: k.label, value: k.value, icon: k.icon, accentColor: k.color))).toList());
      });
}

class _QuickLink extends StatelessWidget {
  const _QuickLink({required this.icon, required this.label, required this.route});
  final IconData icon;
  final String label;
  final String route;
  @override
  Widget build(BuildContext context) => ListTile(contentPadding: EdgeInsets.zero, leading: Icon(icon, color: context.sisPrimary), title: Text(label), trailing: Icon(Icons.chevron_right, color: context.sisTextSecondary), onTap: () => context.go(route));
}

Future<void> exportDirectorReport(WidgetRef ref, BuildContext context, {required String reportType, required String format}) async {
  final l10n = context.l10n;
  try {
    final result = await ref.read(schoolDirectorRepositoryProvider).exportReport(reportType: reportType, format: format);
    final fileName = result['fileName'] as String? ?? 'report';
    final content = result['content'] as String?;
    if (content != null && content.isNotEmpty) {
      await Clipboard.setData(ClipboardData(text: content));
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.sdCopiedToClipboard(fileName))));
      }
      return;
    }
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.sdExported(fileName, '${result['format'] ?? format}'))));
    }
  } catch (e) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.sdExportFailed('$e'))));
    }
  }
}
