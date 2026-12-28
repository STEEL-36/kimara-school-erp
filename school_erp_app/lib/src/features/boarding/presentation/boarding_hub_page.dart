import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:school_erp_app/src/core/auth/user_role.dart';
import 'package:school_erp_app/src/core/l10n/boarding_guardian_module_l10n.dart';
import 'package:school_erp_app/src/core/l10n/head_boarding_module_l10n.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/core/navigation/fedena_submodule_config.dart';
import 'package:school_erp_app/src/features/authentication/providers/auth_provider.dart';
import 'package:school_erp_app/src/features/boarding_guardian/config/boarding_guardian_modules.dart';
import 'package:school_erp_app/src/features/head_boarding/config/head_boarding_modules.dart';
import 'package:school_erp_app/src/shared/presentation/fedena_submodule_hub_page.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';
import 'package:school_erp_app/src/shared/widgets/fedena_module_tile.dart';

class BoardingHubPage extends ConsumerWidget {
  const BoardingHubPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final session = ref.watch(authSessionProvider);
    final isHeadBoarding = session?.roles.contains(UserRole.headBoarding) == true &&
        session!.roles.contains(UserRole.administration) == false &&
        session.roles.contains(UserRole.superAdmin) == false;

    if (isHeadBoarding) {
      return ErpPageScaffold(
        title: l10n.navBoarding,
        subtitle: l10n.hbHubSubtitleShort,
        child: FedenaModuleGrid(
          title: l10n.hbModulesTitle,
          showTitle: true,
          useListLayout: true,
          modules: HeadBoardingModules.all
              .map(
                (m) => (
                  label: localizedHeadBoardingModuleTitle(l10n, m.id),
                  icon: m.icon,
                  route: m.route,
                  subtitle: localizedHeadBoardingModuleSubtitle(l10n, m.id),
                ),
              )
              .toList(),
          onModuleTap: (route) => context.push(route),
        ),
      );
    }

    final isBoardingGuardian = session?.roles.contains(UserRole.boardingGuardian) == true &&
        session!.roles.contains(UserRole.administration) == false &&
        session.roles.contains(UserRole.superAdmin) == false;

    if (isBoardingGuardian) {
      return ErpPageScaffold(
        title: l10n.navBoarding,
        subtitle: l10n.bgHubSubtitleShort,
        child: FedenaModuleGrid(
          title: l10n.bgGuardianModulesTitle,
          showTitle: true,
          useListLayout: true,
          modules: BoardingGuardianModules.all
              .map(
                (m) => (
                  label: localizedBoardingGuardianModuleTitle(l10n, m.id),
                  icon: m.icon,
                  route: m.route,
                  subtitle: localizedBoardingGuardianModuleSubtitle(l10n, m.id),
                ),
              )
              .toList(),
          onModuleTap: (route) => context.push(route),
        ),
      );
    }

    return const FedenaSubmoduleHubPage(area: FedenaSubmoduleAreas.boarding);
  }
}
