import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:school_erp_app/src/core/auth/user_role.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/core/l10n/school_doctor_module_l10n.dart';
import 'package:school_erp_app/src/core/l10n/school_nurse_module_l10n.dart';
import 'package:school_erp_app/src/core/navigation/fedena_submodule_config.dart';
import 'package:school_erp_app/src/features/authentication/providers/auth_provider.dart';
import 'package:school_erp_app/src/features/school_doctor/config/school_doctor_modules.dart';
import 'package:school_erp_app/src/features/school_nurse/config/school_nurse_modules.dart';
import 'package:school_erp_app/src/shared/presentation/fedena_submodule_hub_page.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';
import 'package:school_erp_app/src/shared/widgets/fedena_module_tile.dart';

class HealthHubPage extends ConsumerWidget {
  const HealthHubPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final session = ref.watch(authSessionProvider);
    final isSchoolDoctor = session?.roles.contains(UserRole.schoolDoctor) == true &&
        session!.roles.contains(UserRole.administration) == false &&
        session.roles.contains(UserRole.superAdmin) == false;

    if (isSchoolDoctor) {
      return ErpPageScaffold(
        title: l10n.hthHubTitle,
        subtitle: l10n.hthDoctorSubtitle,
        child: FedenaModuleGrid(
          title: l10n.hthDoctorModulesTitle,
          showTitle: true,
          useListLayout: true,
          modules: SchoolDoctorModules.all
              .map(
                (m) => (
                  label: localizedSchoolDoctorModuleTitle(l10n, m.id),
                  icon: m.icon,
                  route: m.route,
                  subtitle: localizedSchoolDoctorModuleSubtitle(l10n, m.id),
                ),
              )
              .toList(),
          onModuleTap: (route) => context.push(route),
        ),
      );
    }

    final isSchoolNurse = session?.roles.contains(UserRole.schoolNurse) == true &&
        session!.roles.contains(UserRole.administration) == false &&
        session.roles.contains(UserRole.superAdmin) == false;

    if (isSchoolNurse) {
      return ErpPageScaffold(
        title: l10n.hthHubTitle,
        subtitle: l10n.hthNurseSubtitle,
        child: FedenaModuleGrid(
          title: l10n.hthNurseModulesTitle,
          showTitle: true,
          useListLayout: true,
          modules: SchoolNurseModules.all
              .map(
                (m) => (
                  label: localizedSchoolNurseModuleTitle(l10n, m.id),
                  icon: m.icon,
                  route: m.route,
                  subtitle: localizedSchoolNurseModuleSubtitle(l10n, m.id),
                ),
              )
              .toList(),
          onModuleTap: (route) => context.push(route),
        ),
      );
    }

    return const FedenaSubmoduleHubPage(area: FedenaSubmoduleAreas.health);
  }
}
