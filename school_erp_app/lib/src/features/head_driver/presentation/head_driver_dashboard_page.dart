import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:school_erp_app/src/core/l10n/head_driver_module_l10n.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/features/authentication/providers/auth_provider.dart';
import 'package:school_erp_app/src/features/dashboard/providers/dashboard_provider.dart';
import 'package:school_erp_app/src/features/head_driver/config/head_driver_modules.dart';
import 'package:school_erp_app/src/shared/widgets/erp_empty_state.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';
import 'package:school_erp_app/src/shared/widgets/erp_section_card.dart';
import 'package:school_erp_app/src/shared/widgets/erp_skeleton.dart';
import 'package:school_erp_app/src/shared/widgets/erp_stat_card.dart';
import 'package:school_erp_app/src/shared/widgets/fedena_module_tile.dart';
import 'package:school_erp_app/src/shared/widgets/sis_welcome_banner.dart';
import 'package:school_erp_app/src/theme/app_colors.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';
import 'package:school_erp_app/src/theme/sis_theme.dart';

class HeadDriverDashboardPage extends ConsumerWidget {
  const HeadDriverDashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final overviewAsync = ref.watch(headDriverDashboardProvider);
    final session = ref.watch(authSessionProvider);
    final firstName = session?.fullName.split(' ').first ?? l10n.hmSupHeadDriverRole;

    return overviewAsync.when(
      loading: () => ErpPageScaffold(title: l10n.hmSupHeadDriverRole, subtitle: l10n.hdLoadingOverview, child: const ErpDashboardSkeleton()),
      error: (e, _) => ErpPageScaffold(
        title: l10n.hmSupHeadDriverRole,
        showBack: false,
        child: ErpEmptyState(title: l10n.couldNotLoadDashboard, error: e, icon: Icons.cloud_off_outlined, action: FilledButton(onPressed: () => ref.invalidate(headDriverDashboardProvider), child: Text(l10n.retry))),
      ),
      data: (data) {
        final overview = data['transportOverview'] as Map<String, dynamic>? ?? {};
        final daily = data['dailyOperations'] as Map<String, dynamic>? ?? {};
        final pending = data['pendingApprovals'] as Map<String, dynamic>? ?? {};

        return ErpPageScaffold(
          title: l10n.hmSupHeadDriverRole,
          subtitle: l10n.hdCommandCenterSubtitle,
          scrollBody: true,
          actions: [FilledButton.tonalIcon(onPressed: () => context.go('/head-driver'), icon: const Icon(Icons.apps_outlined, size: 18), label: Text(l10n.navAllModules))],
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SisWelcomeBanner(greeting: l10n.financeWelcome(firstName), message: l10n.hdWelcomeMessage),
              const SizedBox(height: AppSpacing.xl),
              Text(l10n.hdTransportOverview, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700, color: context.sisTextPrimary)),
              const SizedBox(height: AppSpacing.md),
              _KpiGrid(items: [
                _Kpi(l10n.hdKpiTotalVehicles, '${overview['totalVehicles'] ?? '—'}', Icons.directions_bus_outlined, AppColors.info),
                _Kpi(l10n.hdKpiActive, '${overview['activeVehicles'] ?? '—'}', Icons.check_circle_outline, AppColors.success),
                _Kpi(l10n.hdKpiMaintenance, '${overview['vehiclesUnderMaintenance'] ?? '—'}', Icons.build_outlined, AppColors.warning),
                _Kpi(l10n.hdKpiDrivers, '${overview['totalDrivers'] ?? '—'}', Icons.badge_outlined, AppColors.secondary),
                _Kpi(l10n.hdKpiActiveRoutes, '${overview['activeRoutes'] ?? '—'}', Icons.route_outlined, SisTheme.primary),
              ]),
              const SizedBox(height: AppSpacing.xxl),
              LayoutBuilder(builder: (context, c) {
                final wide = c.maxWidth > 900;
                final left = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  Text(l10n.hdDailyOperations, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700, color: context.sisTextPrimary)),
                  const SizedBox(height: AppSpacing.md),
                  _KpiGrid(compact: true, items: [
                    _Kpi(l10n.hdKpiScheduledToday, '${daily['vehiclesScheduledToday'] ?? '—'}', Icons.event_outlined, AppColors.info),
                    _Kpi(l10n.hdKpiDriversAssigned, '${daily['driversAssignedToday'] ?? '—'}', Icons.person_outline, AppColors.secondary),
                    _Kpi(l10n.hdKpiTransportUsers, '${daily['studentsUsingTransport'] ?? '—'}', Icons.groups_outlined, AppColors.success),
                    _Kpi(l10n.hdKpiRouteCompletion, '${daily['routeCompletionPercent'] ?? '—'}%', Icons.done_all_outlined, SisTheme.primary),
                  ]),
                ]);
                final right = Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(l10n.sdPendingApprovalsSection, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700, color: context.sisTextPrimary)),
                    const SizedBox(height: AppSpacing.md),
                    ErpSectionCard(
                      title: l10n.hdTransportAdmissionsTitle,
                      subtitle: l10n.hdTransportAdmissionsSubtitle,
                      child: _ApprovalTile(
                        icon: Icons.how_to_reg_outlined,
                        label: l10n.hdModPendingTitle,
                        count: pending['pendingAdmissions'] as int? ?? 0,
                        route: '/transport/pending-admissions',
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
              const SizedBox(height: AppSpacing.xxl),
              ErpSectionCard(
                title: l10n.hdDailyWorkflow,
                child: Column(
                  children: [
                    _QuickLink(icon: Icons.how_to_reg_outlined, label: l10n.hdWorkflowPendingAdmissions, route: '/transport/pending-admissions'),
                    _QuickLink(icon: Icons.directions_bus_outlined, label: l10n.hdWorkflowVehicleReadiness, route: '/head-driver/vehicles'),
                    _QuickLink(icon: Icons.badge_outlined, label: l10n.hdWorkflowAssignDrivers, route: '/head-driver/drivers'),
                    _QuickLink(icon: Icons.today_outlined, label: l10n.hdWorkflowMonitorRoutes, route: '/head-driver/trips'),
                    _QuickLink(icon: Icons.report_problem_outlined, label: l10n.hdWorkflowRecordIncidents, route: '/head-driver/incidents'),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xxl),
              FedenaModuleGrid(
                showTitle: false,
                useListLayout: true,
                modules: HeadDriverModules.all
                    .map(
                      (m) => (
                        label: localizedHeadDriverModuleTitle(l10n, m.id),
                        icon: m.icon,
                        route: m.route,
                        subtitle: localizedHeadDriverModuleSubtitle(l10n, m.id),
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
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: context.sisPrimary),
      title: Text(label),
      trailing: Icon(Icons.chevron_right, color: context.sisTextSecondary),
      onTap: () => context.go(route),
    );
  }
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
