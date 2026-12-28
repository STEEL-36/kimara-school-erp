import 'package:school_erp_server/src/models/school.dart';
import 'package:school_erp_server/src/models/school_context.dart';
import 'package:school_erp_server/src/repositories/school_config_repository.dart';
import 'package:school_erp_server/src/services/school_structure_catalog.dart';

/// Loads aggregated school context for multi-tenant UI and APIs.
class SchoolContextService {
  SchoolContextService(this._repository);

  final SchoolConfigRepository _repository;

  Future<SchoolContext> getContext(String schoolId) async {
    final config = await _repository.getSchool(schoolId);
    if (config == null) throw StateError('School not found');

    final structure = await _repository.getSchoolStructure(schoolId);
    final branding = await _repository.getBranding(schoolId);
    final classes = await _repository.listClasses(schoolId);
    final modules = await _repository.listModules(schoolId);
    final roles = await _repository.listRoleVisibility(schoolId);

    final enabledModules = modules.where((m) => m.enabled).map((m) => m.moduleCode).toList();
    final visibleRoles = roles.where((r) => r.visible).map((r) => r.roleCode).toList();

    return SchoolContext(
      school: School.fromConfig(config),
      branding: branding,
      structure: structure,
      academicLevels: classes.map((c) => c.toJson()).toList(),
      enabledModules: enabledModules,
      visibleRoles: visibleRoles,
    );
  }

  Future<Map<String, dynamic>?> getSchoolStructure(String schoolId) async {
    final structure = await _repository.getSchoolStructure(schoolId);
    return structure?.toJson();
  }

  Future<List<Map<String, dynamic>>> getEnabledLevels(String schoolId) async {
    final structure = await _repository.getSchoolStructure(schoolId);
    if (structure == null) return [];
    final classes = await _repository.listClasses(schoolId);
    if (classes.isNotEmpty) {
      return classes.map((c) => c.toJson()).toList();
    }
    return SchoolStructureCatalog.generateAcademicLevelsFromStructure(
      schoolId: schoolId,
      structure: structure,
    ).map((c) => c.toJson()).toList();
  }

  Future<List<String>> getEnabledModules(String schoolId) async {
    final structure = await _repository.getSchoolStructure(schoolId);
    if (structure == null) return [];
    final persisted = await _repository.listModules(schoolId);
    if (persisted.isNotEmpty) {
      return persisted.where((m) => m.enabled).map((m) => m.moduleCode).toList();
    }
    return SchoolStructureCatalog.modulesForStructure(structure);
  }
}
