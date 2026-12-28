import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';
import 'package:school_erp_app/src/shared/widgets/fedena_module_tile.dart';
/// Fedena reports & analytics hub.
class ReportsPage extends StatelessWidget {
  const ReportsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final reports = [
      (icon: Icons.school_outlined, title: l10n.reportsStudentDirectory, subtitle: l10n.reportsStudentDirectorySubtitle, route: '/students'),
      (icon: Icons.fact_check_outlined, title: l10n.reportsAttendanceSummary, subtitle: l10n.reportsAttendanceSummarySubtitle, route: '/academics'),
      (icon: Icons.payments_outlined, title: l10n.reportsFeeCollection, subtitle: l10n.reportsFeeCollectionSubtitle, route: '/finance'),
      (icon: Icons.menu_book_outlined, title: l10n.reportsReportCards, subtitle: l10n.reportsReportCardsSubtitle, route: '/academics'),
      (icon: Icons.hub_outlined, title: l10n.reportsWorkflowAnalytics, subtitle: l10n.reportsWorkflowAnalyticsSubtitle, route: '/workflow/analytics'),
      (icon: Icons.fact_check_outlined, title: l10n.reportsAuditTrail, subtitle: l10n.reportsAuditTrailSubtitle, route: '/audit'),
    ];
    return ErpPageScaffold(
      title: l10n.navReports,
      subtitle: l10n.reportsCenterSubtitle,
      actions: [
        FilledButton.tonalIcon(
          onPressed: () => context.go('/reports/enterprise'),
          icon: const Icon(Icons.analytics_outlined, size: 18),
          label: Text(l10n.reportsEnterpriseReporting),
        ),
      ],
      child: FedenaModuleGrid(
        title: l10n.reportsAvailableReports,
        showTitle: true,
        modules: [
          for (final r in reports)
            (label: r.title, icon: r.icon, route: r.route, subtitle: r.subtitle),
        ],
        onModuleTap: (route) => context.go(route),
      ),
    );
  }
}
