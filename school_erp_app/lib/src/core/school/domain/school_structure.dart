/// Per-school academic bands and operational modules.
class SchoolStructure {
  const SchoolStructure({
    required this.schoolId,
    this.prePrimaryEnabled = false,
    this.primaryEnabled = false,
    this.secondaryEnabled = false,
    this.aLevelEnabled = false,
    this.boardingEnabled = false,
    this.transportEnabled = false,
    this.healthEnabled = true,
    this.disciplineEnabled = true,
    this.libraryEnabled = false,
    this.securityEnabled = false,
    this.structureType = '',
    this.structureTypeLabel = '',
  });

  final String schoolId;
  final bool prePrimaryEnabled;
  final bool primaryEnabled;
  final bool secondaryEnabled;
  final bool aLevelEnabled;
  final bool boardingEnabled;
  final bool transportEnabled;
  final bool healthEnabled;
  final bool disciplineEnabled;
  final bool libraryEnabled;
  final bool securityEnabled;
  final String structureType;
  final String structureTypeLabel;

  bool get hasSecondary => secondaryEnabled || aLevelEnabled;

  factory SchoolStructure.fromJson(Map<String, dynamic> json) => SchoolStructure(
        schoolId: json['schoolId'] as String? ?? '',
        prePrimaryEnabled: json['prePrimaryEnabled'] as bool? ?? false,
        primaryEnabled: json['primaryEnabled'] as bool? ?? false,
        secondaryEnabled: json['secondaryEnabled'] as bool? ?? false,
        aLevelEnabled: json['aLevelEnabled'] as bool? ?? false,
        boardingEnabled: json['boardingEnabled'] as bool? ?? false,
        transportEnabled: json['transportEnabled'] as bool? ?? false,
        healthEnabled: json['healthEnabled'] as bool? ?? true,
        disciplineEnabled: json['disciplineEnabled'] as bool? ?? true,
        libraryEnabled: json['libraryEnabled'] as bool? ?? false,
        securityEnabled: json['securityEnabled'] as bool? ?? false,
        structureType: json['structureType'] as String? ?? '',
        structureTypeLabel: json['structureTypeLabel'] as String? ?? '',
      );
}

class AcademicLevel {
  const AcademicLevel({required this.className, required this.academicBand, this.sortOrder = 0});

  final String className;
  final String academicBand;
  final int sortOrder;

  factory AcademicLevel.fromJson(Map<String, dynamic> json) => AcademicLevel(
        className: json['className'] as String? ?? '',
        academicBand: json['academicBand'] as String? ?? '',
        sortOrder: json['sortOrder'] as int? ?? 0,
      );
}
