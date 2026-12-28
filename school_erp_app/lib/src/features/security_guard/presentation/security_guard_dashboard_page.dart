import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/core/l10n/security_guard_module_l10n.dart';
import 'package:school_erp_app/src/features/authentication/providers/auth_provider.dart';
import 'package:school_erp_app/src/features/dashboard/providers/dashboard_provider.dart';
import 'package:school_erp_app/src/features/security_guard/config/security_guard_modules.dart';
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

class SecurityGuardDashboardPage extends ConsumerWidget {
  const SecurityGuardDashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final overviewAsync = ref.watch(securityGuardDashboardProvider);
    final session = ref.watch(authSessionProvider);
    final firstName = session?.fullName.split(' ').first ?? l10n.secGuardDefaultName;

    return overviewAsync.when(
      loading: () => ErpPageScaffold(title: l10n.hmSupSecurityGuardRole, subtitle: l10n.secGuardLoadingDuties, child: const ErpDashboardSkeleton()),
      error: (e, _) => ErpPageScaffold(
        title: l10n.hmSupSecurityGuardRole,
        showBack: false,
        child: ErpEmptyState(title: l10n.couldNotLoadDashboard, error: e, icon: Icons.cloud_off_outlined, action: FilledButton(onPressed: () => ref.invalidate(securityGuardDashboardProvider), child: Text(l10n.retry))),
      ),
      data: (data) {
        if (data['error'] != null) {
          return ErpPageScaffold(title: l10n.hmSupSecurityGuardRole, child: ErpEmptyState(title: l10n.bgNoAssignment, message: '${data['error']}', icon: Icons.security_outlined));
        }

        final duties = data['todaysDuties'] as Map<String, dynamic>? ?? {};
        final summary = data['securitySummary'] as Map<String, dynamic>? ?? {};

        return ErpPageScaffold(
          title: l10n.hmSupSecurityGuardRole,
          subtitle: duties['assignedPost'] as String? ?? l10n.secGuardTodayShift,
          scrollBody: true,
          actions: [FilledButton.tonalIcon(onPressed: () => context.go('/security-guard'), icon: const Icon(Icons.apps_outlined, size: 18), label: Text(l10n.navAllModules))],
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SisWelcomeBanner(greeting: l10n.financeWelcome(firstName), message: l10n.secGuardWelcomeMessage),
              const SizedBox(height: AppSpacing.xl),
              Text(l10n.secGuardTodayDuties, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700, color: context.sisTextPrimary)),
              const SizedBox(height: AppSpacing.md),
              _KpiGrid(items: [
                _Kpi(l10n.secGuardAssignedPost, duties['assignedPost'] as String? ?? '—', Icons.door_front_door_outlined, SisTheme.primary),
                _Kpi(l10n.secGuardShiftTime, duties['shiftTime'] as String? ?? '—', Icons.schedule_outlined, AppColors.info),
                _Kpi(l10n.secGuardPatrolSchedule, duties['patrolSchedule'] as String? ?? '—', Icons.route_outlined, AppColors.secondary),
              ]),
              if ((duties['specialInstructions'] as String? ?? '').isNotEmpty) ...[
                const SizedBox(height: AppSpacing.lg),
                ErpSectionCard(title: l10n.secGuardSpecialInstructions, child: Text(duties['specialInstructions'] as String)),
              ],
              const SizedBox(height: AppSpacing.xxl),
              Text(l10n.secSecurityOverviewTitle, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700, color: context.sisTextPrimary)),
              const SizedBox(height: AppSpacing.md),
              _KpiGrid(compact: true, items: [
                _Kpi(l10n.secGuardVisitorsToday, '${summary['visitorsToday'] ?? '—'}', Icons.badge_outlined, AppColors.info),
                _Kpi(l10n.secGuardVehiclesCheckedIn, '${summary['vehiclesCheckedIn'] ?? '—'}', Icons.directions_car_outlined, AppColors.secondary),
                _Kpi(l10n.secGuardStudentExits, '${summary['studentExitRequests'] ?? '—'}', Icons.exit_to_app_outlined, AppColors.warning),
                _Kpi(l10n.secOpenCases, '${summary['openIncidents'] ?? '—'}', Icons.report_problem_outlined, AppColors.danger),
              ]),
              const SizedBox(height: AppSpacing.lg),
              TextButton.icon(
                onPressed: () => context.go('/communication-center'),
                icon: const Icon(Icons.notifications_outlined),
                label: Text(l10n.doViewAllAlerts),
              ),
              const SizedBox(height: AppSpacing.xxl),
              ErpSectionCard(
                title: l10n.secGuardShiftWorkflow,
                child: Column(children: [
                  _QuickLink(icon: Icons.badge_outlined, label: l10n.secGuardWorkflowVisitor, route: '/security-guard/visitors'),
                  _QuickLink(icon: Icons.exit_to_app_outlined, label: l10n.secGuardWorkflowStudentExit, route: '/security-guard/student-exits'),
                  _QuickLink(icon: Icons.route_outlined, label: l10n.secGuardWorkflowPatrol, route: '/security-guard/patrols'),
                  _QuickLink(icon: Icons.emergency_outlined, label: l10n.secGuardWorkflowEmergency, route: '/security-guard/emergencies'),
                ]),
              ),
              const SizedBox(height: AppSpacing.xxl),
              FedenaModuleGrid(
                showTitle: false,
                useListLayout: true,
                modules: SecurityGuardModules.all
                    .map(
                      (m) => (
                        label: localizedSecurityGuardModuleTitle(l10n, m.id),
                        icon: m.icon,
                        route: m.route,
                        subtitle: localizedSecurityGuardModuleSubtitle(l10n, m.id),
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
  Widget build(BuildContext context) => ListTile(contentPadding: EdgeInsets.zero, leading: Icon(icon, color: context.sisPrimary), title: Text(label), trailing: Icon(Icons.chevron_right, color: context.sisTextSecondary), onTap: () => context.go(route));
}
