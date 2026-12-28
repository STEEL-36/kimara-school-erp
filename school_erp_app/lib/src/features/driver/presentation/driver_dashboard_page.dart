import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:school_erp_app/src/core/l10n/driver_module_l10n.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/features/authentication/providers/auth_provider.dart';
import 'package:school_erp_app/src/features/dashboard/providers/dashboard_provider.dart';
import 'package:school_erp_app/src/features/driver/config/driver_modules.dart';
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

class DriverDashboardPage extends ConsumerWidget {
  const DriverDashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final overviewAsync = ref.watch(driverDashboardProvider);
    final session = ref.watch(authSessionProvider);
    final firstName = session?.fullName.split(' ').first ?? l10n.drvDefaultName;

    return overviewAsync.when(
      loading: () => ErpPageScaffold(title: l10n.drvHubTitle, subtitle: l10n.drvLoadingAssignment, child: const ErpDashboardSkeleton()),
      error: (e, _) => ErpPageScaffold(
        title: l10n.drvHubTitle,
        showBack: false,
        child: ErpEmptyState(
          title: l10n.couldNotLoadDashboard,
          error: e,
          icon: Icons.cloud_off_outlined,
          action: FilledButton(onPressed: () => ref.invalidate(driverDashboardProvider), child: Text(l10n.retry)),
        ),
      ),
      data: (data) {
        if (data['error'] != null) {
          return ErpPageScaffold(
            title: l10n.drvHubTitle,
            child: ErpEmptyState(title: l10n.drvNoAssignmentTitle, message: '${data['error']}', icon: Icons.directions_bus_outlined),
          );
        }

        final assignment = data['assignment'] as Map<String, dynamic>? ?? {};
        final vehicle = data['vehicle'] as Map<String, dynamic>? ?? {};
        final inspection = data['inspectionToday'] as Map<String, dynamic>?;
        final activeTrip = data['activeTrip'] as Map<String, dynamic>?;

        return ErpPageScaffold(
          title: l10n.drvHubTitle,
          subtitle: assignment['routeName'] as String? ?? l10n.drvTodayRoute,
          scrollBody: true,
          actions: [
            FilledButton.tonalIcon(
              onPressed: () => context.go('/driver'),
              icon: const Icon(Icons.apps_outlined, size: 18),
              label: Text(l10n.navAllModules),
            ),
          ],
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SisWelcomeBanner(
                greeting: l10n.financeWelcome(firstName),
                message: l10n.drvWelcomeMessage,
              ),
              const SizedBox(height: AppSpacing.xl),
              Text(l10n.drvTodayAssignmentTitle, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700, color: context.sisTextPrimary)),
              const SizedBox(height: AppSpacing.md),
              _KpiGrid(items: [
                _Kpi(l10n.drvRouteLabel, assignment['routeName'] as String? ?? '—', Icons.route_outlined, SisTheme.primary),
                _Kpi(l10n.drvPickupLabel, assignment['pickupTime'] as String? ?? '—', Icons.schedule_outlined, AppColors.info),
                _Kpi(l10n.drvDropOffLabel, assignment['dropOffTime'] as String? ?? '—', Icons.flag_outlined, AppColors.secondary),
                _Kpi(l10n.studentsLabel, '${assignment['studentCount'] ?? '—'}', Icons.groups_outlined, AppColors.success),
                _Kpi(l10n.drvTripLabel, activeTrip?['status'] as String? ?? assignment['tripStatus'] as String? ?? '—', Icons.play_circle_outline, AppColors.warning),
              ]),
              const SizedBox(height: AppSpacing.xxl),
              LayoutBuilder(builder: (context, c) {
                final wide = c.maxWidth > 900;
                final left = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  Text(l10n.drvModVehicleTitle, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700, color: context.sisTextPrimary)),
                  const SizedBox(height: AppSpacing.md),
                  _KpiGrid(compact: true, items: [
                    _Kpi(l10n.drvPlateLabel, vehicle['plateNumber'] as String? ?? '—', Icons.confirmation_number_outlined, SisTheme.primary),
                    _Kpi(l10n.hmStatus, vehicle['status'] as String? ?? '—', Icons.info_outline, AppColors.info),
                    _Kpi(l10n.drvMileageLabel, '${vehicle['mileage'] ?? '—'} km', Icons.speed_outlined, AppColors.secondary),
                    _Kpi(l10n.drvFuelLabel, '${vehicle['fuelLevelPercent'] ?? '—'}%', Icons.local_gas_station_outlined, AppColors.success),
                    _Kpi(l10n.drvConditionLabel, vehicle['condition'] as String? ?? '—', Icons.car_repair_outlined, AppColors.warning),
                    _Kpi(l10n.drvLastServiceLabel, vehicle['lastServiceDate'] as String? ?? '—', Icons.build_outlined, AppColors.info),
                  ]),
                ]);
                final right = Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextButton.icon(
                      onPressed: () => context.go('/communication-center'),
                      icon: const Icon(Icons.notifications_outlined),
                      label: Text(l10n.doViewAllAlerts),
                    ),
                  ],
                );
                if (wide) {
                  return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Expanded(flex: 3, child: left), const SizedBox(width: AppSpacing.lg), Expanded(flex: 2, child: right)]);
                }
                return Column(children: [left, const SizedBox(height: AppSpacing.xl), right]);
              }),
              const SizedBox(height: AppSpacing.xxl),
              ErpSectionCard(
                title: l10n.drvMorningWorkflow,
                child: Column(
                  children: [
                    _QuickLink(
                      icon: Icons.fact_check_outlined,
                      label: inspection == null ? l10n.drvCompleteInspection : l10n.drvInspectionStatus('${inspection['overallStatus'] ?? ''}'),
                      route: '/driver/inspection',
                    ),
                    _QuickLink(icon: Icons.groups_outlined, label: l10n.drvReviewPassengerList, route: '/driver/passengers'),
                    _QuickLink(icon: Icons.play_circle_outline, label: activeTrip == null ? l10n.drvStartTrip : l10n.drvManageActiveTrip, route: '/driver/trip'),
                    _QuickLink(icon: Icons.report_problem_outlined, label: l10n.drvReportIncidentOrDelay, route: '/driver/incidents'),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xxl),
              FedenaModuleGrid(
                showTitle: false,
                useListLayout: true,
                modules: DriverModules.all
                    .map(
                      (m) => (
                        label: localizedDriverModuleTitle(l10n, m.id),
                        icon: m.icon,
                        route: m.route,
                        subtitle: localizedDriverModuleSubtitle(l10n, m.id),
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
        return Wrap(
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.md,
          children: items.map((k) => SizedBox(width: w, child: ErpStatCard(label: k.label, value: k.value, icon: k.icon, accentColor: k.color))).toList(),
        );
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
