
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart' show ThemeData, ThemeMode;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/core/config/deployment_config.dart';
import 'package:school_erp_app/src/core/school/providers/school_context_provider.dart';
import 'package:school_erp_app/src/features/system_owner/providers/system_owner_provider.dart';
import 'package:school_erp_app/src/features/white_label/data/white_label_repository.dart';
import 'package:school_erp_app/src/features/white_label/domain/school_branding.dart';
import 'package:school_erp_app/src/theme/branded_theme.dart';
import 'package:school_erp_app/src/theme/theme_mode_provider.dart';

/// Hostname used for tenant resolution (web: custom domain only — not LAN IPs).
final tenantHostnameProvider = Provider<String?>((ref) {
  if (!kIsWeb) return null;
  final host = Uri.base.host.toLowerCase();
  if (host.isEmpty || host == 'localhost' || host == '127.0.0.1') return null;
  final parts = host.split('.');
  if (parts.length == 4 && parts.every((p) => int.tryParse(p) != null)) return null;
  return host;
});

final tenantResolutionProvider = FutureProvider<Map<String, dynamic>?>((ref) async {
  final host = ref.watch(tenantHostnameProvider);
  if (host == null) return null;
  return ref.watch(whiteLabelRepositoryProvider).resolveTenant(host);
});

/// Resolves institution branding from domain (single-school — no tenant switching).
final tenantBootstrapProvider = FutureProvider<void>((ref) async {
  await ref.watch(tenantResolutionProvider.future);
});

/// Active school's branding (letterheads, receipts, school settings only).
/// Never use this for platform chrome (sidebar, app title, login).
final schoolBrandingProvider = Provider<SchoolBranding?>((ref) {
  final core = ref.watch(currentSchoolBrandingProvider);
  final school = ref.watch(currentSchoolProvider);
  if (core != null) {
    final schoolName = (school?.name ?? core.appName).trim();
    // School identity only — never used for platform chrome / app title.
    return SchoolBranding(
      schoolId: core.schoolId,
      schoolName: schoolName,
      appName: schoolName,
      logoUrl: core.logoUrl,
      faviconUrl: core.faviconUrl,
      primaryColor: core.primaryColor,
      secondaryColor: core.secondaryColor,
      supportEmail: core.supportEmail,
      supportPhone: core.supportPhone,
      domain: core.domain,
    );
  }

  // Custom domain only (tenantHostnameProvider already excludes LAN/localhost).
  final resolution = ref.watch(tenantResolutionProvider);
  final resolvedBranding = resolution.maybeWhen(
    data: (data) {
      if (data == null) return null;
      final wl = data['whiteLabel'] as Map<String, dynamic>?;
      final raw = wl?['branding'] as Map<String, dynamic>? ?? data['branding'] as Map<String, dynamic>?;
      if (raw != null) return SchoolBranding.fromJson(raw);
      return null;
    },
    orElse: () => null,
  );
  if (resolvedBranding != null) return resolvedBranding;

  final config = ref.watch(schoolRuntimeConfigProvider);
  return config.maybeWhen(
    data: (data) {
      final school = data['school'] as Map<String, dynamic>?;
      final schoolName = (school?['name'] as String? ?? '').trim();
      final raw = data['branding'] as Map<String, dynamic>?;
      final wl = data['whiteLabel'] as Map<String, dynamic>?;
      final fromWl = wl?['branding'] as Map<String, dynamic>?;
      final brandingRaw = raw ?? fromWl;
      if (brandingRaw != null) {
        final branding = SchoolBranding.fromJson(brandingRaw);
        if (schoolName.isEmpty) return branding;
        return SchoolBranding(
          schoolId: branding.schoolId.isNotEmpty ? branding.schoolId : (school?['id'] as String? ?? ''),
          schoolName: schoolName,
          appName: schoolName,
          logoUrl: branding.logoUrl,
          faviconUrl: branding.faviconUrl,
          primaryColor: branding.primaryColor,
          secondaryColor: branding.secondaryColor,
          supportEmail: branding.supportEmail,
          supportPhone: branding.supportPhone,
          domain: branding.domain,
        );
      }
      if (school == null) return null;
      return SchoolBranding(
        schoolId: school['id'] as String? ?? '',
        schoolName: schoolName,
        appName: schoolName,
      );
    },
    orElse: () => null,
  );
});

/// School display name for school-scoped UI (receipts, admissions, HR forms).
final brandedSchoolDisplayNameProvider = Provider<String>((ref) {
  final school = ref.watch(currentSchoolProvider);
  final fromSchool = school?.name.trim() ?? '';
  if (fromSchool.isNotEmpty) return fromSchool;
  final branding = ref.watch(schoolBrandingProvider);
  final name = branding?.schoolName.trim() ?? '';
  if (name.isNotEmpty) return name;
  return '';
});

/// Browser tab / MaterialApp title — always the platform product name.
final brandedAppTitleProvider = Provider<String>((ref) {
  return DeploymentConfig.systemName;
});

/// Platform theme only — school colors stay on documents / school settings.
final brandedLightThemeProvider = Provider<ThemeData>((ref) {
  return brandedLightTheme(null);
});

final brandedDarkThemeProvider = Provider<ThemeData>((ref) {
  return brandedDarkTheme(null);
});

final activeBrandedThemeProvider = Provider<ThemeData>((ref) {
  final mode = ref.watch(themeModeProvider);
  final isDark = mode == ThemeMode.dark;
  return isDark ? ref.watch(brandedDarkThemeProvider) : ref.watch(brandedLightThemeProvider);
});

final schoolDeploymentInfoProvider = Provider<SchoolDeploymentInfo?>((ref) {
  final config = ref.watch(schoolRuntimeConfigProvider);
  return config.maybeWhen(
    data: (data) {
      final wl = data['whiteLabel'] as Map<String, dynamic>?;
      final dep = wl?['deployment'] as Map<String, dynamic>? ?? data['deployment'] as Map<String, dynamic>?;
      if (dep == null) return null;
      return SchoolDeploymentInfo.fromJson(dep);
    },
    orElse: () => null,
  );
});
