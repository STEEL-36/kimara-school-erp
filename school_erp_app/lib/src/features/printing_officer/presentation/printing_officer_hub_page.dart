import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/core/l10n/printing_officer_module_l10n.dart';
import 'package:school_erp_app/src/features/printing_officer/config/printing_officer_modules.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';
import 'package:school_erp_app/src/shared/widgets/fedena_module_tile.dart';

class PrintingOfficerHubPage extends StatelessWidget {
  const PrintingOfficerHubPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ErpPageScaffold(
      title: l10n.poHubTitle,
      subtitle: l10n.poHubSubtitle,
      child: FedenaModuleGrid(
        title: l10n.poModulesTitle,
        showTitle: true,
        useListLayout: true,
        modules: PrintingOfficerModules.all
            .map(
              (m) => (
                label: localizedPrintingOfficerModuleTitle(l10n, m.id),
                icon: m.icon,
                route: m.route,
                subtitle: localizedPrintingOfficerModuleSubtitle(l10n, m.id),
              ),
            )
            .toList(),
        onModuleTap: (route) => context.push(route),
      ),
    );
  }
}
