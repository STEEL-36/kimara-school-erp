import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:school_erp_app/src/core/l10n/academic_master_module_l10n.dart';
import 'package:school_erp_app/src/core/l10n/academic_staff_module_l10n.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/core/auth/user_role.dart';
import 'package:school_erp_app/src/core/navigation/fedena_submodule_config.dart';
import 'package:school_erp_app/src/features/academics/config/academic_master_modules.dart';
import 'package:school_erp_app/src/features/academics/config/academic_staff_modules.dart';
import 'package:school_erp_app/src/features/academics/presentation/widgets/academic_master_view_toggle.dart';
import 'package:school_erp_app/src/features/authentication/providers/auth_provider.dart';
import 'package:school_erp_app/src/shared/presentation/fedena_submodule_hub_page.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';
import 'package:school_erp_app/src/shared/widgets/fedena_module_tile.dart';

class AcademicsHubPage extends ConsumerWidget {
  const AcademicsHubPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(authSessionProvider);
    final isAcademicMaster = session?.roles.contains(UserRole.academicMaster) == true &&
        session!.roles.contains(UserRole.administration) == false &&
        session.roles.contains(UserRole.superAdmin) == false;
    final isAcademicStaff = session?.roles.contains(UserRole.academicStaff) == true &&
        !isAcademicMaster &&
        session!.roles.contains(UserRole.administration) == false &&
        session.roles.contains(UserRole.superAdmin) == false;

    if (isAcademicStaff) {
      final l10n = context.l10n;
      return ErpPageScaffold(
        title: l10n.navAcademics,
        subtitle: l10n.academicsHodSubtitle,
        child: FedenaModuleGrid(
          title: l10n.academicsHodWorkspace,
          showTitle: true,
          useListLayout: true,
          modules: [
            for (final m in AcademicStaffModules.all)
              (
                label: localizedAcademicStaffModuleTitle(l10n, m.id),
                icon: m.icon,
                route: m.route,
                subtitle: localizedAcademicStaffModuleSubtitle(l10n, m.id),
              ),
          ],
          onModuleTap: (route) => context.push(route),
        ),
      );
    }

    if (!isAcademicMaster) {
      return const FedenaSubmoduleHubPage(area: FedenaSubmoduleAreas.academics);
    }

    final l10n = context.l10n;
    return ErpPageScaffold(
      title: l10n.allModules,
      subtitle: l10n.academicsAllModulesSubtitle,
      scrollBody: false,
      actions: const [
        AcademicMasterViewToggle(),
      ],
      child: FedenaModuleGrid(
        title: l10n.academicsAcademicMasterModules,
        showTitle: true,
        useListLayout: true,
        modules: [
          for (final m in AcademicMasterModules.all)
            (
              label: localizedAcademicMasterModuleTitle(l10n, m.id),
              icon: m.icon,
              route: m.route,
              subtitle: localizedAcademicMasterModuleSubtitle(l10n, m.id),
            ),
        ],
        onModuleTap: (route) => context.push(route),
      ),
    );
  }
}
