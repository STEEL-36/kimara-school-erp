import 'package:flutter/material.dart';
import 'package:school_erp_app/src/theme/app_colors.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';

/// Ranked comparison list (classes, subjects, streams).
class AnalyticsComparisonList extends StatelessWidget {
  const AnalyticsComparisonList({
    super.key,
    required this.title,
    required this.items,
    this.valueKey = 'average',
    this.nameKey = 'name',
    this.onItemTap,
  });

  final String title;
  final List<Map<String, dynamic>> items;
  final String valueKey;
  final String nameKey;
  final void Function(Map<String, dynamic> item)? onItemTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    if (items.isEmpty) {
      return Text('No comparison data', style: TextStyle(color: scheme.onSurfaceVariant));
    }

    final maxVal = items.map((i) => (i[valueKey] as num?)?.toDouble() ?? 0).fold<double>(0, (a, b) => a > b ? a : b);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(title, style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: AppSpacing.sm),
        for (var i = 0; i < items.length && i < 6; i++)
          _ComparisonRow(
            rank: i + 1,
            name: items[i][nameKey]?.toString() ?? '—',
            value: items[i][valueKey]?.toString() ?? '—',
            progress: maxVal > 0 ? ((items[i][valueKey] as num? ?? 0) / maxVal).clamp(0.0, 1.0) : 0,
            onTap: onItemTap == null ? null : () => onItemTap!(items[i]),
          ),
      ],
    );
  }
}

class _ComparisonRow extends StatelessWidget {
  const _ComparisonRow({
    required this.rank,
    required this.name,
    required this.value,
    required this.progress,
    this.onTap,
  });

  final int rank;
  final String name;
  final String value;
  final double progress;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = rank <= 3 ? AppColors.success : scheme.primary;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
          child: Row(
            children: [
              CircleAvatar(
                radius: 14,
                backgroundColor: color.withValues(alpha: 0.15),
                child: Text('$rank', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: color)),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(child: Text(name, style: Theme.of(context).textTheme.bodyMedium)),
                        Text(value, style: Theme.of(context).textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700)),
                      ],
                    ),
                    const SizedBox(height: 4),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(value: progress, minHeight: 5, color: color, backgroundColor: scheme.surfaceContainerHighest),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
