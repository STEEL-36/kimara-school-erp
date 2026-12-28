import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:school_erp_app/src/shared/widgets/erp_section_card.dart';
import 'package:school_erp_app/src/theme/app_colors.dart';

/// Executive alert strip for command centers.
class AnalyticsAlertPanel extends StatelessWidget {
  const AnalyticsAlertPanel({super.key, required this.alerts, this.title = 'Executive alerts'});

  final List<Map<String, dynamic>> alerts;
  final String title;

  @override
  Widget build(BuildContext context) {
    if (alerts.isEmpty) return const SizedBox.shrink();

    return ErpSectionCard(
      title: title,
      subtitle: '${alerts.length} item(s) need attention',
      child: Column(
        children: [
          for (final alert in alerts.take(8)) _AlertRow(alert: alert),
        ],
      ),
    );
  }
}

class _AlertRow extends StatelessWidget {
  const _AlertRow({required this.alert});
  final Map<String, dynamic> alert;

  Color _color(String? severity) => switch (severity?.toUpperCase()) {
        'HIGH' => AppColors.danger,
        'LOW' => AppColors.info,
        _ => AppColors.warning,
      };

  @override
  Widget build(BuildContext context) {
    final severity = alert['severity']?.toString() ?? alert['priority']?.toString() ?? 'MEDIUM';
    final color = _color(severity);
    final route = alert['route']?.toString();

    return Material(
      color: color.withValues(alpha: 0.06),
      borderRadius: BorderRadius.circular(10),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: route != null && route.isNotEmpty ? () => context.push(route) : null,
        hoverColor: color.withValues(alpha: 0.12),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              Icon(Icons.notifications_active_outlined, size: 20, color: color),
              const SizedBox(width: 12),
              Expanded(child: Text(alert['title']?.toString() ?? 'Alert', style: Theme.of(context).textTheme.bodyMedium)),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(severity, style: Theme.of(context).textTheme.labelSmall?.copyWith(color: color, fontWeight: FontWeight.w700)),
              ),
              if (route != null) ...[const SizedBox(width: 4), Icon(Icons.chevron_right, size: 18, color: color)],
            ],
          ),
        ),
      ),
    );
  }
}
