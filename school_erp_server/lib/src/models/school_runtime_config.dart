import 'package:school_erp_server/src/models/school_class_level.dart';
import 'package:school_erp_server/src/models/school_config.dart';
import 'package:school_erp_server/src/models/school_structure.dart';
import 'package:school_erp_server/src/models/white_label_configuration.dart';

class SchoolModuleActivation {
  const SchoolModuleActivation({
    required this.moduleCode,
    required this.moduleName,
    required this.enabled,
  });

  final String moduleCode;
  final String moduleName;
  final bool enabled;

  Map<String, dynamic> toJson() => {
        'moduleCode': moduleCode,
        'moduleName': moduleName,
        'enabled': enabled,
      };
}

class SchoolRoleVisibilityEntry {
  const SchoolRoleVisibilityEntry({
    required this.roleCode,
    required this.roleName,
    required this.visible,
  });

  final String roleCode;
  final String roleName;
  final bool visible;

  Map<String, dynamic> toJson() => {
        'roleCode': roleCode,
        'roleName': roleName,
        'visible': visible,
      };
}

class SchoolWorkflowDefinition {
  const SchoolWorkflowDefinition({
    required this.workflowType,
    required this.stages,
  });

  final String workflowType;
  final List<String> stages;

  Map<String, dynamic> toJson() => {
        'workflowType': workflowType,
        'stages': stages,
      };
}

class SchoolRuntimeConfig {
  const SchoolRuntimeConfig({
    required this.school,
    this.structure,
    this.whiteLabel,
    required this.classes,
    required this.modules,
    required this.roles,
    required this.workflows,
  });

  final SchoolConfig school;
  final SchoolStructure? structure;
  final WhiteLabelConfiguration? whiteLabel;
  final List<SchoolClassLevel> classes;
  final List<SchoolModuleActivation> modules;
  final List<SchoolRoleVisibilityEntry> roles;
  final List<SchoolWorkflowDefinition> workflows;

  Map<String, dynamic> toJson() => {
        'school': school.toJson(),
        if (structure != null) 'structure': structure!.toJson(),
        if (whiteLabel != null) 'whiteLabel': whiteLabel!.toJson(),
        if (whiteLabel?.branding != null) 'branding': whiteLabel!.branding!.toJson(),
        'classes': classes.map((e) => e.toJson()).toList(),
        'modules': modules.map((e) => e.toJson()).toList(),
        'roles': roles.map((e) => e.toJson()).toList(),
        'workflows': workflows.map((e) => e.toJson()).toList(),
      };
}
