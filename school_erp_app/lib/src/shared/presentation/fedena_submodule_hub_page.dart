import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:school_erp_app/src/core/l10n/catalog_label_l10n.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/core/navigation/fedena_submodule_config.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';
import 'package:school_erp_app/src/shared/widgets/fedena_module_tile.dart';

/// Module hub — list navigation (Edudash / PowerSchool task menu).
class FedenaSubmoduleHubPage extends StatelessWidget {
  const FedenaSubmoduleHubPage({super.key, required this.area});

  final FedenaSubmoduleArea area;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ErpPageScaffold(
      title: localizedFedenaAreaTitle(l10n, area.baseRoute),
      subtitle: localizedFedenaAreaSubtitle(l10n, area.baseRoute),
      child: FedenaModuleGrid(
        title: l10n.tasksTitle,
        showTitle: true,
        useListLayout: true,
        modules: [
          for (final s in area.submodules)
            (
              label: localizedFedenaSubmoduleLabel(l10n, s.route),
              icon: s.icon,
              route: s.route,
              subtitle: s.subtitle != null ? localizedFedenaSubmoduleSubtitle(l10n, s.route) : null,
            ),
        ],
        onModuleTap: (route) {
          final path = GoRouterState.of(context).uri.path;
          if (path == route || path.startsWith('$route/')) return;
          context.go(route);
        },
      ),
    );
  }
}
