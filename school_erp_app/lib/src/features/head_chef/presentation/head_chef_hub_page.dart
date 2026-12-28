import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:school_erp_app/src/core/l10n/head_chef_module_l10n.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/features/head_chef/config/head_chef_modules.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';
import 'package:school_erp_app/src/shared/widgets/fedena_module_tile.dart';

class HeadChefHubPage extends StatelessWidget {
  const HeadChefHubPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ErpPageScaffold(
      title: l10n.hcHubTitle,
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
}
