import 'package:school_erp_server/src/models/school.dart';
import 'package:school_erp_server/src/models/school_branding.dart';
import 'package:school_erp_server/src/models/school_structure.dart';

/// Aggregated tenant context passed to the application layer.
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
  final List<Map<String, dynamic>> academicLevels;
  final List<String> enabledModules;
  final List<String> visibleRoles;

  Map<String, dynamic> toJson() => {
        'school': school.toJson(),
        if (branding != null) 'branding': branding!.toJson(),
        if (structure != null) 'structure': structure!.toJson(),
        'academicLevels': academicLevels,
        'enabledModules': enabledModules,
        'visibleRoles': visibleRoles,
      };
}
