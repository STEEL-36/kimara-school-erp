import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:school_erp_app/src/core/l10n/boarding_guardian_module_l10n.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/features/boarding_guardian/config/boarding_guardian_modules.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';
import 'package:school_erp_app/src/shared/widgets/fedena_module_tile.dart';

class BoardingGuardianHubPage extends StatelessWidget {
  const BoardingGuardianHubPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ErpPageScaffold(
        title: l10n.bgHeadRole,
        subtitle: l10n.bgHubSubtitle,
        child: FedenaModuleGrid(
          title: l10n.doYourModules,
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
}
