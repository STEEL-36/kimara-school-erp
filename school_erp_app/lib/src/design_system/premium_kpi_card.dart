import 'package:flutter/material.dart';
import 'package:school_erp_app/src/theme/app_elevation.dart';
import 'package:school_erp_app/src/theme/app_motion.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';

/// Fintech-style KPI tile with trend and hover elevation.
class PremiumKpiCard extends StatefulWidget {
  const PremiumKpiCard({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    this.delta,
    this.deltaLabel,
    this.accentColor,
    this.onTap,
  });

  final String label;
  final String value;
  final IconData icon;
  final double? delta;
  final String? deltaLabel;
  final Color? accentColor;
  final VoidCallback? onTap;

  @override
  State<PremiumKpiCard> createState() => _PremiumKpiCardState();
}

class _PremiumKpiCardState extends State<PremiumKpiCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final accent = widget.accentColor ?? scheme.primary;

    final trendUp = (widget.delta ?? 0) >= 0;
    final trendColor = trendUp ? const Color(0xFF16A34A) : const Color(0xFFDC2626);

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: AppMotion.fast,
        curve: AppMotion.curve,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: scheme.surface,
          border: Border.all(
            color: _hovered ? accent.withValues(alpha: 0.3) : scheme.outlineVariant.withValues(alpha: 0.5),
          ),
          boxShadow: _hovered ? AppElevation.hover(context) : AppElevation.card(context),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: widget.onTap,
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: AppSpacing.card,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              accent.withValues(alpha: 0.18),
                              accent.withValues(alpha: 0.06),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: accent.withValues(alpha: 0.2)),
                        ),
                        child: Icon(widget.icon, color: accent, size: 20),
                      ),
                      const Spacer(),
                      if (widget.delta != null)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: trendColor.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                trendUp ? Icons.trending_up : Icons.trending_down,
                                size: 14,
                                color: trendColor,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '${widget.delta!.abs().toStringAsFixed(1)}%',
                                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                      color: trendColor,
                                      fontWeight: FontWeight.w700,
                                    ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),
          Text(
            widget.label.toUpperCase(),
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                  letterSpacing: 0.6,
                  fontWeight: FontWeight.w600,
                ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            widget.value,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.5,
                  color: scheme.onSurface,
                ),
          ),
          if (widget.deltaLabel != null) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              widget.deltaLabel!,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
            ),
          ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
