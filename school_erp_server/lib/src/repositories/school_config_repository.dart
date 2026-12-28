import 'package:school_erp_server/src/models/school_branding.dart';
import 'package:school_erp_server/src/models/school_class_level.dart';
import 'package:school_erp_server/src/models/school_config.dart';
import 'package:school_erp_server/src/models/school_deployment.dart';
import 'package:school_erp_server/src/models/school_domain.dart';
import 'package:school_erp_server/src/models/school_runtime_config.dart';
import 'package:school_erp_server/src/models/school_structure.dart';
import 'package:school_erp_server/src/models/school_theme.dart';

abstract class SchoolConfigRepository {
  Future<List<SchoolConfig>> listSchools({bool? activeOnly});
  Future<SchoolConfig?> getSchool(String id);
  Future<SchoolConfig> saveSchool(SchoolConfig school);
  Future<SchoolStructure?> getSchoolStructure(String schoolId);
  Future<SchoolStructure> saveSchoolStructure(SchoolStructure structure);
  Future<List<SchoolClassLevel>> listClasses(String schoolId);
  Future<void> replaceClasses(String schoolId, List<SchoolClassLevel> classes);
  Future<List<SchoolModuleActivation>> listModules(String schoolId);
  Future<void> replaceModules(String schoolId, List<SchoolModuleActivation> modules);
  Future<List<SchoolRoleVisibilityEntry>> listRoleVisibility(String schoolId);
  Future<void> replaceRoleVisibility(String schoolId, List<SchoolRoleVisibilityEntry> roles);
  Future<List<SchoolWorkflowDefinition>> listWorkflows(String schoolId);
  Future<void> replaceWorkflows(String schoolId, List<SchoolWorkflowDefinition> workflows);

  Future<SchoolBranding?> getBranding(String schoolId);
  Future<SchoolBranding> saveBranding(SchoolBranding branding);
  Future<SchoolTheme?> getTheme(String schoolId);
  Future<SchoolTheme> saveTheme(SchoolTheme theme);
  Future<List<SchoolDomain>> listDomains(String schoolId);
  Future<SchoolDomain?> findDomainByHostname(String hostname);
  Future<SchoolDomain> saveDomain(SchoolDomain domain);
  Future<void> replaceDomains(String schoolId, List<SchoolDomain> domains);
  Future<SchoolDeployment?> getDeployment(String schoolId);
  Future<SchoolDeployment> saveDeployment(SchoolDeployment deployment);
  Future<void> deleteSchoolOnboarding(String schoolId);
  Future<bool> schoolHasOperationalData(String schoolId);
  Future<void> deleteSchool(String schoolId, {bool cascade = false});
}

class InMemorySchoolConfigRepository implements SchoolConfigRepository {
  static final shared = InMemorySchoolConfigRepository._();
  InMemorySchoolConfigRepository._();

  /// Isolated instance for unit tests.
  factory InMemorySchoolConfigRepository.test() => InMemorySchoolConfigRepository._();

  final _schools = <String, SchoolConfig>{};
  final _structures = <String, SchoolStructure>{};
  final _classes = <String, List<SchoolClassLevel>>{};
  final _modules = <String, List<SchoolModuleActivation>>{};
  final _roles = <String, List<SchoolRoleVisibilityEntry>>{};
  final _workflows = <String, List<SchoolWorkflowDefinition>>{};
  final _branding = <String, SchoolBranding>{};
  final _themes = <String, SchoolTheme>{};
  final _domains = <String, List<SchoolDomain>>{};
  final _domainIndex = <String, String>{};
  final _deployments = <String, SchoolDeployment>{};

  @override
  Future<List<SchoolConfig>> listSchools({bool? activeOnly}) async {
    final items = _schools.values.toList()
      ..sort((a, b) => a.name.compareTo(b.name));
    if (activeOnly == true) return items.where((s) => s.isActive).toList();
    return items;
  }

  @override
  Future<SchoolConfig?> getSchool(String id) async => _schools[id];

  @override
  Future<SchoolConfig> saveSchool(SchoolConfig school) async {
    _schools[school.id] = school;
    return school;
  }

  @override
  Future<SchoolStructure?> getSchoolStructure(String schoolId) async => _structures[schoolId];

  @override
  Future<SchoolStructure> saveSchoolStructure(SchoolStructure structure) async {
    _structures[structure.schoolId] = structure;
    return structure;
  }

  @override
  Future<List<SchoolClassLevel>> listClasses(String schoolId) async =>
      List.unmodifiable(_classes[schoolId] ?? const []);

  @override
  Future<void> replaceClasses(String schoolId, List<SchoolClassLevel> classes) async {
    _classes[schoolId] = List.from(classes);
  }

  @override
  Future<List<SchoolModuleActivation>> listModules(String schoolId) async =>
      List.unmodifiable(_modules[schoolId] ?? const []);

  @override
  Future<void> replaceModules(String schoolId, List<SchoolModuleActivation> modules) async {
    _modules[schoolId] = List.from(modules);
  }

  @override
  Future<List<SchoolRoleVisibilityEntry>> listRoleVisibility(String schoolId) async =>
      List.unmodifiable(_roles[schoolId] ?? const []);

  @override
  Future<void> replaceRoleVisibility(String schoolId, List<SchoolRoleVisibilityEntry> roles) async {
    _roles[schoolId] = List.from(roles);
  }

  @override
  Future<List<SchoolWorkflowDefinition>> listWorkflows(String schoolId) async =>
      List.unmodifiable(_workflows[schoolId] ?? const []);

  @override
  Future<void> replaceWorkflows(String schoolId, List<SchoolWorkflowDefinition> workflows) async {
    _workflows[schoolId] = List.from(workflows);
  }

  @override
  Future<SchoolBranding?> getBranding(String schoolId) async => _branding[schoolId];

  @override
  Future<SchoolBranding> saveBranding(SchoolBranding branding) async {
    _branding[branding.schoolId] = branding;
    return branding;
  }

  @override
  Future<SchoolTheme?> getTheme(String schoolId) async => _themes[schoolId];

  @override
  Future<SchoolTheme> saveTheme(SchoolTheme theme) async {
    _themes[theme.schoolId] = theme;
    return theme;
  }

  @override
  Future<List<SchoolDomain>> listDomains(String schoolId) async =>
      List.unmodifiable(_domains[schoolId] ?? const []);

  @override
  Future<SchoolDomain?> findDomainByHostname(String hostname) async {
    final key = hostname.toLowerCase();
    final schoolId = _domainIndex[key];
    if (schoolId == null) return null;
    for (final domain in _domains[schoolId] ?? const <SchoolDomain>[]) {
      if (domain.hostname.toLowerCase() == key) return domain;
    }
    return null;
  }

  @override
  Future<SchoolDomain> saveDomain(SchoolDomain domain) async {
    final list = List<SchoolDomain>.from(_domains[domain.schoolId] ?? const []);
    final idx = list.indexWhere((d) => d.id == domain.id);
    if (idx >= 0) {
      list[idx] = domain;
    } else {
      list.add(domain);
    }
    _domains[domain.schoolId] = list;
    _domainIndex[domain.hostname.toLowerCase()] = domain.schoolId;
    return domain;
  }

  @override
  Future<void> replaceDomains(String schoolId, List<SchoolDomain> domains) async {
    for (final existing in _domains[schoolId] ?? const <SchoolDomain>[]) {
      _domainIndex.remove(existing.hostname.toLowerCase());
    }
    _domains[schoolId] = List.from(domains);
    for (final domain in domains) {
      _domainIndex[domain.hostname.toLowerCase()] = schoolId;
    }
  }

  @override
  Future<SchoolDeployment?> getDeployment(String schoolId) async => _deployments[schoolId];

  @override
  Future<SchoolDeployment> saveDeployment(SchoolDeployment deployment) async {
    _deployments[deployment.schoolId] = deployment;
    return deployment;
  }

  @override
  Future<void> deleteSchoolOnboarding(String schoolId) async {
    _schools.remove(schoolId);
    _structures.remove(schoolId);
    _classes.remove(schoolId);
    _modules.remove(schoolId);
    _roles.remove(schoolId);
    _workflows.remove(schoolId);
    _branding.remove(schoolId);
    _themes.remove(schoolId);
    _deployments.remove(schoolId);
    for (final domain in _domains[schoolId] ?? const <SchoolDomain>[]) {
      _domainIndex.remove(domain.hostname.toLowerCase());
    }
    _domains.remove(schoolId);
  }

  @override
  Future<bool> schoolHasOperationalData(String schoolId) async => false;

  @override
  Future<void> deleteSchool(String schoolId, {bool cascade = false}) async {
    await deleteSchoolOnboarding(schoolId);
  }
}
