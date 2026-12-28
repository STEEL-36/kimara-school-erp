import 'package:flutter/material.dart';
import 'package:school_erp_app/src/features/white_label/domain/school_branding.dart';
import 'package:school_erp_app/src/theme/app_theme.dart';
import 'package:school_erp_app/src/theme/sis_theme.dart';

Color? _parseHexColor(String? hex) {
  if (hex == null || hex.isEmpty) return null;
  var value = hex.replaceAll('#', '').trim();
  if (value.length == 6) value = 'FF$value';
  if (value.length != 8) return null;
  final parsed = int.tryParse(value, radix: 16);
  if (parsed == null) return null;
  return Color(parsed);
}

ThemeData buildBrandedTheme({
  required ThemeData base,
  SchoolBranding? branding,
  required Brightness brightness,
}) {
  final primary = _parseHexColor(branding?.primaryColor) ?? SisTheme.primary;
  final secondary = _parseHexColor(branding?.secondaryColor) ?? SisTheme.primaryDark;

  return base.copyWith(
    colorScheme: base.colorScheme.copyWith(
      primary: primary,
      onPrimary: _readableOnColor(primary),
      primaryContainer: primary.withValues(alpha: brightness == Brightness.dark ? 0.35 : 0.12),
      onPrimaryContainer: brightness == Brightness.dark ? Colors.white : secondary,
      secondary: secondary,
      onSecondary: _readableOnColor(secondary),
    ),
    appBarTheme: base.appBarTheme.copyWith(
      backgroundColor: primary,
      foregroundColor: _readableOnColor(primary),
    ),
    floatingActionButtonTheme: base.floatingActionButtonTheme.copyWith(
      backgroundColor: primary,
      foregroundColor: _readableOnColor(primary),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: primary,
        foregroundColor: _readableOnColor(primary),
      ).merge(base.filledButtonTheme.style),
    ),
  );
}

Color _readableOnColor(Color background) {
  return background.computeLuminance() > 0.55 ? const Color(0xFF0F172A) : Colors.white;
}

ThemeData brandedLightTheme(SchoolBranding? branding) =>
    buildBrandedTheme(base: AppTheme.lightTheme, branding: branding, brightness: Brightness.light);

ThemeData brandedDarkTheme(SchoolBranding? branding) =>
    buildBrandedTheme(base: AppTheme.darkTheme, branding: branding, brightness: Brightness.dark);
