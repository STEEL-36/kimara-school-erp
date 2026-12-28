import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:school_erp_app/src/core/auth/user_role.dart';
import 'package:school_erp_app/src/core/l10n/head_chef_module_l10n.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/core/navigation/fedena_submodule_config.dart';
import 'package:school_erp_app/src/features/authentication/providers/auth_provider.dart';
import 'package:school_erp_app/src/features/head_chef/config/head_chef_modules.dart';
import 'package:school_erp_app/src/shared/presentation/fedena_submodule_hub_page.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';
import 'package:school_erp_app/src/shared/widgets/fedena_module_tile.dart';

class KitchenHubPage extends ConsumerWidget {
  const KitchenHubPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final session = ref.watch(authSessionProvider);
    final isHeadChef = session?.roles.contains(UserRole.headChef) == true &&
        session!.roles.contains(UserRole.administration) == false &&
        session.roles.contains(UserRole.superAdmin) == false;

    if (isHeadChef) {
      return ErpPageScaffold(
        title: l10n.navKitchen,
        subtitle: l10n.hcHubSubtitle,
        child: FedenaModuleGrid(
          title: l10n.hcModulesTitle,
          showTitle: true,
          useListLayout: true,
          modules: HeadChefModules.all
              .map(
                (m) => (
                  label: localizedHeadChefModuleTitle(l10n, m.id),
                  icon: m.icon,
                  route: m.route,
                  subtitle: localizedHeadChefModuleSubtitle(l10n, m.id),
                ),
              )
              .toList(),
          onModuleTap: (route) => context.push(route),
        ),
      );
    }

    return const FedenaSubmoduleHubPage(area: FedenaSubmoduleAreas.kitchen);
  }
}
