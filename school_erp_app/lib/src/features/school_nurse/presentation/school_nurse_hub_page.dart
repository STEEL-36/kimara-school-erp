import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/core/l10n/school_nurse_module_l10n.dart';
import 'package:school_erp_app/src/features/school_nurse/config/school_nurse_modules.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';
import 'package:school_erp_app/src/shared/widgets/fedena_module_tile.dart';

class SchoolNurseHubPage extends StatelessWidget {
  const SchoolNurseHubPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ErpPageScaffold(
      title: l10n.hmSupSchoolNurseTitle,
      subtitle: l10n.snurHubSubtitle,
      child: FedenaModuleGrid(
        title: l10n.doYourModules,
        showTitle: true,
        useListLayout: true,
        modules: SchoolNurseModules.all
            .map(
              (m) => (
                label: localizedSchoolNurseModuleTitle(l10n, m.id),
                icon: m.icon,
                route: m.route,
                subtitle: localizedSchoolNurseModuleSubtitle(l10n, m.id),
              ),
            )
            .toList(),
        onModuleTap: (route) => context.push(route),
      ),
    );
  }
}
