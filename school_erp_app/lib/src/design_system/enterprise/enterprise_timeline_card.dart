import 'package:flutter/material.dart';
import 'package:school_erp_app/src/design_system/premium_surface.dart';
import 'package:school_erp_app/src/shared/widgets/erp_status_chip.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';

/// Mobile-friendly activity / workflow row card.
class EnterpriseTimelineCard extends StatelessWidget {
  const EnterpriseTimelineCard({
    super.key,
    required this.title,
    this.subtitle,
    this.status,
    this.trailing,
    this.leading,
    this.onTap,
  });

  final String title;
  final String? subtitle;
  final String? status;
  final Widget? trailing;
  final Widget? leading;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: onTap != null,
      label: '$title${subtitle != null ? ', $subtitle' : ''}${status != null ? ', $status' : ''}',
      child: PremiumSurface(
        interactive: onTap != null,
        onTap: onTap,
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            leading ?? const Icon(Icons.circle_outlined, size: 20),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
                  if (subtitle != null) ...[
                    const SizedBox(height: 4),
                    Text(subtitle!, style: Theme.of(context).textTheme.bodySmall),
                  ],
                ],
              ),
            ),
            if (status != null) ErpStatusChip(status: status!),
            if (trailing != null) ...[const SizedBox(width: 8), trailing!],
          ],
        ),
      ),
    );
  }
}
