import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:school_erp_app/src/core/l10n/head_boarding_module_l10n.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/features/authentication/providers/auth_provider.dart';
import 'package:school_erp_app/src/features/dashboard/providers/dashboard_provider.dart';
import 'package:school_erp_app/src/features/head_boarding/config/head_boarding_modules.dart';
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

class HeadBoardingDashboardPage extends ConsumerWidget {
  const HeadBoardingDashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final overviewAsync = ref.watch(headBoardingDashboardProvider);
    final session = ref.watch(authSessionProvider);
    final firstName = session?.fullName.split(' ').first ?? l10n.hbDefaultName;

    return overviewAsync.when(
      loading: () => ErpPageScaffold(title: l10n.hbHeadRole, subtitle: l10n.hbLoadingOverview, child: const ErpDashboardSkeleton()),
      error: (e, _) => ErpPageScaffold(
        title: l10n.hbHeadRole,
        showBack: false,
        child: ErpEmptyState(title: l10n.couldNotLoadDashboard, error: e, icon: Icons.cloud_off_outlined, action: FilledButton(onPressed: () => ref.invalidate(headBoardingDashboardProvider), child: Text(l10n.retry))),
      ),
      data: (data) {
        final hostel = data['hostelSummary'] as Map<String, dynamic>? ?? {};
        final welfare = data['welfareSummary'] as Map<String, dynamic>? ?? {};
        final discipline = data['disciplineSummary'] as Map<String, dynamic>? ?? {};
        final pending = data['pendingApprovals'] as Map<String, dynamic>? ?? {};

        return ErpPageScaffold(
          title: l10n.hbHeadRole,
          subtitle: l10n.hbDashboardSubtitle,
          scrollBody: true,
          actions: [FilledButton.tonalIcon(onPressed: () => context.go('/head-boarding'), icon: const Icon(Icons.apps_outlined, size: 18), label: Text(l10n.navAllModules))],
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SisWelcomeBanner(greeting: l10n.financeWelcome(firstName), message: l10n.hbWelcomeMessage),
              const SizedBox(height: AppSpacing.xl),
              Text(l10n.hbHostelSummary, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700, color: context.sisTextPrimary)),
              const SizedBox(height: AppSpacing.md),
              _KpiGrid(items: [
                _Kpi(l10n.hbKpiBoardingStudents, '${hostel['totalBoardingStudents'] ?? '—'}', Icons.groups_outlined, AppColors.success),
                _Kpi(l10n.hbKpiHostels, '${hostel['totalHostels'] ?? '—'}', Icons.night_shelter_outlined, SisTheme.primary),
                _Kpi(l10n.hbKpiOccupiedBeds, '${hostel['occupiedBeds'] ?? '—'}', Icons.bed_outlined, AppColors.info),
                _Kpi(l10n.hbKpiAvailableBeds, '${hostel['availableBeds'] ?? '—'}', Icons.event_seat_outlined, AppColors.secondary),
                _Kpi(l10n.hbKpiUtilization, '${hostel['capacityUtilization'] ?? '—'}%', Icons.pie_chart_outline, AppColors.warning),
              ]),
              const SizedBox(height: AppSpacing.xxl),
              LayoutBuilder(builder: (context, c) {
                final wide = c.maxWidth > 900;
                final left = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  Text(l10n.hbWelfareDiscipline, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700, color: context.sisTextPrimary)),
                  const SizedBox(height: AppSpacing.md),
                  _KpiGrid(compact: true, items: [
                    _Kpi(l10n.hbKpiSick, '${welfare['sickStudents'] ?? '—'}', Icons.local_hospital_outlined, AppColors.warning),
                    _Kpi(l10n.hbKpiIsolation, '${welfare['studentsInIsolation'] ?? '—'}', Icons.shield_outlined, AppColors.info),
                    _Kpi(l10n.hbKpiCounseling, '${welfare['studentsUnderCounseling'] ?? '—'}', Icons.psychology_outlined, AppColors.secondary),
                    _Kpi(l10n.hbKpiSpecialNeeds, '${welfare['specialNeedsStudents'] ?? '—'}', Icons.accessibility_new_outlined, AppColors.success),
                    _Kpi(l10n.hbKpiDiscipline, '${discipline['activeDisciplineCases'] ?? '—'}', Icons.gavel_outlined, AppColors.warning),
                    _Kpi(l10n.hbKpiWarnings, '${discipline['studentsOnWarning'] ?? '—'}', Icons.warning_amber_outlined, AppColors.info),
                  ]),
                ]);
                final right = Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(l10n.sdPendingApprovalsSection, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700, color: context.sisTextPrimary)),
                    const SizedBox(height: AppSpacing.md),
                    ErpSectionCard(
                      title: l10n.hbBoardingAdmissionsTitle,
                      subtitle: l10n.hbBoardingAdmissionsSubtitle,
                      child: _ApprovalTile(
                        icon: Icons.how_to_reg_outlined,
                        label: l10n.hbModPendingTitle,
                        count: pending['pendingAdmissions'] as int? ?? 0,
                        route: '/head-boarding/pending-admissions',
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    TextButton.icon(
                      onPressed: () => context.go('/communication-center'),
                      icon: const Icon(Icons.notifications_outlined),
                      label: Text(l10n.doViewAllAlerts),
                    ),
                  ],
                );
                if (wide) return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Expanded(flex: 3, child: left), const SizedBox(width: AppSpacing.lg), Expanded(flex: 2, child: right)]);
                return Column(children: [left, const SizedBox(height: AppSpacing.xl), right]);
              }),
              OperationsCommandCenterView(
                commandCenter: data['commandCenter'] as Map<String, dynamic>?,
                variant: OperationsCenterVariant.boarding,
              ),
              const SizedBox(height: AppSpacing.xxl),
              ErpSectionCard(
                title: l10n.doDailyWorkflow,
                child: Column(
                  children: [
                    _QuickLink(icon: Icons.how_to_reg_outlined, label: l10n.hbWorkflowPendingAdmissions, route: '/head-boarding/pending-admissions'),
                    _QuickLink(icon: Icons.fact_check_outlined, label: l10n.hbWorkflowMorningRollCall, route: '/head-boarding/attendance'),
                    _QuickLink(icon: Icons.event_available_outlined, label: l10n.hbWorkflowReviewLeave, route: '/head-boarding/leave'),
                    _QuickLink(icon: Icons.local_hospital_outlined, label: l10n.hbWorkflowMonitorHealth, route: '/head-boarding/health'),
                    _QuickLink(icon: Icons.people_outline, label: l10n.hbWorkflowApproveVisitors, route: '/head-boarding/visitors'),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xxl),
              FedenaModuleGrid(
                showTitle: false,
                useListLayout: true,
                modules: HeadBoardingModules.all
                    .map(
                      (m) => (
                        label: localizedHeadBoardingModuleTitle(l10n, m.id),
                        icon: m.icon,
                        route: m.route,
                        subtitle: localizedHeadBoardingModuleSubtitle(l10n, m.id),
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
        final cols = compact ? (c.maxWidth > 720 ? 3 : 2) : (c.maxWidth > 960 ? 3 : 2);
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

class _ApprovalTile extends StatelessWidget {
  const _ApprovalTile({required this.icon, required this.label, required this.count, required this.route});
  final IconData icon;
  final String label;
  final int count;
  final String route;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: CircleAvatar(
        backgroundColor: context.sisPrimaryContainer,
        child: Icon(icon, size: 18, color: context.sisPrimary),
      ),
      title: Text(label),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Chip(label: Text('$count'), visualDensity: VisualDensity.compact),
          const SizedBox(width: 8),
          Icon(Icons.chevron_right, color: context.sisTextSecondary),
        ],
      ),
      onTap: () => context.go(route),
    );
  }
}
