import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/core/l10n/school_doctor_module_l10n.dart';
import 'package:school_erp_app/src/features/school_doctor/config/school_doctor_modules.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';
import 'package:school_erp_app/src/shared/widgets/fedena_module_tile.dart';

class SchoolDoctorHubPage extends StatelessWidget {
  const SchoolDoctorHubPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ErpPageScaffold(
      title: l10n.hmSupSchoolDoctorTitle,
      subtitle: l10n.sdocHubSubtitle,
      child: FedenaModuleGrid(
        title: l10n.doYourModules,
        showTitle: true,
        useListLayout: true,
        modules: SchoolDoctorModules.all
            .map(
              (m) => (
                label: localizedSchoolDoctorModuleTitle(l10n, m.id),
                icon: m.icon,
                route: m.route,
                subtitle: localizedSchoolDoctorModuleSubtitle(l10n, m.id),
              ),
            )
            .toList(),
        onModuleTap: (route) => context.push(route),
      ),
    );
  }
}
