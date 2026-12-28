import 'package:flutter/material.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/shared/utils/tanzanian_driving_license.dart';
import 'package:school_erp_app/src/theme/app_colors.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';

/// Read-only driving licence row with Tanzania format badge (list/detail views).
class ErpDrivingLicenseDisplay extends StatelessWidget {
  const ErpDrivingLicenseDisplay({
    super.key,
    required this.licenseNumber,
    this.label,
    this.showFormatHint = true,
  });

  final String? licenseNumber;
  final String? label;
  final bool showFormatHint;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final raw = licenseNumber?.trim() ?? '';
    final scheme = Theme.of(context).colorScheme;

    if (raw.isEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label == null ? l10n.hdDriverLicenseMissing : '$label: ${l10n.hdDriverLicenseMissing}',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.warning),
          ),
          if (showFormatHint) ...[
            const SizedBox(height: AppSpacing.xs),
            _formatHint(context, scheme),
          ],
        ],
      );
    }

    final normalized = TanzanianDrivingLicense.normalize(raw);
    final valid = TanzanianDrivingLicense.isValid(raw);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.badge_outlined, size: 18, color: scheme.primary),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(
                label == null ? normalized : '$label: $normalized',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
              ),
            ),
            Chip(
              visualDensity: VisualDensity.compact,
              label: Text(
                valid ? l10n.hdDriverLicenseFormatOk : l10n.hdDriverLicenseFormatBad,
                style: TextStyle(
                  fontSize: 11,
                  color: valid ? AppColors.success : scheme.onErrorContainer,
                ),
              ),
              backgroundColor: valid ? AppColors.success.withValues(alpha: 0.12) : scheme.errorContainer,
              side: BorderSide.none,
              padding: EdgeInsets.zero,
            ),
          ],
        ),
        if (showFormatHint) ...[
          const SizedBox(height: AppSpacing.xs),
          _formatHint(context, scheme, emphasize: !valid),
        ],
      ],
    );
  }

  Widget _formatHint(BuildContext context, ColorScheme scheme, {bool emphasize = false}) {
    return Text(
      context.l10n.drivingLicenseFormatHint,
      style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: emphasize ? scheme.error : scheme.onSurfaceVariant,
            fontWeight: emphasize ? FontWeight.w600 : FontWeight.normal,
          ),
    );
  }
}
