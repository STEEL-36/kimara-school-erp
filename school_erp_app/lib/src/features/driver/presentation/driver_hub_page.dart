import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:school_erp_app/src/core/l10n/driver_module_l10n.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/features/driver/config/driver_modules.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';
import 'package:school_erp_app/src/shared/widgets/fedena_module_tile.dart';

class DriverHubPage extends StatelessWidget {
  const DriverHubPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ErpPageScaffold(
      title: l10n.drvHubTitle,
      subtitle: l10n.drvHubSubtitle,
      child: FedenaModuleGrid(
        title: l10n.drvModulesTitle,
        showTitle: true,
        useListLayout: true,
        modules: DriverModules.all
            .map(
              (m) => (
                label: localizedDriverModuleTitle(l10n, m.id),
                icon: m.icon,
                route: m.route,
                subtitle: localizedDriverModuleSubtitle(l10n, m.id),
              ),
            )
            .toList(),
        onModuleTap: (route) => context.push(route),
      ),
    );
  }
}
