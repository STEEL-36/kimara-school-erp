import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:school_erp_app/src/core/l10n/head_security_module_l10n.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/features/head_security/config/head_security_modules.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';
import 'package:school_erp_app/src/shared/widgets/fedena_module_tile.dart';

class HeadSecurityHubPage extends StatelessWidget {
  const HeadSecurityHubPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ErpPageScaffold(
        title: l10n.hmSupHeadSecurityRole,
        subtitle: l10n.secHeadHubSubtitle,
        child: FedenaModuleGrid(
          title: l10n.doYourModules,
          showTitle: true,
          useListLayout: true,
          modules: HeadSecurityModules.all
              .map(
                (m) => (
                  label: localizedHeadSecurityModuleTitle(l10n, m.id),
                  icon: m.icon,
                  route: m.route,
                  subtitle: localizedHeadSecurityModuleSubtitle(l10n, m.id),
                ),
              )
              .toList(),
          onModuleTap: (route) => context.push(route),
        ),
      );
  }
}
