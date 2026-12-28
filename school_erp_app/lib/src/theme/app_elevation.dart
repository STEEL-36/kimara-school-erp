import 'package:flutter/material.dart';

/// Subtle enterprise shadows (Stripe / Linear inspired).
abstract final class AppElevation {
  static List<BoxShadow> card(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return [
      BoxShadow(
        color: Colors.black.withValues(alpha: isDark ? 0.35 : 0.06),
        blurRadius: isDark ? 12 : 20,
        offset: const Offset(0, 4),
      ),
      BoxShadow(
        color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.03),
        blurRadius: isDark ? 4 : 8,
        offset: const Offset(0, 1),
      ),
    ];
  }

  static List<BoxShadow> hover(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return [
      BoxShadow(
        color: Colors.black.withValues(alpha: isDark ? 0.45 : 0.1),
        blurRadius: 28,
        offset: const Offset(0, 8),
      ),
    ];
  }

  static BorderSide hairline(BuildContext context) =>
      BorderSide(color: Theme.of(context).colorScheme.outlineVariant.withValues(alpha: 0.65));
}
