import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:school_erp_app/src/core/auth/role_access.dart';
import 'package:school_erp_app/src/core/l10n/discipline_officer_module_l10n.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/features/authentication/providers/auth_provider.dart';
import 'package:school_erp_app/src/features/discipline_officer/config/discipline_officer_modules.dart';
import 'package:school_erp_app/src/features/discipline_officer/presentation/widgets/discipline_officer_view_toggle.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';
import 'package:school_erp_app/src/shared/widgets/fedena_module_tile.dart';

class DisciplineOfficerHubPage extends ConsumerWidget {
  const DisciplineOfficerHubPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final session = ref.watch(authSessionProvider);
    final isOfficer = session != null && isDisciplineOfficerOnly(session.roles);

    return ErpPageScaffold(
      title: l10n.doHubTitle,
      subtitle: l10n.doHubSubtitle,
      actions: isOfficer ? const [DisciplineOfficerViewToggle()] : null,
      child: FedenaModuleGrid(
        title: l10n.doYourModules,
        showTitle: true,
        useListLayout: true,
        modules: DisciplineOfficerModules.all
            .map(
              (m) => (
                label: localizedDisciplineOfficerModuleTitle(l10n, m.id),
                icon: m.icon,
                route: m.route,
                subtitle: localizedDisciplineOfficerModuleSubtitle(l10n, m.id),
              ),
            )
            .toList(),
        onModuleTap: (route) => context.go(route),
      ),
    );
  }
}
