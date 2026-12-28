import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:school_erp_app/src/core/l10n/head_driver_module_l10n.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/features/head_driver/config/head_driver_modules.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';
import 'package:school_erp_app/src/shared/widgets/fedena_module_tile.dart';

class HeadDriverHubPage extends StatelessWidget {
  const HeadDriverHubPage({super.key});
  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ErpPageScaffold(
        title: l10n.navTransport,
        subtitle: l10n.hmSupHeadDriverSubtitle,
        child: FedenaModuleGrid(
          title: l10n.doYourModules,
          showTitle: true,
          useListLayout: true,
          modules: HeadDriverModules.all
              .map(
                (m) => (
                  label: localizedHeadDriverModuleTitle(l10n, m.id),
                  icon: m.icon,
                  route: m.route,
                  subtitle: localizedHeadDriverModuleSubtitle(l10n, m.id),
                ),
              )
              .toList(),
          onModuleTap: (route) => context.push(route),
        ),
      );
  }
}
