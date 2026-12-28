import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/core/school/providers/school_context_provider.dart';
import 'package:school_erp_app/src/features/settings/presentation/school_brand_colors_page.dart';
import 'package:school_erp_app/src/features/system_owner/providers/system_owner_provider.dart';

/// Clears cached branding so UI and previews pick up logo/color changes immediately.
void invalidateSchoolBrandingProviders(WidgetRef ref, String schoolId) {
  ref.invalidate(schoolContextProvider);
  ref.invalidate(schoolRuntimeConfigProvider);
  ref.invalidate(schoolBrandingDetailProvider(schoolId));
  ref.invalidate(schoolSettingsDetailProvider(schoolId));
}
