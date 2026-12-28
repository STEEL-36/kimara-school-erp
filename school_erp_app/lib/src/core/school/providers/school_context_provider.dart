import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/core/school/data/school_context_repository.dart';
import 'package:school_erp_app/src/core/school/domain/school.dart';
import 'package:school_erp_app/src/core/school/domain/school_branding.dart';
import 'package:school_erp_app/src/core/school/domain/school_context.dart';
import 'package:school_erp_app/src/core/school/domain/school_structure.dart';
import 'package:school_erp_app/src/features/authentication/providers/auth_provider.dart';
import 'package:school_erp_app/src/features/school_director/providers/selected_school_provider.dart';
import 'package:school_erp_app/src/features/system_owner/providers/system_owner_provider.dart';

/// Active institution id (alias for selected school).
final currentSchoolIdProvider = Provider<String>((ref) => ref.watch(selectedSchoolIdProvider));

SchoolContext _fallbackSchoolContext(String schoolId) {
  return SchoolContext(
    school: School(id: schoolId, code: schoolId, name: ''),
  );
}

final schoolContextProvider = FutureProvider<SchoolContext>((ref) async {
  final session = ref.watch(authSessionProvider);
  final schoolId = ref.watch(currentSchoolIdProvider);
  if (session == null || session.accessToken.isEmpty || schoolId.isEmpty) {
    return _fallbackSchoolContext(schoolId.isEmpty ? 'platform' : schoolId);
  }
  try {
    return await ref
        .watch(schoolContextRepositoryProvider)
        .fetchContext(schoolId: schoolId)
        .timeout(const Duration(seconds: 10));
  } catch (_) {
    return _fallbackSchoolContext(schoolId);
  }
});

final currentSchoolProvider = Provider<School?>((ref) {
  final ctx = ref.watch(schoolContextProvider);
  return ctx.maybeWhen(
    data: (c) => c.school,
    orElse: () {
      final runtime = ref.watch(schoolRuntimeConfigProvider);
      return runtime.maybeWhen(
        data: (data) {
          final school = data['school'] as Map<String, dynamic>?;
          if (school == null) return null;
          return School.fromJson(school);
        },
        orElse: () => null,
      );
    },
  );
});

final currentSchoolBrandingProvider = Provider<SchoolBranding?>((ref) {
  final ctx = ref.watch(schoolContextProvider);
  return ctx.maybeWhen(
    data: (c) => c.branding,
    orElse: () {
      final runtime = ref.watch(schoolRuntimeConfigProvider);
      return runtime.maybeWhen(
        data: (data) {
          final raw = data['branding'] as Map<String, dynamic>?;
          if (raw != null) return SchoolBranding.fromJson(raw);
          final wl = data['whiteLabel'] as Map<String, dynamic>?;
          final fromWl = wl?['branding'] as Map<String, dynamic>?;
          if (fromWl != null) return SchoolBranding.fromJson(fromWl);
          return null;
        },
        orElse: () => null,
      );
    },
  );
});

final currentSchoolStructureProvider = Provider<SchoolStructure?>((ref) {
  final ctx = ref.watch(schoolContextProvider);
  return ctx.maybeWhen(
    data: (c) => c.structure,
    orElse: () {
      final runtime = ref.watch(schoolRuntimeConfigProvider);
      return runtime.maybeWhen(
        data: (data) {
          final raw = data['structure'] as Map<String, dynamic>?;
          if (raw != null) return SchoolStructure.fromJson(raw);
          return null;
        },
        orElse: () => null,
      );
    },
  );
});

final enabledAcademicLevelsProvider = Provider<List<AcademicLevel>>((ref) {
  final ctx = ref.watch(schoolContextProvider);
  return ctx.maybeWhen(
    data: (c) => c.academicLevels,
    orElse: () {
      final levels = ref.watch(academicLevelsProvider);
      return levels;
    },
  );
});

final enabledAcademicLevelNamesProvider = Provider<List<String>>((ref) {
  final levels = ref.watch(enabledAcademicLevelsProvider);
  if (levels.isNotEmpty) return levels.map((l) => l.className).toList();
  return ref.watch(allAcademicLevelNamesProvider);
});

/// All configured class names (unfiltered) — institution setup only.
final allAcademicLevelNamesProvider = Provider<List<String>>((ref) {
  final levels = ref.watch(enabledAcademicLevelsProvider);
  if (levels.isNotEmpty) return levels.map((l) => l.className).toList();
  return ref.watch(schoolClassNamesProvider);
});

final schoolEnabledModuleCodesProvider = Provider<Set<String>>((ref) {
  final ctx = ref.watch(schoolContextProvider);
  final fromCtx = ctx.maybeWhen(
    data: (c) => c.enabledModules.toSet(),
    orElse: () => null,
  );
  if (fromCtx != null && fromCtx.isNotEmpty) return fromCtx;
  return ref.watch(enabledModuleCodesProvider);
});

final visibleSchoolRoleCodesProvider = Provider<Set<String>>((ref) {
  final ctx = ref.watch(schoolContextProvider);
  final fromCtx = ctx.maybeWhen(
    data: (c) => c.visibleRoles.toSet(),
    orElse: () => null,
  );
  if (fromCtx != null && fromCtx.isNotEmpty) return fromCtx;
  return ref.watch(visibleRoleCodesProvider);
});
