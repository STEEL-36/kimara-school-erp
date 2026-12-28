import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/core/l10n/security_guard_module_l10n.dart';
import 'package:school_erp_app/src/features/security_guard/config/security_guard_modules.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';
import 'package:school_erp_app/src/shared/widgets/fedena_module_tile.dart';

class SecurityGuardHubPage extends StatelessWidget {
  const SecurityGuardHubPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ErpPageScaffold(
        title: l10n.hmSupSecurityGuardRole,
        subtitle: l10n.secGuardHubSubtitle,
        child: FedenaModuleGrid(
          title: l10n.doYourModules,
          showTitle: true,
          useListLayout: true,
          modules: SecurityGuardModules.all
              .map(
                (m) => (
                  label: localizedSecurityGuardModuleTitle(l10n, m.id),
                  icon: m.icon,
                  route: m.route,
                  subtitle: localizedSecurityGuardModuleSubtitle(l10n, m.id),
                ),
              )
              .toList(),
          onModuleTap: (route) => context.push(route),
        ),
      );
  }
}
