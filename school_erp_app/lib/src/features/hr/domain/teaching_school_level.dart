/// Tanzania school levels for teaching staff assignment.
enum TeachingSchoolLevel {
  prePrimary('PRE_PRIMARY', 'Pre-primary'),
  primary('PRIMARY', 'Primary'),
  secondary('SECONDARY', 'Secondary');

  const TeachingSchoolLevel(this.code, this.label);
  final String code;
  final String label;

  static TeachingSchoolLevel fromCode(String? raw) {
    final normalized = raw?.trim().toUpperCase().replaceAll('-', '_').replaceAll(' ', '_');
    for (final level in values) {
      if (level.code == normalized) return level;
    }
    if (normalized == 'PREPRIMARY' || normalized == 'NURSERY') return prePrimary;
    return secondary;
  }

  static String labelFor(String? code) => fromCode(code).label;
}

const teachingSchoolLevelCodes = [
  TeachingSchoolLevel.prePrimary,
  TeachingSchoolLevel.primary,
  TeachingSchoolLevel.secondary,
];
