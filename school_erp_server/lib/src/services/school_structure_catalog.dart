import 'package:school_erp_server/src/models/school_class_level.dart';
import 'package:school_erp_server/src/models/school_structure.dart';
import 'package:school_erp_server/src/models/school_structure_type.dart';

/// Master catalog for class generation, modules, roles, and workflows.
/// Per-school values are persisted during onboarding — not read directly by tenant UI.
abstract final class SchoolStructureCatalog {
  static const moduleDefinitions = <String, String>{
    'admissions': 'Admissions',
    'attendance': 'Attendance',
    'parent_portal': 'Parent portal',
    'fees': 'Fees',
    'health': 'Health',
    'exams': 'Exams',
    'academic_reports': 'Academic reports',
    'discipline': 'Discipline',
    'teacher_management': 'Teacher management',
    'subject_teachers': 'Subject teachers',
    'academic_master': 'Academic master',
    'boarding': 'Boarding / hostel',
    'security': 'Security',
    'transport': 'Transport',
    'library': 'Library',
    'subject_combinations': 'A-Level subject combinations',
    'advanced_reporting': 'Advanced reporting',
  };

  static const roleDefinitions = <String, String>{
    'superAdmin': 'System owner',
    'administration': 'Administration',
    'headmaster': 'Headmaster',
    'schoolDirector': 'School director',
    'academicMaster': 'Academic master',
    'academicStaff': 'Academic staff',
    'teacher': 'Teacher',
    'classTeacher': 'Class teacher',
    'subjectTeacher': 'Subject teacher',
    'accountsStaff': 'Accounts staff',
    'cashier': 'Cashier',
    'procurementAccountant': 'Procurement accountant',
    'chiefAccountant': 'Chief accountant',
    'hrStaff': 'HR officer',
    'parent': 'Parent / guardian',
    'headBoarding': 'Head matron/patron',
    'boardingGuardian': 'Matron / patron',
    'headSecurity': 'Head of security',
    'securityGuard': 'Security guard',
    'securityOfficer': 'Security officer',
    'headDriver': 'Head driver',
    'driver': 'Driver',
    'schoolDoctor': 'School doctor',
    'schoolNurse': 'School nurse',
    'healthOfficer': 'Health officer',
    'disciplineOfficer': 'Discipline officer',
    'schoolSecretary': 'School secretary',
    'printingOfficer': 'Printing officer',
    'headChef': 'Head chef',
    'kitchenStaff': 'Kitchen staff',
  };

  static List<String> classesForBand(AcademicBand band) => switch (band) {
        AcademicBand.prePrimary => ['Baby Class', 'Middle Class', 'Pre-Unit'],
        AcademicBand.primary => [
          'Standard I',
          'Standard II',
          'Standard III',
          'Standard IV',
          'Standard V',
          'Standard VI',
          'Standard VII',
        ],
        AcademicBand.secondaryOLevel => ['Form I', 'Form II', 'Form III', 'Form IV'],
        AcademicBand.aLevel => ['Form V', 'Form VI'],
      };

  /// Generates academic level records for a school (used during setup).
  static List<SchoolClassLevel> generateAcademicLevels({
    required String schoolId,
    required SchoolStructureType structureType,
  }) {
    return generateAcademicLevelsFromStructure(
      schoolId: schoolId,
      structure: SchoolStructure.fromType(
        id: 'gen',
        schoolId: schoolId,
        type: structureType,
        createdAt: DateTime.now().toUtc().toIso8601String(),
      ),
    );
  }

  /// Generates levels from [SchoolStructure] academic band flags (no UI hardcoding).
  static List<SchoolClassLevel> generateAcademicLevelsFromStructure({
    required String schoolId,
    required SchoolStructure structure,
  }) {
    final bands = <AcademicBand>[];
    if (structure.prePrimaryEnabled) bands.add(AcademicBand.prePrimary);
    if (structure.primaryEnabled) bands.add(AcademicBand.primary);
    if (structure.secondaryEnabled) bands.add(AcademicBand.secondaryOLevel);
    if (structure.aLevelEnabled) bands.add(AcademicBand.aLevel);

    final levels = <SchoolClassLevel>[];
    var order = 0;
    for (final band in bands) {
      for (final className in classesForBand(band)) {
        levels.add(
          SchoolClassLevel(
            id: '$schoolId-cls-${order + 1}',
            schoolId: schoolId,
            academicBand: band.code,
            className: className,
            sortOrder: order++,
            isActive: true,
          ),
        );
      }
    }
    return levels;
  }

  static List<String> enabledLevelNames(SchoolStructure structure) {
    return generateAcademicLevelsFromStructure(schoolId: structure.schoolId, structure: structure)
        .map((l) => l.className)
        .toList();
  }

  static List<String> baseModulesFor(SchoolStructureType type) {
    final modules = <String>{
      'admissions',
      'attendance',
      'parent_portal',
      'fees',
    };

    if (type.hasPrimaryOrAbove) {
      modules.addAll(['exams', 'academic_reports', 'teacher_management']);
    }

    if (type.hasSecondaryOrAbove) {
      modules.addAll(['subject_teachers', 'academic_master']);
    }

    if (type.hasALevel) {
      modules.addAll(['subject_combinations', 'advanced_reporting']);
    }

    return moduleDefinitions.keys.where(modules.contains).toList();
  }

  static List<String> modulesForStructure(SchoolStructure structure) {
    final modules = <String>{
      'admissions',
      'attendance',
      'parent_portal',
      'fees',
    };

    if (structure.primaryEnabled || structure.secondaryEnabled || structure.aLevelEnabled) {
      modules.addAll(['exams', 'academic_reports', 'teacher_management']);
    }
    if (structure.secondaryEnabled || structure.aLevelEnabled) {
      modules.addAll(['subject_teachers', 'academic_master']);
    }
    if (structure.aLevelEnabled) {
      modules.addAll(['subject_combinations', 'advanced_reporting']);
    }

    if (structure.healthEnabled) modules.add('health');
    if (structure.disciplineEnabled) modules.add('discipline');
    if (structure.boardingEnabled) modules.add('boarding');
    if (structure.transportEnabled) modules.add('transport');
    if (structure.securityEnabled) modules.add('security');
    if (structure.libraryEnabled) modules.add('library');

    return moduleDefinitions.keys.where(modules.contains).toList();
  }

  static Map<String, bool> roleVisibilityFor({
    required SchoolStructureType type,
    required SchoolStructure structure,
    required Set<String> enabledModules,
  }) {
    final visible = <String, bool>{};

    for (final code in roleDefinitions.keys) {
      visible[code] = switch (code) {
        'superAdmin' || 'administration' || 'headmaster' || 'schoolDirector' ||
        'parent' ||
        'schoolSecretary' ||
        'accountsStaff' ||
        'cashier' ||
        'procurementAccountant' ||
        'chiefAccountant' ||
        'hrStaff' ||
        'printingOfficer' =>
          true,
        'academicMaster' || 'academicStaff' => structure.hasSecondaryOrAbove,
        'teacher' || 'classTeacher' =>
          structure.prePrimaryEnabled ||
              structure.primaryEnabled ||
              structure.secondaryEnabled ||
              structure.aLevelEnabled,
        'subjectTeacher' =>
            structure.hasSecondaryOrAbove && enabledModules.contains('subject_teachers'),
        'headBoarding' || 'boardingGuardian' =>
          structure.boardingEnabled && enabledModules.contains('boarding'),
        'headSecurity' || 'securityGuard' || 'securityOfficer' =>
          structure.securityEnabled && enabledModules.contains('security'),
        'headDriver' || 'driver' =>
          structure.transportEnabled && enabledModules.contains('transport'),
        'schoolDoctor' || 'schoolNurse' || 'healthOfficer' =>
          structure.healthEnabled && enabledModules.contains('health'),
        'disciplineOfficer' =>
          structure.disciplineEnabled && enabledModules.contains('discipline'),
        'headChef' || 'kitchenStaff' =>
          structure.boardingEnabled && enabledModules.contains('boarding'),
        _ => false,
      };
    }

    return visible;
  }

  static List<SchoolWorkflowTemplate> workflowsFor({
    required SchoolStructureType type,
    required SchoolStructure structure,
    required Set<String> enabledModules,
  }) {
    final secondaryPlus = structure.hasSecondaryOrAbove;
    final boarding = structure.boardingEnabled && enabledModules.contains('boarding');
    final health = structure.healthEnabled && enabledModules.contains('health');

    List<String> leaveDay(bool medical) {
      final stages = <String>['parentRequest', 'classTeacherReview'];
      if (medical && health) {
        stages.add('healthReview');
      } else if (secondaryPlus) {
        stages.add('academicMasterReview');
      }
      stages.add('headmasterApproval');
      stages.add('completed');
      return stages;
    }

    List<String> leaveBoarding(bool medical) {
      final stages = <String>['parentRequest', 'classTeacherReview'];
      if (medical && health) {
        stages.add('healthReview');
      } else if (secondaryPlus) {
        stages.add('academicMasterReview');
      }
      if (boarding) stages.add('boardingGuardianReview');
      stages.add('headmasterApproval');
      if (boarding && structure.securityEnabled) stages.add('securityClearance');
      stages.add('completed');
      return stages;
    }

    return [
      SchoolWorkflowTemplate('leaveDayScholar', leaveDay(false)),
      SchoolWorkflowTemplate('leaveDayScholarMedical', leaveDay(true)),
      if (boarding) ...[
        SchoolWorkflowTemplate('leaveBoarding', leaveBoarding(false)),
        SchoolWorkflowTemplate('leaveBoardingMedical', leaveBoarding(true)),
      ],
      SchoolWorkflowTemplate('dayScholar', leaveDay(false)),
      if (boarding) SchoolWorkflowTemplate('boarding', [
        'parentRequest',
        'classTeacherReview',
        'boardingGuardianReview',
        'administrationApproval',
        if (structure.securityEnabled) 'securityClearance',
        'completed',
      ]),
      if (health)
        SchoolWorkflowTemplate('medical', [
          'parentRequest',
          'classTeacherReview',
          'healthReview',
          'headmasterApproval',
          if (boarding && structure.securityEnabled) 'securityClearance',
          'completed',
        ]),
    ];
  }

  /// Labels for dashboard display of enabled optional modules.
  static List<String> enabledModuleLabels(SchoolStructure structure, Set<String> moduleCodes) {
    return moduleCodes
        .where((code) => moduleDefinitions.containsKey(code))
        .map((code) => moduleDefinitions[code]!)
        .toList();
  }
}

class SchoolWorkflowTemplate {
  const SchoolWorkflowTemplate(this.workflowType, this.stages);

  final String workflowType;
  final List<String> stages;

  Map<String, dynamic> toJson() => {'workflowType': workflowType, 'stages': stages};
}
