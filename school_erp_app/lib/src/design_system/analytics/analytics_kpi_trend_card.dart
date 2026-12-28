import 'package:flutter/material.dart';
import 'package:school_erp_app/src/design_system/premium_kpi_card.dart';
import 'package:school_erp_app/src/theme/app_colors.dart';

/// KPI card with optional period-over-period trend indicator.
class AnalyticsKpiTrendCard extends StatelessWidget {
  const AnalyticsKpiTrendCard({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    this.trendPercent,
    this.accentColor,
    this.onTap,
  });

  final String label;
  final String value;
  final IconData icon;
  final double? trendPercent;
  final Color? accentColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final trend = trendPercent;
    final child = Stack(
      children: [
        PremiumKpiCard(
          label: label,
          value: value,
          icon: icon,
          accentColor: accentColor ?? Theme.of(context).colorScheme.primary,
          delta: trend,
        ),
      ],
    );

    if (onTap == null) return child;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        hoverColor: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
        child: child,
      ),
    );
  }

  static Color trendColor(double? trend) {
    if (trend == null) return AppColors.info;
    if (trend > 0) return AppColors.success;
    if (trend < 0) return AppColors.danger;
    return AppColors.info;
  }
}
