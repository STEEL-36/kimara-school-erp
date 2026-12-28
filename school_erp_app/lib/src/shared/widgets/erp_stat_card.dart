import 'package:flutter/material.dart';
import 'package:school_erp_app/src/design_system/premium_kpi_card.dart';

/// Enterprise KPI card — delegates to premium fintech-style tile.
class ErpStatCard extends StatelessWidget {
  const ErpStatCard({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    this.hint,
    this.accentColor,
    this.trendDelta,
    this.onTap,
  });

  final String label;
  final String value;
  final IconData icon;
  final String? hint;
  final Color? accentColor;
  final double? trendDelta;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return PremiumKpiCard(
      label: label,
      value: value,
      icon: icon,
      accentColor: accentColor,
      delta: trendDelta,
      deltaLabel: hint,
      onTap: onTap,
    );
  }
}
