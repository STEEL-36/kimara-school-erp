import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/core/auth/user_role.dart';
import 'package:school_erp_app/src/features/academics/domain/school_structure.dart';
import 'package:school_erp_app/src/features/authentication/providers/auth_provider.dart';
import 'package:school_erp_app/src/features/school_director/providers/selected_school_provider.dart';
import 'package:school_erp_app/src/features/system_owner/data/system_owner_repository.dart';

/// School detail for settings/control — system owner API or runtime config for school staff.
final schoolSettingsDetailProvider = FutureProvider.family<Map<String, dynamic>, String>(
  (ref, schoolId) async {
    if (ref.watch(authSessionProvider)?.roles.contains(UserRole.superAdmin) ?? false) {
      return ref.watch(systemOwnerRepositoryProvider).getSchool(schoolId);
    }
    return ref.watch(schoolRuntimeRepositoryProvider).getRuntimeConfig(schoolId: schoolId);
  },
);

void invalidateSchoolSettingsDetail(WidgetRef ref, String schoolId) {
  ref.invalidate(schoolSettingsDetailProvider(schoolId));
  ref.invalidate(systemOwnerSchoolProvider(schoolId));
  ref.invalidate(systemSchoolsProvider);
  ref.invalidate(schoolRuntimeConfigProvider);
}

final systemSchoolsProvider = FutureProvider<List<Map<String, dynamic>>>((ref) async {
  return ref.watch(systemOwnerRepositoryProvider).listSchools();
});

final systemOwnerSchoolsProvider = systemSchoolsProvider;

final systemOwnerPlatformAnalyticsProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  return ref.watch(systemOwnerRepositoryProvider).loadPlatformAnalytics();
});

final systemOwnerDashboardProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  final schools = await ref.watch(systemOwnerRepositoryProvider).listSchools();
  return {'schoolCount': schools.length, 'summary': 'Single institution — Lower & Secondary'};
});

final systemOwnerSchoolProvider = FutureProvider.family<Map<String, dynamic>, String>(
  (ref, schoolId) => ref.watch(systemOwnerRepositoryProvider).getSchool(schoolId),
);

final schoolAdministratorProvider = FutureProvider.family<Map<String, dynamic>?, String>((ref, schoolId) async {
  return ref.watch(systemOwnerRepositoryProvider).getSchoolAdministrator(schoolId);
});

final schoolRuntimeConfigProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  final session = ref.watch(authSessionProvider);
  if (session == null || session.accessToken.isEmpty) return {};
  final schoolId = ref.watch(selectedSchoolIdProvider);
  try {
    return await ref
        .watch(schoolRuntimeRepositoryProvider)
        .getRuntimeConfig(schoolId: schoolId)
        .timeout(const Duration(seconds: 10));
  } catch (_) {
    return {};
  }
});

final schoolStructureProvider = Provider<SchoolStructure?>((ref) {
  final config = ref.watch(schoolRuntimeConfigProvider);
  return config.maybeWhen(
    data: (data) {
      final raw = data['structure'] as Map<String, dynamic>?;
      if (raw != null) return SchoolStructure.fromJson(raw);
      final school = data['school'] as Map<String, dynamic>?;
      if (school == null) return null;
      return SchoolStructure(
        schoolId: school['id'] as String? ?? '',
        structureType: school['structureType'] as String? ?? '',
        structureTypeLabel: school['structureTypeLabel'] as String? ?? '',
      );
    },
    orElse: () => null,
  );
});

final academicLevelsProvider = Provider<List<AcademicLevel>>((ref) {
  final config = ref.watch(schoolRuntimeConfigProvider);
  return config.maybeWhen(
    data: (data) {
      return (data['classes'] as List<dynamic>? ?? [])
          .map((e) => AcademicLevel.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
    },
    orElse: () => const [],
  );
});

final enabledModuleCodesProvider = Provider<Set<String>>((ref) {
  final config = ref.watch(schoolRuntimeConfigProvider);
  return config.maybeWhen(
    data: (data) {
      return (data['modules'] as List<dynamic>? ?? [])
          .map((e) => Map<String, dynamic>.from(e as Map))
          .where((m) => m['enabled'] == true)
          .map((m) => m['moduleCode'] as String? ?? '')
          .where((c) => c.isNotEmpty)
          .toSet();
    },
    orElse: () => {},
  );
});

final visibleRoleCodesProvider = Provider<Set<String>>((ref) {
  final config = ref.watch(schoolRuntimeConfigProvider);
  return config.maybeWhen(
    data: (data) {
      return (data['roles'] as List<dynamic>? ?? [])
          .map((e) => Map<String, dynamic>.from(e as Map))
          .where((r) => r['visible'] == true)
          .map((r) => r['roleCode'] as String? ?? '')
          .where((c) => c.isNotEmpty)
          .toSet();
    },
    orElse: () => {},
  );
});

final schoolClassNamesProvider = Provider<List<String>>((ref) {
  final levels = ref.watch(academicLevelsProvider);
  if (levels.isNotEmpty) return levels.map((l) => l.className).toList();
  final config = ref.watch(schoolRuntimeConfigProvider);
  return config.maybeWhen(
    data: (data) {
      return (data['classes'] as List<dynamic>? ?? [])
          .map((e) => Map<String, dynamic>.from(e as Map))
          .map((c) => c['className'] as String? ?? '')
          .where((n) => n.isNotEmpty)
          .toList();
    },
    orElse: () => const [],
  );
});

bool isModuleEnabledForSchool(WidgetRef ref, String moduleCode) {
  final enabled = ref.watch(enabledModuleCodesProvider);
  if (enabled.isEmpty) return true;
  return enabled.contains(moduleCode);
}
