import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/core/config/deployment_config.dart';
import 'package:school_erp_app/src/core/school/providers/school_context_provider.dart';
import 'package:school_erp_app/src/features/authentication/data/auth_repository.dart';
import 'package:school_erp_app/src/features/authentication/providers/auth_provider.dart';
import 'package:school_erp_app/src/features/white_label/data/white_label_repository.dart';
import 'package:school_erp_app/src/features/white_label/providers/white_label_provider.dart';
import 'package:school_erp_app/src/services/network/dio_provider.dart';

/// Resolves display names for schools the signed-in user can access.
final accessibleSchoolNamesProvider = FutureProvider<Map<String, String>>((ref) async {
  final session = ref.watch(authSessionProvider);
  if (session == null) return const {};

  final ids = session.schoolIds.where((id) => id.isNotEmpty).toList();
  if (ids.isEmpty) return const {};

  final repo = ref.watch(whiteLabelRepositoryProvider);
  final names = <String, String>{};
  for (final id in ids) {
    try {
      final data = await repo.getBranding(schoolId: id);
      final branding = data['branding'] as Map<String, dynamic>? ?? data;
      final name = (branding['schoolName'] ?? branding['appName'] ?? id).toString().trim();
      names[id] = name.isNotEmpty ? name : id;
    } catch (_) {
      names[id] = id;
    }
  }
  return names;
});

/// Active school — sourced from JWT session (empty for platform-only accounts).
final selectedSchoolIdProvider = Provider<String>((ref) {
  final session = ref.watch(authSessionProvider);
  return session?.activeSchoolId.trim() ?? '';
});

final activeAcademicUnitProvider = Provider<String?>((ref) {
  return ref.watch(authSessionProvider)?.activeAcademicUnit;
});

/// Academic unit label only — never the school or platform product name.
final academicUnitLabelProvider = Provider<String>((ref) {
  final unit = ref.watch(activeAcademicUnitProvider);
  return switch (unit) {
    'LOWER' => 'Pre & Primary',
    'SECONDARY' => 'Secondary',
    _ => '',
  };
});

final selectedSchoolBootstrapProvider = Provider<void>((ref) {});

bool _isPlatformProductName(String name) {
  final n = name.trim().toLowerCase();
  return n == DeploymentConfig.systemName.toLowerCase() ||
      n == DeploymentConfig.systemShortName.toLowerCase() ||
      n.startsWith('${DeploymentConfig.systemName.toLowerCase()} -') ||
      n.startsWith('${DeploymentConfig.systemShortName.toLowerCase()} -');
}

/// School tenant display name (never the KIMARA platform product name).
final selectedSchoolNameProvider = Provider<String>((ref) {
  final schoolId = ref.watch(selectedSchoolIdProvider);
  if (schoolId.isEmpty) return '';

  final school = ref.watch(currentSchoolProvider);
  final fromSchool = school?.name.trim() ?? '';
  if (fromSchool.isNotEmpty && fromSchool != 'School' && !_isPlatformProductName(fromSchool)) {
    return fromSchool;
  }

  final namesMap = ref.watch(accessibleSchoolNamesProvider).valueOrNull;
  final fromAccessible = namesMap?[schoolId]?.trim() ?? '';
  if (fromAccessible.isNotEmpty && fromAccessible != schoolId && !_isPlatformProductName(fromAccessible)) {
    return fromAccessible;
  }

  final branded = ref.watch(brandedSchoolDisplayNameProvider).trim();
  if (branded.isNotEmpty && branded != 'School' && !_isPlatformProductName(branded)) return branded;

  return '';
});

final institutionContextProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  final schoolId = ref.watch(selectedSchoolIdProvider);
  final name = ref.watch(selectedSchoolNameProvider);
  return {
    'id': schoolId,
    'name': name,
  };
});

Future<void> switchActiveAcademicUnit(WidgetRef ref, String unit) async {
  final session = ref.read(authSessionProvider);
  if (session == null) return;
  if (unit == session.activeAcademicUnit) return;
  final repo = ref.read(authRepositoryProvider);
  final tokens = await repo.switchAcademicUnit(academicUnit: unit);
  if (tokens.containsKey('error')) {
    throw Exception(tokens['message'] ?? tokens['error']);
  }
  await applyAuthTokens(ref, tokens);
}

Future<void> switchActiveSchool(WidgetRef ref, String schoolId) async {
  final session = ref.read(authSessionProvider);
  if (session == null) return;
  if (schoolId == session.activeSchoolId) return;
  final repo = ref.read(authRepositoryProvider);
  final tokens = await repo.switchSchool(schoolId: schoolId);
  if (tokens.containsKey('error')) {
    throw Exception(tokens['message'] ?? tokens['error']);
  }
  await applyAuthTokens(ref, tokens);
  ref.invalidate(schoolContextProvider);
  ref.invalidate(brandedSchoolDisplayNameProvider);
  ref.invalidate(accessibleSchoolNamesProvider);
}
