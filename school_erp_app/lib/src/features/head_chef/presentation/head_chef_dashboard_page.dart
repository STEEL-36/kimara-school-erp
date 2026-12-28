import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:school_erp_app/src/core/l10n/head_chef_module_l10n.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/features/authentication/providers/auth_provider.dart';
import 'package:school_erp_app/src/features/dashboard/providers/dashboard_provider.dart';
import 'package:school_erp_app/src/features/head_chef/config/head_chef_modules.dart';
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

class HeadChefDashboardPage extends ConsumerWidget {
  const HeadChefDashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final overviewAsync = ref.watch(headChefDashboardProvider);
    final session = ref.watch(authSessionProvider);
    final firstName = session?.fullName.split(' ').first ?? l10n.hcDefaultName;

    return overviewAsync.when(
      loading: () => ErpPageScaffold(
        title: l10n.hcHubTitle,
        subtitle: l10n.hcLoadingOverview,
        child: const ErpDashboardSkeleton(),
      ),
      error: (e, _) => ErpPageScaffold(
        title: l10n.hcHubTitle,
        showBack: false,
        child: ErpEmptyState(
          title: l10n.couldNotLoadDashboard,
          error: e,
          icon: Icons.cloud_off_outlined,
          action: FilledButton(
            onPressed: () => ref.invalidate(headChefDashboardProvider),
            child: Text(l10n.retry),
          ),
        ),
      ),
      data: (data) {
        final overview = data['kitchenOverview'] as Map<String, dynamic>? ?? {};
        final inventory = data['inventorySummary'] as Map<String, dynamic>? ?? {};

        return ErpPageScaffold(
          title: l10n.hcHubTitle,
          subtitle: l10n.hcDashboardSubtitle,
          scrollBody: true,
          actions: [
            FilledButton.tonalIcon(
              onPressed: () => context.go('/head-chef'),
              icon: const Icon(Icons.apps_outlined, size: 18),
              label: Text(l10n.navAllModules),
            ),
          ],
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SisWelcomeBanner(greeting: l10n.financeWelcome(firstName), message: l10n.hcWelcomeMessage),
              const SizedBox(height: AppSpacing.xl),
              Text(l10n.hcKitchenOverview, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700, color: context.sisTextPrimary)),
              const SizedBox(height: AppSpacing.md),
              _KpiGrid(items: [
                _Kpi(l10n.hcKpiMealsToday, '${overview['mealsScheduledToday'] ?? '—'}', Icons.restaurant_menu_outlined, SisTheme.primary),
                _Kpi(l10n.hcKpiStudents, '${overview['studentsToServe'] ?? '—'}', Icons.school_outlined, AppColors.success),
                _Kpi(l10n.hcKpiStaffMeals, '${overview['staffToServe'] ?? '—'}', Icons.badge_outlined, AppColors.info),
                _Kpi(l10n.hcKpiSpecialDiets, '${overview['specialDietStudents'] ?? '—'}', Icons.no_food_outlined, AppColors.warning),
                _Kpi(l10n.hcKpiActiveStaff, '${overview['activeKitchenStaff'] ?? '—'}', Icons.groups_outlined, AppColors.secondary),
              ]),
              const SizedBox(height: AppSpacing.xxl),
              Text(l10n.hcInventorySummary, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700, color: context.sisTextPrimary)),
              const SizedBox(height: AppSpacing.md),
              _KpiGrid(compact: true, items: [
                _Kpi(l10n.hcKpiLowStock, '${inventory['lowStockItems'] ?? '—'}', Icons.trending_down_outlined, AppColors.warning),
                _Kpi(l10n.hcKpiOutOfStock, '${inventory['outOfStockItems'] ?? '—'}', Icons.remove_shopping_cart_outlined, AppColors.secondary),
                _Kpi(l10n.hcKpiExpiring, '${inventory['expiringFoodItems'] ?? '—'}', Icons.event_busy_outlined, AppColors.warning),
                _Kpi(l10n.hcKpiDeliveries, '${inventory['recentDeliveries'] ?? '—'}', Icons.local_shipping_outlined, AppColors.success),
              ]),
              const SizedBox(height: AppSpacing.lg),
              TextButton.icon(
                onPressed: () => context.go('/communication-center'),
                icon: const Icon(Icons.notifications_outlined),
                label: Text(l10n.doViewAllAlerts),
              ),
              const SizedBox(height: AppSpacing.xxl),
              ErpSectionCard(
                title: l10n.hcDailyWorkflow,
                child: Column(children: [
                  _QuickLink(icon: Icons.calendar_month_outlined, label: l10n.hcQuickMealSchedule, route: '/head-chef/meal-plans'),
                  _QuickLink(icon: Icons.inventory_2_outlined, label: l10n.hcQuickIngredients, route: '/head-chef/inventory'),
                  _QuickLink(icon: Icons.groups_outlined, label: l10n.hcQuickStaffDuties, route: '/head-chef/staff'),
                  _QuickLink(icon: Icons.clean_hands_outlined, label: l10n.hcQuickHygiene, route: '/head-chef/hygiene'),
                ]),
              ),
              const SizedBox(height: AppSpacing.xxl),
              FedenaModuleGrid(
                showTitle: false,
                useListLayout: true,
                modules: HeadChefModules.all
                    .map(
                      (m) => (
                        label: localizedHeadChefModuleTitle(l10n, m.id),
                        icon: m.icon,
                        route: m.route,
                        subtitle: localizedHeadChefModuleSubtitle(l10n, m.id),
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
