import 'package:flutter/material.dart';
import 'package:school_erp_app/src/shared/utils/country_flags.dart';

/// Vector flag + ISO symbol badge so country indicators render consistently without emojis.
class ErpCountrySymbol extends StatelessWidget {
  const ErpCountrySymbol({
    super.key,
    this.isoCode,
    this.isOther = false,
    this.compact = false,
  });

  final String? isoCode;
  final bool isOther;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final cleanIso = countryIsoSymbol(isoCode);
    final showGlobe = isOther || cleanIso == 'INTL';

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 6 : 8,
        vertical: compact ? 3 : 4,
      ),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            showGlobe ? Icons.public_rounded : Icons.outlined_flag_rounded,
            size: compact ? 14 : 16,
            color: scheme.primary,
          ),
          if (!showGlobe) ...[
            const SizedBox(width: 4),
            Text(
              cleanIso,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.4,
                    color: scheme.onSurface,
                  ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Vector country symbol + label row for pickers and dropdowns.
class ErpCountryFlagLabel extends StatelessWidget {
  const ErpCountryFlagLabel({
    super.key,
    this.isoCode,
    this.flagEmoji,
    required this.label,
    this.spacing = 8,
    this.compact = true,
  });

  final String? isoCode;
  final String? flagEmoji;
  final String label;
  final double spacing;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final resolvedIso = isoCode ?? flagEmoji;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ErpCountrySymbol(isoCode: resolvedIso, compact: compact),
        SizedBox(width: spacing),
        Flexible(child: Text(label, overflow: TextOverflow.ellipsis)),
      ],
    );
  }
}
