import 'package:flutter/material.dart';

export 'package:school_erp_app/src/theme/sis_adaptive_colors.dart';

/// Modern SIS design system — light default; use [SisAdaptiveColors] in widgets for dark mode.
abstract final class SisTheme {
  static const primary = Color(0xFF2563EB);
  static const primaryDark = Color(0xFF1D4ED8);
  static const primaryLight = Color(0xFFEFF6FF);
  static const primaryMuted = Color(0xFFDBEAFE);
  static const accent = Color(0xFF0891B2);
  static const success = Color(0xFF059669);
  static const warning = Color(0xFFD97706);
  static const danger = Color(0xFFDC2626);

  static const sidebarBackground = Color(0xFFFFFFFF);
  static const sidebarBorder = Color(0xFFE2E8F0);
  static const sidebarText = Color(0xFF64748B);
  static const sidebarTextActive = Color(0xFF0F172A);
  static const sidebarHover = Color(0xFFF1F5F5);
  static const sidebarSelected = Color(0xFFEFF6FF);
  static const sidebarAccent = Color(0xFF2563EB);

  static const topBarBackground = Color(0xFFFFFFFF);
  static const canvas = Color(0xFFF8FAFC);
  static const surface = Color(0xFFFFFFFF);
  static const border = Color(0xFFE2E8F0);
  static const muted = Color(0xFF64748B);
  static const heading = Color(0xFF0F172A);

  static const moduleColors = [
    Color(0xFF2563EB),
    Color(0xFF0891B2),
    Color(0xFF059669),
    Color(0xFF7C3AED),
    Color(0xFFEA580C),
    Color(0xFFDB2777),
    Color(0xFF4F46E5),
    Color(0xFF0D9488),
  ];

  static Color moduleColor(int index) => moduleColors[index % moduleColors.length];

  static BorderRadius get radiusSm => BorderRadius.circular(8);
  static BorderRadius get radiusMd => BorderRadius.circular(10);
  static BorderRadius get radiusLg => BorderRadius.circular(14);

  static List<BoxShadow> get cardShadow => [
        BoxShadow(
          color: const Color(0xFF0F172A).withValues(alpha: 0.04),
          blurRadius: 12,
          offset: const Offset(0, 2),
        ),
      ];

  static List<BoxShadow> get elevatedShadow => [
        BoxShadow(
          color: const Color(0xFF0F172A).withValues(alpha: 0.08),
          blurRadius: 24,
          offset: const Offset(0, 8),
        ),
      ];
}

abstract final class FedenaTheme {
  static const brandGreen = SisTheme.success;
  static const brandGreenDark = Color(0xFF047857);
  static const brandGreenLight = Color(0xFFD1FAE5);
  static Color moduleColor(int index) => SisTheme.moduleColor(index);
  static const moduleColors = SisTheme.moduleColors;
  static BoxDecoration headerDecoration(Brightness brightness) => BoxDecoration(
        color: brightness == Brightness.dark ? const Color(0xFF161A1F) : SisTheme.topBarBackground,
        border: Border(
          bottom: BorderSide(
            color: brightness == Brightness.dark ? const Color(0xFF3A4149) : SisTheme.border,
          ),
        ),
      );
}
