import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/core/l10n/school_director_module_l10n.dart';
import 'package:school_erp_app/src/features/school_director/config/school_director_modules.dart';
import 'package:school_erp_app/src/features/school_director/providers/selected_school_provider.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';
import 'package:school_erp_app/src/shared/widgets/fedena_module_tile.dart';

class SchoolDirectorHubPage extends ConsumerWidget {
  const SchoolDirectorHubPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    ref.watch(selectedSchoolBootstrapProvider);
    final schoolName = ref.watch(selectedSchoolNameProvider);
    final isInstitution = GoRouterState.of(context).uri.path.startsWith('/institution-director');

    return ErpPageScaffold(
      title: isInstitution ? l10n.sdInstitutionHubTitle : l10n.sdHubTitle,
      subtitle: l10n.sdHubSubtitle(schoolName),
      child: FedenaModuleGrid(
        title: l10n.doYourModules,
        showTitle: true,
        useListLayout: true,
        modules: SchoolDirectorModules.all
            .map(
              (m) => (
                label: localizedSchoolDirectorModuleTitle(l10n, m.id),
                icon: m.icon,
                route: m.route,
                subtitle: localizedSchoolDirectorModuleSubtitle(l10n, m.id),
              ),
            )
            .toList(),
        onModuleTap: (route) => context.push(route),
      ),
    );
  }
}
