import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:school_erp_app/src/theme/app_elevation.dart';
import 'package:school_erp_app/src/theme/app_motion.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';

/// Elevated enterprise panel with optional glass header band.
class PremiumSurface extends StatelessWidget {
  const PremiumSurface({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.glassHeader,
    this.onTap,
    this.interactive = false,
    this.expand = false,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final Widget? glassHeader;
  final VoidCallback? onTap;
  final bool interactive;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    Widget card = AnimatedContainer(
      duration: AppMotion.normal,
      curve: Curves.easeOutCubic,
      margin: margin,
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppElevation.hairline(context).color),
        boxShadow: AppElevation.card(context),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
        children: [
          if (glassHeader != null)
            ClipRRect(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                child: Container(
                  decoration: BoxDecoration(
                    color: scheme.surfaceContainerHighest.withValues(alpha: isDark ? 0.35 : 0.55),
                    border: Border(bottom: AppElevation.hairline(context)),
                  ),
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
                  child: glassHeader,
                ),
              ),
            ),
          if (expand)
            Expanded(
              child: Padding(
                padding: padding ?? AppSpacing.card,
                child: child,
              ),
            )
          else
            Padding(
              padding: padding ?? AppSpacing.card,
              child: child,
            ),
        ],
      ),
    );

    if (onTap != null || interactive) {
      card = Material(
        color: Colors.transparent,
        child: InkWell(onTap: onTap, borderRadius: BorderRadius.circular(16), child: card),
      );
    }

    if (expand) {
      card = SizedBox.expand(child: card);
    }

    return card;
  }
}
