class BrandPalettePreset {
  const BrandPalettePreset({
    required this.id,
    required this.labelKey,
    required this.primary,
    required this.secondary,
  });

  final String id;
  final String labelKey;
  final String primary;
  final String secondary;
}

/// Curated school-friendly brand palettes (primary + accent pairs).
const brandPalettePresets = <BrandPalettePreset>[
  BrandPalettePreset(
    id: 'classic_blue',
    labelKey: 'brandPresetClassicBlue',
    primary: '#2563EB',
    secondary: '#1E40AF',
  ),
  BrandPalettePreset(
    id: 'academic_green',
    labelKey: 'brandPresetAcademicGreen',
    primary: '#059669',
    secondary: '#047857',
  ),
  BrandPalettePreset(
    id: 'royal_purple',
    labelKey: 'brandPresetRoyalPurple',
    primary: '#7C3AED',
    secondary: '#5B21B6',
  ),
  BrandPalettePreset(
    id: 'sunrise_orange',
    labelKey: 'brandPresetSunriseOrange',
    primary: '#EA580C',
    secondary: '#C2410C',
  ),
  BrandPalettePreset(
    id: 'ocean_teal',
    labelKey: 'brandPresetOceanTeal',
    primary: '#0D9488',
    secondary: '#0F766E',
  ),
  BrandPalettePreset(
    id: 'heritage_maroon',
    labelKey: 'brandPresetHeritageMaroon',
    primary: '#991B1B',
    secondary: '#7F1D1D',
  ),
  BrandPalettePreset(
    id: 'midnight_navy',
    labelKey: 'brandPresetMidnightNavy',
    primary: '#1E3A8A',
    secondary: '#1E293B',
  ),
  BrandPalettePreset(
    id: 'gold_accent',
    labelKey: 'brandPresetGoldAccent',
    primary: '#B45309',
    secondary: '#92400E',
  ),
];
