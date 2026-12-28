import 'package:school_erp_server/src/models/school_class_level.dart';
import 'package:school_erp_server/src/models/school_config.dart';
import 'package:school_erp_server/src/models/school_onboard_result.dart';
import 'package:school_erp_server/src/models/school_runtime_config.dart';
import 'package:school_erp_server/src/services/school_admin_provisioning_service.dart';
import 'package:school_erp_server/src/models/school_structure.dart';
import 'package:school_erp_server/src/models/school_structure_type.dart';
import 'package:school_erp_server/src/repositories/school_config_repository.dart';
import 'package:school_erp_server/src/services/school_structure_catalog.dart';
import 'package:school_erp_server/src/services/white_label_service.dart';
import 'package:school_erp_server/src/workflows/workflow_engine.dart';
import 'package:school_erp_server/src/workflows/workflow_stage.dart';

class SchoolSetupService {
  SchoolSetupService(this._repository, {SchoolAdminProvisioningService? schoolAdminProvisioning})
      : _schoolAdminProvisioning = schoolAdminProvisioning;

  final SchoolConfigRepository _repository;
  final SchoolAdminProvisioningService? _schoolAdminProvisioning;

  List<Map<String, dynamic>> listStructureTypes() {
    return SchoolStructureType.values
        .map(
          (type) => {
            'code': type.code,
            'label': type.label,
            'academicBands': type.academicBands.map((b) => {'code': b.code, 'label': b.label}).toList(),
            'previewClasses': previewClasses(type),
          },
        )
        .toList();
  }

  List<Map<String, dynamic>> previewClasses(SchoolStructureType type) {
    return SchoolStructureCatalog.generateAcademicLevels(
      schoolId: 'preview',
      structureType: type,
    ).map((l) => l.toJson()).toList();
  }

  Map<String, dynamic> previewSetup({
    required SchoolStructureType type,
    bool boardingEnabled = false,
    bool transportEnabled = false,
    bool healthEnabled = true,
    bool disciplineEnabled = true,
    bool libraryEnabled = false,
    bool securityEnabled = false,
  }) {
    final structure = SchoolStructure.fromType(
      id: 'preview',
      schoolId: 'preview',
      type: type,
      boardingEnabled: boardingEnabled,
      transportEnabled: transportEnabled,
      healthEnabled: healthEnabled,
      disciplineEnabled: disciplineEnabled,
      libraryEnabled: libraryEnabled,
      securityEnabled: securityEnabled,
      createdAt: DateTime.now().toUtc().toIso8601String(),
    );
    return _buildPreview(structure);
  }

  Map<String, dynamic> _buildPreview(SchoolStructure structure) {
    final moduleCodes = SchoolStructureCatalog.modulesForStructure(structure).toSet();
    final roleMap = SchoolStructureCatalog.roleVisibilityFor(
      type: structure.structureType,
      structure: structure,
      enabledModules: moduleCodes,
    );
    final workflows = SchoolStructureCatalog.workflowsFor(
      type: structure.structureType,
      structure: structure,
      enabledModules: moduleCodes,
    );

    return {
      'structureType': structure.structureType.code,
      'structureTypeLabel': structure.structureType.label,
      'boardingEnabled': structure.boardingEnabled,
      'transportEnabled': structure.transportEnabled,
      'healthEnabled': structure.healthEnabled,
      'disciplineEnabled': structure.disciplineEnabled,
      'libraryEnabled': structure.libraryEnabled,
      'securityEnabled': structure.securityEnabled,
      'prePrimaryEnabled': structure.prePrimaryEnabled,
      'primaryEnabled': structure.primaryEnabled,
      'secondaryEnabled': structure.secondaryEnabled,
      'aLevelEnabled': structure.aLevelEnabled,
      'classes': SchoolStructureCatalog.generateAcademicLevelsFromStructure(
        schoolId: structure.schoolId,
        structure: structure,
      ).map((l) => l.toJson()).toList(),
      'modules': moduleCodes
          .map(
            (code) => {
              'moduleCode': code,
              'moduleName': SchoolStructureCatalog.moduleDefinitions[code],
              'enabled': true,
            },
          )
          .toList(),
      'roles': roleMap.entries
          .map(
            (entry) => {
              'roleCode': entry.key,
              'roleName': SchoolStructureCatalog.roleDefinitions[entry.key],
              'visible': entry.value,
            },
          )
          .toList(),
      'workflows': workflows.map((w) => w.toJson()).toList(),
    };
  }

  Future<SchoolOnboardResult> onboardSchool(Map<String, dynamic> body) async {
    final name = (body['name'] as String? ?? '').trim();
    if (name.isEmpty) throw ArgumentError('School name is required');

    final structureType = SchoolStructureType.fromCode(body['structureType'] as String?);
    if (structureType == null) throw ArgumentError('Valid structureType is required');

    final provisioning = _schoolAdminProvisioning;
    final adminEmail = (body['adminEmail'] as String? ?? '').trim();
    final adminFullName = (body['adminFullName'] as String? ?? '').trim();
    if (provisioning != null && adminEmail.isNotEmpty) {
      if (adminFullName.isEmpty) {
        throw ArgumentError('School administrator full name is required');
      }
      await provisioning.validateForNewSchool(
        email: adminEmail,
        temporaryPassword: body['adminTemporaryPassword'] as String?,
      );
    }

    final now = DateTime.now().toUtc().toIso8601String();
    final id = (body['id'] as String?)?.trim().isNotEmpty == true
        ? body['id'] as String
        : 'sch-${DateTime.now().millisecondsSinceEpoch}';

    final code = (body['code'] as String? ?? id).trim();
    final school = SchoolConfig(
      id: id,
      code: code.isNotEmpty ? code : id,
      name: name,
      shortName: (body['shortName'] as String? ?? '').trim(),
      registrationNumber: (body['registrationNumber'] as String? ?? '').trim(),
      region: (body['region'] as String? ?? '').trim(),
      district: (body['district'] as String? ?? '').trim(),
      ward: (body['ward'] as String? ?? '').trim(),
      address: (body['address'] as String? ?? '').trim(),
      phone: (body['phone'] as String? ?? '').trim(),
      email: (body['email'] as String? ?? '').trim(),
      logoFileName: body['logoFileName'] as String?,
      structureType: structureType,
      isActive: body['isActive'] as bool? ?? true,
      createdAt: now,
      updatedAt: now,
    );

    final structure = SchoolStructure.fromType(
      id: 'ss-$id',
      schoolId: id,
      type: structureType,
      boardingEnabled: body['boardingEnabled'] as bool? ?? false,
      transportEnabled: body['transportEnabled'] as bool? ?? false,
      healthEnabled: body['healthEnabled'] as bool? ?? true,
      disciplineEnabled: body['disciplineEnabled'] as bool? ?? true,
      libraryEnabled: body['libraryEnabled'] as bool? ?? false,
      securityEnabled: body['securityEnabled'] as bool? ?? false,
      createdAt: now,
    ).copyWith(
      prePrimaryEnabled: body['prePrimaryEnabled'] as bool?,
      primaryEnabled: body['primaryEnabled'] as bool?,
      secondaryEnabled: body['secondaryEnabled'] as bool?,
      aLevelEnabled: body['aLevelEnabled'] as bool?,
      updatedAt: now,
    );

    await _repository.saveSchool(school);
    try {
      await _repository.saveSchoolStructure(structure);
      await _materializeStructure(school, structure);
      await WhiteLabelService(_repository).setupFromOnboarding(school.id, school, body);

      Map<String, dynamic>? schoolAdmin;
      if (provisioning != null && adminEmail.isNotEmpty) {
        schoolAdmin = await provisioning.provision(
          schoolId: id,
          email: adminEmail,
          fullName: adminFullName,
          temporaryPassword: body['adminTemporaryPassword'] as String?,
        );
      }

      final config = await SchoolRuntimeService(_repository).getRuntimeConfig(school.id);
      return SchoolOnboardResult(config: config, schoolAdmin: schoolAdmin);
    } catch (e) {
      await _repository.deleteSchoolOnboarding(id);
      rethrow;
    }
  }

  Future<SchoolStructure> createSchoolStructureOnly(Map<String, dynamic> body) async {
    final schoolId = body['schoolId'] as String? ?? '';
    if (schoolId.isEmpty) throw ArgumentError('schoolId is required');
    final school = await _requireSchool(schoolId);
    final structureType = SchoolStructureType.fromCode(body['structureType'] as String?) ?? school.structureType;
    final now = DateTime.now().toUtc().toIso8601String();
    final structure = SchoolStructure.fromType(
      id: body['id'] as String? ?? 'ss-$schoolId',
      schoolId: schoolId,
      type: structureType,
      boardingEnabled: body['boardingEnabled'] as bool? ?? false,
      transportEnabled: body['transportEnabled'] as bool? ?? false,
      healthEnabled: body['healthEnabled'] as bool? ?? true,
      disciplineEnabled: body['disciplineEnabled'] as bool? ?? true,
      libraryEnabled: body['libraryEnabled'] as bool? ?? false,
      securityEnabled: body['securityEnabled'] as bool? ?? false,
      createdAt: now,
    );
    await _repository.saveSchoolStructure(structure);
    await _materializeStructure(school, structure);
    return structure;
  }

  Future<SchoolStructure> updateSchoolStructure(String schoolId, Map<String, dynamic> body) async {
    final current = await _repository.getSchoolStructure(schoolId);
    if (current == null) throw StateError('School structure not found');

    final updated = current.copyWith(
      prePrimaryEnabled: body['prePrimaryEnabled'] as bool?,
      primaryEnabled: body['primaryEnabled'] as bool?,
      secondaryEnabled: body['secondaryEnabled'] as bool?,
      aLevelEnabled: body['aLevelEnabled'] as bool?,
      boardingEnabled: body['boardingEnabled'] as bool?,
      transportEnabled: body['transportEnabled'] as bool?,
      healthEnabled: body['healthEnabled'] as bool?,
      disciplineEnabled: body['disciplineEnabled'] as bool?,
      libraryEnabled: body['libraryEnabled'] as bool?,
      securityEnabled: body['securityEnabled'] as bool?,
      updatedAt: DateTime.now().toUtc().toIso8601String(),
    );
    await _repository.saveSchoolStructure(updated);

    final school = await _requireSchool(schoolId);
    await _materializeStructure(school, updated);
    await _refreshRolesAndWorkflows(school, updated);
    return updated;
  }

  Future<SchoolRuntimeConfig> updateSchool(String schoolId, Map<String, dynamic> body) async {
    final current = await _repository.getSchool(schoolId);
    if (current == null) throw StateError('School not found');

    final structureTypeRaw = body['structureType'] as String?;
    final structureChanged = structureTypeRaw != null &&
        SchoolStructureType.fromCode(structureTypeRaw) != current.structureType;

    if (structureChanged) {
      throw StateError(
        'Structure type cannot be changed after onboarding. Create a new school or contact platform support.',
      );
    }

    final updated = current.copyWith(
      name: body['name'] as String?,
      registrationNumber: body['registrationNumber'] as String?,
      region: body['region'] as String?,
      district: body['district'] as String?,
      ward: body['ward'] as String?,
      phone: body['phone'] as String?,
      email: body['email'] as String?,
      logoFileName: body['logoFileName'] as String?,
      isActive: body['isActive'] as bool?,
      updatedAt: DateTime.now().toUtc().toIso8601String(),
    );

    await _repository.saveSchool(updated);

    final newName = body['name'] as String?;
    if (newName != null && newName.trim().isNotEmpty && newName != current.name) {
      final branding = await _repository.getBranding(schoolId);
      if (branding != null) {
        final syncAppName = branding.appName.trim().isEmpty ||
            branding.appName == current.name ||
            branding.appName == 'Dello Institution' ||
            branding.appName == 'Dello School' ||
            branding.appName == 'Chalinze Modern Pre & Primary School' ||
            branding.appName == 'Chalinze Modern Secondary School' ||
            branding.appName.isEmpty;
        await _repository.saveBranding(
          branding.copyWith(
            schoolName: newName.trim(),
            appName: syncAppName ? newName.trim() : branding.appName,
            updatedAt: DateTime.now().toUtc().toIso8601String(),
          ),
        );
      }
    }

    return SchoolRuntimeService(_repository).getRuntimeConfig(schoolId);
  }

  Future<SchoolRuntimeConfig> setModuleEnabled({
    required String schoolId,
    required String moduleCode,
    required bool enabled,
  }) async {
    final modules = await _repository.listModules(schoolId);
    if (modules.isEmpty) throw StateError('School structure not initialized');
    final updated = modules
        .map(
          (m) => SchoolModuleActivation(
            moduleCode: m.moduleCode,
            moduleName: m.moduleName,
            enabled: m.moduleCode == moduleCode ? enabled : m.enabled,
          ),
        )
        .toList();
    await _repository.replaceModules(schoolId, updated);

    final school = await _requireSchool(schoolId);
    final structure = await _requireStructure(schoolId);
    await _refreshRolesAndWorkflows(school, structure);
    return SchoolRuntimeService(_repository).getRuntimeConfig(schoolId);
  }

  Future<void> _materializeStructure(SchoolConfig school, SchoolStructure structure) async {
    final classes = SchoolStructureCatalog.generateAcademicLevelsFromStructure(
      schoolId: school.id,
      structure: structure,
    );
    await _repository.replaceClasses(school.id, classes);
    await _refreshRolesAndWorkflows(school, structure);
  }

  Future<void> _refreshRolesAndWorkflows(SchoolConfig school, SchoolStructure structure) async {
    final moduleCodes = SchoolStructureCatalog.modulesForStructure(structure).toSet();
    final modules = moduleCodes
        .map(
          (code) => SchoolModuleActivation(
            moduleCode: code,
            moduleName: SchoolStructureCatalog.moduleDefinitions[code] ?? code,
            enabled: true,
          ),
        )
        .toList();
    await _repository.replaceModules(school.id, modules);

    final roleMap = SchoolStructureCatalog.roleVisibilityFor(
      type: school.structureType,
      structure: structure,
      enabledModules: moduleCodes,
    );
    await _repository.replaceRoleVisibility(
      school.id,
      roleMap.entries
          .map(
            (entry) => SchoolRoleVisibilityEntry(
              roleCode: entry.key,
              roleName: SchoolStructureCatalog.roleDefinitions[entry.key] ?? entry.key,
              visible: entry.value,
            ),
          )
          .toList(),
    );

    final workflowTemplates = SchoolStructureCatalog.workflowsFor(
      type: school.structureType,
      structure: structure,
      enabledModules: moduleCodes,
    );
    await _repository.replaceWorkflows(
      school.id,
      workflowTemplates
          .map((w) => SchoolWorkflowDefinition(workflowType: w.workflowType, stages: w.stages))
          .toList(),
    );
  }

  Future<SchoolConfig> _requireSchool(String id) async {
    final school = await _repository.getSchool(id);
    if (school == null) throw StateError('School not found');
    return school;
  }

  Future<SchoolStructure> _requireStructure(String schoolId) async {
    final structure = await _repository.getSchoolStructure(schoolId);
    if (structure == null) throw StateError('School structure not configured');
    return structure;
  }

  Future<List<SchoolConfig>> listSchools({bool? activeOnly}) => _repository.listSchools(activeOnly: activeOnly);

  Future<SchoolRuntimeConfig> setSchoolStatus(String schoolId, {required bool isActive}) {
    return updateSchool(schoolId, {'isActive': isActive});
  }

  Future<void> deleteSchool(String schoolId, {bool force = false}) async {
    final hasStudents = await _repository.schoolHasOperationalData(schoolId);
    if (hasStudents && !force) {
      throw StateError(
        'This school has students. Type the school name to permanently delete all data, or suspend it instead.',
      );
    }
    await _repository.deleteSchool(schoolId, cascade: force && hasStudents);
  }

  List<SchoolClassLevel> generateAcademicLevelsForType(SchoolStructureType type, {String schoolId = 'preview'}) {
    return SchoolStructureCatalog.generateAcademicLevels(schoolId: schoolId, structureType: type);
  }
}

class SchoolRuntimeService {
  SchoolRuntimeService(this._repository);

  final SchoolConfigRepository _repository;

  Future<SchoolRuntimeConfig> getRuntimeConfig(String schoolId) async {
    final school = await _repository.getSchool(schoolId);
    if (school == null) throw StateError('School not found');
    final structure = await _repository.getSchoolStructure(schoolId);
    final whiteLabel = await WhiteLabelService(_repository).getConfiguration(schoolId);
    return SchoolRuntimeConfig(
      school: school,
      structure: structure,
      whiteLabel: whiteLabel,
      classes: await _repository.listClasses(schoolId),
      modules: await _repository.listModules(schoolId),
      roles: await _repository.listRoleVisibility(schoolId),
      workflows: await _repository.listWorkflows(schoolId),
    );
  }

  Future<List<SchoolWorkflowDefinition>> workflowStages(String schoolId, String workflowType) async {
    final workflows = await _repository.listWorkflows(schoolId);
    return workflows.where((w) => w.workflowType == workflowType).toList();
  }

  Future<bool> isModuleEnabled(String schoolId, String moduleCode) async {
    final modules = await _repository.listModules(schoolId);
    return modules.any((m) => m.moduleCode == moduleCode && m.enabled);
  }

  Future<bool> isRoleVisible(String schoolId, String roleCode) async {
    final roles = await _repository.listRoleVisibility(schoolId);
    return roles.any((r) => r.roleCode == roleCode && r.visible);
  }

  Future<List<String>> classNames(String schoolId) async {
    final classes = await _repository.listClasses(schoolId);
    return classes.where((c) => c.isActive).map((c) => c.className).toList();
  }

  Future<List<WorkflowStage>> resolveWorkflowStages({
    required String schoolId,
    required WorkflowType workflowType,
  }) async {
    final configured = await _repository.listWorkflows(schoolId);
    final match = configured.where((w) => w.workflowType == workflowType.name).toList();
    if (match.isEmpty) {
      return WorkflowEngine().stagesForType(workflowType);
    }
    return WorkflowEngine.stagesFromCodes(match.first.stages);
  }
}
