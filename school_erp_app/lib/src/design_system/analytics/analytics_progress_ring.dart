import 'package:flutter/material.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';

/// Circular progress indicator for occupancy / completion metrics.
class AnalyticsProgressRing extends StatelessWidget {
  const AnalyticsProgressRing({
    super.key,
    required this.label,
    required this.percent,
    this.size = 88,
    this.color,
  });

  final String label;
  final double percent;
  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final c = color ?? scheme.primary;
    final clamped = percent.clamp(0, 100) / 100;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: size,
          height: size,
          child: Stack(
            alignment: Alignment.center,
            children: [
              CircularProgressIndicator(
                value: clamped,
                strokeWidth: 8,
                backgroundColor: scheme.surfaceContainerHighest,
                color: c,
              ),
              Text(
                '${percent.toStringAsFixed(0)}%',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(label, style: Theme.of(context).textTheme.labelMedium, textAlign: TextAlign.center),
      ],
    );
  }
}
