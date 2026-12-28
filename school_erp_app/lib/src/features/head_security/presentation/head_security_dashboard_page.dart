import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:school_erp_app/src/core/l10n/head_security_module_l10n.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/features/authentication/providers/auth_provider.dart';
import 'package:school_erp_app/src/features/dashboard/providers/dashboard_provider.dart';
import 'package:school_erp_app/src/features/head_security/config/head_security_modules.dart';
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

class HeadSecurityDashboardPage extends ConsumerWidget {
  const HeadSecurityDashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final overviewAsync = ref.watch(headSecurityDashboardProvider);
    final session = ref.watch(authSessionProvider);
    final firstName = session?.fullName.split(' ').first ?? l10n.doDefaultName;

    return overviewAsync.when(
      loading: () => ErpPageScaffold(title: l10n.hmSupHeadSecurityRole, subtitle: l10n.secLoadingOverview, child: const ErpDashboardSkeleton()),
      error: (e, _) => ErpPageScaffold(
        title: l10n.hmSupHeadSecurityRole,
        showBack: false,
        child: ErpEmptyState(title: l10n.couldNotLoadDashboard, error: e, icon: Icons.cloud_off_outlined, action: FilledButton(onPressed: () => ref.invalidate(headSecurityDashboardProvider), child: Text(l10n.retry))),
      ),
      data: (data) {
        final overview = data['securityOverview'] as Map<String, dynamic>? ?? {};
        final incidents = data['incidentSummary'] as Map<String, dynamic>? ?? {};

        return ErpPageScaffold(
          title: l10n.hmSupHeadSecurityRole,
          subtitle: l10n.secHeadDashboardSubtitle,
          scrollBody: true,
          actions: [FilledButton.tonalIcon(onPressed: () => context.go('/head-security'), icon: const Icon(Icons.apps_outlined, size: 18), label: Text(l10n.navAllModules))],
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SisWelcomeBanner(greeting: l10n.financeWelcome(firstName), message: l10n.secHeadWelcomeMessage),
              const SizedBox(height: AppSpacing.xl),
              Text(l10n.secSecurityOverviewTitle, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700, color: context.sisTextPrimary)),
              const SizedBox(height: AppSpacing.md),
              _KpiGrid(items: [
                _Kpi(l10n.secKpiTotalGuards, '${overview['totalSecurityGuards'] ?? '—'}', Icons.groups_outlined, SisTheme.primary),
                _Kpi(l10n.secKpiOnDuty, '${overview['guardsOnDuty'] ?? '—'}', Icons.verified_user_outlined, AppColors.success),
                _Kpi(l10n.secKpiActiveIncidents, '${overview['activeSecurityIncidents'] ?? '—'}', Icons.report_problem_outlined, AppColors.warning),
                _Kpi(l10n.secKpiVisitorsOnCampus, '${overview['visitorsOnCampus'] ?? '—'}', Icons.badge_outlined, AppColors.info),
                _Kpi(l10n.secKpiVehiclesOnCampus, '${overview['vehiclesOnCampus'] ?? '—'}', Icons.directions_car_outlined, AppColors.secondary),
              ]),
              const SizedBox(height: AppSpacing.xxl),
              Text(l10n.secIncidentSummary, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700, color: context.sisTextPrimary)),
              const SizedBox(height: AppSpacing.md),
              _KpiGrid(compact: true, items: [
                _Kpi(l10n.secOpenCases, '${incidents['openCases'] ?? '—'}', Icons.folder_open_outlined, AppColors.warning),
                _Kpi(l10n.secInvestigating, '${incidents['investigationsInProgress'] ?? '—'}', Icons.manage_search_outlined, AppColors.info),
                _Kpi(l10n.secResolved, '${incidents['resolvedCases'] ?? '—'}', Icons.task_alt_outlined, AppColors.success),
              ]),
              const SizedBox(height: AppSpacing.lg),
              TextButton.icon(
                onPressed: () => context.go('/communication-center'),
                icon: const Icon(Icons.notifications_outlined),
                label: Text(l10n.doViewAllAlerts),
              ),
              OperationsCommandCenterView(
                commandCenter: data['commandCenter'] as Map<String, dynamic>?,
                variant: OperationsCenterVariant.security,
              ),
              const SizedBox(height: AppSpacing.xxl),
              ErpSectionCard(
                title: l10n.doDailyWorkflow,
                child: Column(children: [
                  _QuickLink(icon: Icons.groups_outlined, label: l10n.secWorkflowGuards, route: '/head-security/personnel'),
                  _QuickLink(icon: Icons.badge_outlined, label: l10n.secWorkflowVisitors, route: '/head-security/visitors'),
                  _QuickLink(icon: Icons.report_problem_outlined, label: l10n.secWorkflowIncidents, route: '/head-security/incidents'),
                  _QuickLink(icon: Icons.route_outlined, label: l10n.secWorkflowPatrols, route: '/head-security/patrols'),
                ]),
              ),
              const SizedBox(height: AppSpacing.xxl),
              FedenaModuleGrid(
                showTitle: false,
                useListLayout: true,
                modules: HeadSecurityModules.all
                    .map(
                      (m) => (
                        label: localizedHeadSecurityModuleTitle(l10n, m.id),
                        icon: m.icon,
                        route: m.route,
                        subtitle: localizedHeadSecurityModuleSubtitle(l10n, m.id),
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
