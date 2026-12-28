import 'package:flutter/material.dart';
import 'package:school_erp_app/src/theme/sis_theme.dart';

/// Theme-aware colors — use instead of raw [SisTheme.heading] / [SisTheme.muted] in widgets.
extension SisAdaptiveColors on BuildContext {
  ColorScheme get _scheme => Theme.of(this).colorScheme;
  bool get isDarkMode => Theme.of(this).brightness == Brightness.dark;

  Color get sisTextPrimary => isDarkMode ? _scheme.onSurface : SisTheme.heading;

  Color get sisTextSecondary => isDarkMode ? _scheme.onSurfaceVariant : SisTheme.muted;

  Color get sisCanvas => isDarkMode ? _scheme.surfaceContainerLowest : SisTheme.canvas;

  Color get sisSurface => _scheme.surface;

  Color get sisBorder => _scheme.outlineVariant;

  Color get sisPrimary => _scheme.primary;

  Color get sisPrimaryContainer => _scheme.primaryContainer;

  Color get sisOnPrimaryContainer => _scheme.onPrimaryContainer;

  /// Subtle fill for chips, nav selection, icon buttons.
  Color get sisHighlightFill =>
      isDarkMode ? _scheme.primaryContainer.withValues(alpha: 0.45) : SisTheme.sidebarSelected;

  Color get sisHoverFill =>
      isDarkMode ? _scheme.surfaceContainerHigh : SisTheme.sidebarHover;

  Color get sisTopBarBackground => isDarkMode ? _scheme.surface : SisTheme.topBarBackground;

  Color get sisSidebarBackground => isDarkMode ? _scheme.surfaceContainerLow : SisTheme.sidebarBackground;

  Color get sisSidebarBorder => isDarkMode ? _scheme.outlineVariant : SisTheme.sidebarBorder;

  Color get sisSidebarText => isDarkMode ? _scheme.onSurfaceVariant : SisTheme.sidebarText;

  Color get sisSidebarTextActive => isDarkMode ? _scheme.onSurface : SisTheme.sidebarTextActive;

  Color get sisSidebarAccent => isDarkMode ? _scheme.primary : SisTheme.sidebarAccent;

  Color get sisTableHeaderBg =>
      isDarkMode ? _scheme.surfaceContainerHighest : SisTheme.primaryLight;

  Color get sisTableHeaderText =>
      isDarkMode ? _scheme.onSurface : SisTheme.primaryDark;

  List<BoxShadow> get sisCardShadow => isDarkMode
      ? [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.35),
            blurRadius: 12,
            offset: const Offset(0, 2),
          ),
        ]
      : SisTheme.cardShadow;
}
