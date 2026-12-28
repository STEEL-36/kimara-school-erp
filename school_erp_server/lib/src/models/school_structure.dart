import 'package:school_erp_server/src/models/school_structure_type.dart';

/// Per-school structure: academic bands + operational modules.
class SchoolStructure {
  const SchoolStructure({
    required this.id,
    required this.schoolId,
    required this.structureType,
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
    required this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String schoolId;
  final SchoolStructureType structureType;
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
  final String createdAt;
  final String? updatedAt;

  bool get hasSecondaryOrAbove => secondaryEnabled || aLevelEnabled;
  bool get hasPrimaryOrAbove => primaryEnabled || hasSecondaryOrAbove;

  /// Sync academic flags from legacy structure type preset.
  factory SchoolStructure.fromType({
    required String id,
    required String schoolId,
    required SchoolStructureType type,
    bool boardingEnabled = false,
    bool transportEnabled = false,
    bool healthEnabled = true,
    bool disciplineEnabled = true,
    bool libraryEnabled = false,
    bool securityEnabled = false,
    required String createdAt,
  }) {
    return SchoolStructure(
      id: id,
      schoolId: schoolId,
      structureType: type,
      prePrimaryEnabled: type.hasPrePrimary,
      primaryEnabled: type.hasPrimary,
      secondaryEnabled: type.hasSecondary,
      aLevelEnabled: type.hasALevel,
      boardingEnabled: boardingEnabled,
      transportEnabled: transportEnabled,
      healthEnabled: healthEnabled,
      disciplineEnabled: disciplineEnabled,
      libraryEnabled: libraryEnabled,
      securityEnabled: securityEnabled,
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'schoolId': schoolId,
        'structureType': structureType.code,
        'structureTypeLabel': structureType.label,
        'prePrimaryEnabled': prePrimaryEnabled,
        'primaryEnabled': primaryEnabled,
        'secondaryEnabled': secondaryEnabled,
        'aLevelEnabled': aLevelEnabled,
        'boardingEnabled': boardingEnabled,
        'transportEnabled': transportEnabled,
        'healthEnabled': healthEnabled,
        'disciplineEnabled': disciplineEnabled,
        'libraryEnabled': libraryEnabled,
        'securityEnabled': securityEnabled,
        'createdAt': createdAt,
        'updatedAt': updatedAt,
      };

  factory SchoolStructure.fromJson(Map<String, dynamic> json) {
    final type = SchoolStructureType.fromCode(json['structureType'] as String?) ??
        SchoolStructureType.primary;
    final hasExplicitFlags = json.containsKey('prePrimaryEnabled') ||
        json.containsKey('primaryEnabled');
    if (hasExplicitFlags) {
      return SchoolStructure(
        id: json['id'] as String? ?? '',
        schoolId: json['schoolId'] as String? ?? '',
        structureType: type,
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
        createdAt: json['createdAt'] as String? ?? DateTime.now().toUtc().toIso8601String(),
        updatedAt: json['updatedAt'] as String?,
      );
    }
    return SchoolStructure.fromType(
      id: json['id'] as String? ?? '',
      schoolId: json['schoolId'] as String? ?? '',
      type: type,
      boardingEnabled: json['boardingEnabled'] as bool? ?? false,
      transportEnabled: json['transportEnabled'] as bool? ?? false,
      healthEnabled: json['healthEnabled'] as bool? ?? true,
      disciplineEnabled: json['disciplineEnabled'] as bool? ?? true,
      libraryEnabled: json['libraryEnabled'] as bool? ?? false,
      securityEnabled: json['securityEnabled'] as bool? ?? false,
      createdAt: json['createdAt'] as String? ?? DateTime.now().toUtc().toIso8601String(),
    );
  }

  SchoolStructure copyWith({
    bool? prePrimaryEnabled,
    bool? primaryEnabled,
    bool? secondaryEnabled,
    bool? aLevelEnabled,
    bool? boardingEnabled,
    bool? transportEnabled,
    bool? healthEnabled,
    bool? disciplineEnabled,
    bool? libraryEnabled,
    bool? securityEnabled,
    String? updatedAt,
  }) {
    return SchoolStructure(
      id: id,
      schoolId: schoolId,
      structureType: structureType,
      prePrimaryEnabled: prePrimaryEnabled ?? this.prePrimaryEnabled,
      primaryEnabled: primaryEnabled ?? this.primaryEnabled,
      secondaryEnabled: secondaryEnabled ?? this.secondaryEnabled,
      aLevelEnabled: aLevelEnabled ?? this.aLevelEnabled,
      boardingEnabled: boardingEnabled ?? this.boardingEnabled,
      transportEnabled: transportEnabled ?? this.transportEnabled,
      healthEnabled: healthEnabled ?? this.healthEnabled,
      disciplineEnabled: disciplineEnabled ?? this.disciplineEnabled,
      libraryEnabled: libraryEnabled ?? this.libraryEnabled,
      securityEnabled: securityEnabled ?? this.securityEnabled,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
