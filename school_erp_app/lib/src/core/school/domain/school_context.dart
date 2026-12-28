import 'package:school_erp_app/src/core/school/domain/school.dart';
import 'package:school_erp_app/src/core/school/domain/school_branding.dart';
import 'package:school_erp_app/src/core/school/domain/school_structure.dart';

class SchoolContext {
  const SchoolContext({
    required this.school,
    this.branding,
    this.structure,
    this.academicLevels = const [],
    this.enabledModules = const [],
    this.visibleRoles = const [],
  });

  final School school;
  final SchoolBranding? branding;
  final SchoolStructure? structure;
  final List<AcademicLevel> academicLevels;
  final List<String> enabledModules;
  final List<String> visibleRoles;

  factory SchoolContext.fromJson(Map<String, dynamic> json) {
    final levelsRaw = json['academicLevels'] as List<dynamic>? ?? json['classes'] as List<dynamic>? ?? [];
    return SchoolContext(
      school: School.fromJson(Map<String, dynamic>.from(json['school'] as Map? ?? {})),
      branding: json['branding'] != null
          ? SchoolBranding.fromJson(Map<String, dynamic>.from(json['branding'] as Map))
          : null,
      structure: json['structure'] != null
          ? SchoolStructure.fromJson(Map<String, dynamic>.from(json['structure'] as Map))
          : null,
      academicLevels: levelsRaw
          .map((e) => AcademicLevel.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList(),
      enabledModules: (json['enabledModules'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
      visibleRoles: (json['visibleRoles'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
    );
  }
}
