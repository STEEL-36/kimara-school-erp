import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/core/auth/role_access.dart';
import 'package:school_erp_app/src/core/navigation/fedena_submodule_config.dart';
import 'package:school_erp_app/src/features/authentication/providers/auth_provider.dart';
import 'package:school_erp_app/src/features/hr/presentation/widgets/hr_view_toggle.dart';
import 'package:school_erp_app/src/shared/presentation/fedena_submodule_hub_page.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';
import 'package:school_erp_app/src/shared/widgets/fedena_module_tile.dart';

class HrHubPage extends ConsumerWidget {
  const HrHubPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(authSessionProvider);
    final isHrOfficer = session != null && isHrOfficerOnly(session.roles);

    if (!isHrOfficer) {
      return const FedenaSubmoduleHubPage(area: FedenaSubmoduleAreas.hr);
    }

    return ErpPageScaffold(
      title: context.l10n.navHumanResources,
      subtitle: context.l10n.hrHubSubtitle,
      scrollBody: false,
      actions: const [
        HrViewToggle(),
      ],
      child: FedenaModuleGrid(
        title: context.l10n.hrHubModules,
        showTitle: true,
        useListLayout: true,
        modules: [
          for (final s in FedenaSubmoduleAreas.hr.submodules)
            (label: s.label, icon: s.icon, route: s.route, subtitle: s.subtitle),
        ],
        onModuleTap: (route) => context.go(route),
      ),
    );
  }
}
