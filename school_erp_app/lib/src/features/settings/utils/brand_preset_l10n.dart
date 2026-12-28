import 'package:school_erp_app/l10n/app_localizations.dart';
import 'package:school_erp_app/src/features/settings/domain/brand_theme_presets.dart';

String brandPresetLabel(AppLocalizations l10n, String labelKey) => switch (labelKey) {
      'brandPresetClassicBlue' => l10n.brandPresetClassicBlue,
      'brandPresetAcademicGreen' => l10n.brandPresetAcademicGreen,
      'brandPresetRoyalPurple' => l10n.brandPresetRoyalPurple,
      'brandPresetSunriseOrange' => l10n.brandPresetSunriseOrange,
      'brandPresetOceanTeal' => l10n.brandPresetOceanTeal,
      'brandPresetHeritageMaroon' => l10n.brandPresetHeritageMaroon,
      'brandPresetMidnightNavy' => l10n.brandPresetMidnightNavy,
      'brandPresetGoldAccent' => l10n.brandPresetGoldAccent,
      _ => labelKey,
    };

String? activePresetId(String primary, String secondary) {
  final p = primary.toUpperCase();
  final s = secondary.toUpperCase();
  for (final preset in brandPalettePresets) {
    if (preset.primary == p && preset.secondary == s) return preset.id;
  }
  return null;
}
