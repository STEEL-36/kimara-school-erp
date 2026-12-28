import 'package:flutter/material.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';

/// Standard six-section enterprise dashboard structure (presentation only).
class EnterpriseDashboardLayout extends StatelessWidget {
  const EnterpriseDashboardLayout({
    super.key,
    this.header,
    this.kpis,
    this.recentActivity,
    this.pendingActions,
    this.analytics,
    this.notifications,
    this.quickActions,
    this.footer,
  });

  final Widget? header;
  final Widget? kpis;
  final Widget? recentActivity;
  final Widget? pendingActions;
  final Widget? analytics;
  final Widget? notifications;
  final Widget? quickActions;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      label: 'Role dashboard',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (header != null) ...[header!, const SizedBox(height: AppSpacing.xl)],
          if (kpis != null) ...[
            const _SectionLabel(title: 'Key performance indicators'),
            const SizedBox(height: AppSpacing.md),
            kpis!,
            const SizedBox(height: AppSpacing.xxl),
          ],
          if (pendingActions != null) ...[
            const _SectionLabel(title: 'Pending actions'),
            const SizedBox(height: AppSpacing.md),
            pendingActions!,
            const SizedBox(height: AppSpacing.xl),
          ],
          if (recentActivity != null) ...[
            const _SectionLabel(title: 'Recent activity'),
            const SizedBox(height: AppSpacing.md),
            recentActivity!,
            const SizedBox(height: AppSpacing.xl),
          ],
          if (analytics != null) ...[
            const _SectionLabel(title: 'Analytics'),
            const SizedBox(height: AppSpacing.md),
            analytics!,
            const SizedBox(height: AppSpacing.xl),
          ],
          if (notifications != null) ...[
            const _SectionLabel(title: 'Notifications'),
            const SizedBox(height: AppSpacing.md),
            notifications!,
            const SizedBox(height: AppSpacing.xl),
          ],
          if (quickActions != null) ...[
            const _SectionLabel(title: 'Quick actions'),
            const SizedBox(height: AppSpacing.md),
            quickActions!,
            const SizedBox(height: AppSpacing.xl),
          ],
          if (footer != null) footer!,
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.title});
  final String title;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      header: true,
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
      ),
    );
  }
}
