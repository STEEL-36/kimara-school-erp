import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/core/l10n/printing_officer_module_l10n.dart';
import 'package:school_erp_app/src/features/authentication/providers/auth_provider.dart';
import 'package:school_erp_app/src/features/dashboard/providers/dashboard_provider.dart';
import 'package:school_erp_app/src/features/printing_officer/config/printing_officer_modules.dart';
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

class PrintingOfficerDashboardPage extends ConsumerWidget {
  const PrintingOfficerDashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final overviewAsync = ref.watch(printingOfficerDashboardProvider);
    final session = ref.watch(authSessionProvider);
    final firstName = session?.fullName.split(' ').first ?? l10n.poDefaultName;

    return overviewAsync.when(
      loading: () => ErpPageScaffold(
        title: l10n.poHubTitle,
        subtitle: l10n.poLoadingOverview,
        child: const ErpDashboardSkeleton(),
      ),
      error: (e, _) => ErpPageScaffold(
        title: l10n.poHubTitle,
        showBack: false,
        child: ErpEmptyState(
          title: l10n.couldNotLoadDashboard,
          error: e,
          icon: Icons.cloud_off_outlined,
          action: FilledButton(
            onPressed: () => ref.invalidate(printingOfficerDashboardProvider),
            child: Text(l10n.retry),
          ),
        ),
      ),
      data: (data) {
        final queue = data['printQueue'] as Map<String, dynamic>? ?? {};
        final resources = data['resourceStatus'] as Map<String, dynamic>? ?? {};

        return ErpPageScaffold(
          title: l10n.poHubTitle,
          subtitle: l10n.poDashboardSubtitle,
          scrollBody: true,
          actions: [
            FilledButton.tonalIcon(
              onPressed: () => context.go('/printing-officer'),
              icon: const Icon(Icons.apps_outlined, size: 18),
              label: Text(l10n.navAllModules),
            ),
          ],
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SisWelcomeBanner(greeting: l10n.financeWelcome(firstName), message: l10n.poWelcomeMessage),
              const SizedBox(height: AppSpacing.xl),
              Text(l10n.poPrintQueue, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700, color: context.sisTextPrimary)),
              const SizedBox(height: AppSpacing.md),
              _KpiGrid(items: [
                _Kpi(l10n.poKpiPending, '${queue['pending'] ?? '—'}', Icons.hourglass_empty_outlined, AppColors.warning),
                _Kpi(l10n.poKpiApproved, '${queue['approved'] ?? '—'}', Icons.check_circle_outline, AppColors.info),
                _Kpi(l10n.poKpiCompleted, '${queue['completed'] ?? '—'}', Icons.task_alt_outlined, AppColors.secondary),
                _Kpi(l10n.poKpiFailed, '${queue['failed'] ?? '—'}', Icons.error_outline, AppColors.danger),
              ]),
              const SizedBox(height: AppSpacing.xxl),
              Text(l10n.poResourceStatus, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700, color: context.sisTextPrimary)),
              const SizedBox(height: AppSpacing.md),
              _KpiGrid(compact: true, items: [
                _Kpi(l10n.poKpiPrintersOnline, '${resources['printersOnline'] ?? '—'} / ${resources['printersTotal'] ?? '—'}', Icons.print_outlined, SisTheme.primary),
                _Kpi(l10n.poKpiLowStock, '${resources['lowStockItems'] ?? '—'}', Icons.inventory_2_outlined, AppColors.warning),
                _Kpi(l10n.poKpiAvgToner, '${resources['avgTonerLevel'] ?? '—'}%', Icons.tonality_outlined, AppColors.info),
              ]),
              const SizedBox(height: AppSpacing.lg),
              TextButton.icon(
                onPressed: () => context.go('/communication-center'),
                icon: const Icon(Icons.notifications_outlined),
                label: Text(l10n.doViewAllAlerts),
              ),
              const SizedBox(height: AppSpacing.xxl),
              ErpSectionCard(
                title: l10n.poQuickActions,
                child: Column(children: [
                  _QuickLink(icon: Icons.print_outlined, label: l10n.poQuickProcessQueue, route: '/printing-officer/queue'),
                  _QuickLink(icon: Icons.devices_outlined, label: l10n.poQuickCheckPrinters, route: '/printing-officer/printers'),
                  _QuickLink(icon: Icons.document_scanner_outlined, label: l10n.poQuickArchiveScan, route: '/printing-officer/scanning'),
                ]),
              ),
              const SizedBox(height: AppSpacing.xxl),
              FedenaModuleGrid(
                showTitle: false,
                useListLayout: true,
                modules: PrintingOfficerModules.all
                    .map(
                      (m) => (
                        label: localizedPrintingOfficerModuleTitle(l10n, m.id),
                        icon: m.icon,
                        route: m.route,
                        subtitle: localizedPrintingOfficerModuleSubtitle(l10n, m.id),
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
        final cols = compact ? (c.maxWidth > 720 ? 3 : 2) : (c.maxWidth > 960 ? 4 : 2);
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
