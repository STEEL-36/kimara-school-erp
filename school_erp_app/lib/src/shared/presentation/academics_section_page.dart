import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/config/modules/module_configs.dart';
import 'package:school_erp_app/src/core/auth/user_role.dart';
import 'package:school_erp_app/src/features/authentication/providers/auth_provider.dart';
import 'package:school_erp_app/src/shared/presentation/erp_module_hub_page.dart';

/// Academics sub-route that opens [ErpModuleHubPage] on a specific tab.
class AcademicsSectionPage extends ConsumerWidget {
  const AcademicsSectionPage({super.key, required this.tabIndex});

  final int tabIndex;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final roles = ref.watch(authSessionProvider)?.roles ?? {};
    final canManage = roles.contains(UserRole.administration) ||
        roles.contains(UserRole.superAdmin) ||
        roles.contains(UserRole.academicMaster);
    final canMark = canManage ||
        roles.contains(UserRole.teacher) ||
        roles.contains(UserRole.classTeacher);

    return ErpModuleHubPage(
      config: ModuleConfigs.academics,
      initialTabIndex: tabIndex,
      enableCrud: canManage,
      enableAttendanceMarking: canMark && tabIndex == 3,
    );
  }
}
