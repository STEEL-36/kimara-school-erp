/// Tanzania school structure types configured by System Owner at onboarding.
enum SchoolStructureType {
  prePrimary('PRE_PRIMARY', 'Pre-Primary only'),
  primary('PRIMARY', 'Primary only'),
  secondaryOLevel('SECONDARY_O_LEVEL', 'Secondary (O-Level) only'),
  aLevel('A_LEVEL', 'A-Level only'),
  prePrimaryPrimary('PRE_PRIMARY_PRIMARY', 'Pre-Primary + Primary'),
  primarySecondary('PRIMARY_SECONDARY', 'Primary + Secondary'),
  secondaryALevel('SECONDARY_A_LEVEL', 'Secondary + A-Level'),
  prePrimaryToALevel('PRE_PRIMARY_TO_A_LEVEL', 'Pre-Primary through A-Level');

  const SchoolStructureType(this.code, this.label);

  final String code;
  final String label;

  static SchoolStructureType? fromCode(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    for (final value in SchoolStructureType.values) {
      if (value.code == raw.toUpperCase()) return value;
    }
    return null;
  }

  /// Academic bands included in this structure (used for class generation).
  List<AcademicBand> get academicBands => switch (this) {
        SchoolStructureType.prePrimary => [AcademicBand.prePrimary],
        SchoolStructureType.primary => [AcademicBand.primary],
        SchoolStructureType.secondaryOLevel => [AcademicBand.secondaryOLevel],
        SchoolStructureType.aLevel => [AcademicBand.aLevel],
        SchoolStructureType.prePrimaryPrimary => [AcademicBand.prePrimary, AcademicBand.primary],
        SchoolStructureType.primarySecondary => [AcademicBand.primary, AcademicBand.secondaryOLevel],
        SchoolStructureType.secondaryALevel => [AcademicBand.secondaryOLevel, AcademicBand.aLevel],
        SchoolStructureType.prePrimaryToALevel => AcademicBand.values,
      };

  bool get hasPrePrimary => academicBands.contains(AcademicBand.prePrimary);
  bool get hasPrimary => academicBands.contains(AcademicBand.primary);
  bool get hasSecondary => academicBands.contains(AcademicBand.secondaryOLevel);
  bool get hasALevel => academicBands.contains(AcademicBand.aLevel);
  bool get hasPrimaryOrAbove => hasPrimary || hasSecondary || hasALevel;
  bool get hasSecondaryOrAbove => hasSecondary || hasALevel;
}

enum AcademicBand {
  prePrimary('PRE_PRIMARY', 'Pre-Primary'),
  primary('PRIMARY', 'Primary'),
  secondaryOLevel('SECONDARY_O_LEVEL', 'Secondary (O-Level)'),
  aLevel('A_LEVEL', 'A-Level');

  const AcademicBand(this.code, this.label);

  final String code;
  final String label;
}
