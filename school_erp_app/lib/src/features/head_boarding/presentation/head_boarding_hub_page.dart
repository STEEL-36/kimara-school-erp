import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:school_erp_app/src/core/l10n/head_boarding_module_l10n.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/features/head_boarding/config/head_boarding_modules.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';
import 'package:school_erp_app/src/shared/widgets/fedena_module_tile.dart';

class HeadBoardingHubPage extends StatelessWidget {
  const HeadBoardingHubPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ErpPageScaffold(
        title: l10n.navBoarding,
        subtitle: l10n.hbHubSubtitle,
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
}
