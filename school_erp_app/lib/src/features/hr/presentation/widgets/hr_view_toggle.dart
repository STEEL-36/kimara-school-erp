import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';

enum HrView { dashboard, modules }

HrView hrViewForPath(String path) {
  if (path == '/hr/modules') return HrView.modules;
  if (path == '/hr/dashboard' || path == '/hr') return HrView.dashboard;
  return HrView.dashboard;
}

/// Switch between the HR workforce dashboard and the full module list.
class HrViewToggle extends StatelessWidget {
  const HrViewToggle({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final path = GoRouterState.of(context).uri.path;
    final current = hrViewForPath(path);

    return SegmentedButton<HrView>(
      segments: [
        ButtonSegment(
          value: HrView.dashboard,
          label: Text(l10n.dashboard),
          icon: const Icon(Icons.space_dashboard_outlined, size: 18),
        ),
        ButtonSegment(
          value: HrView.modules,
          label: Text(l10n.allModules),
          icon: const Icon(Icons.apps_outlined, size: 18),
        ),
      ],
      selected: {current},
      onSelectionChanged: (values) {
        final view = values.first;
        final route = view == HrView.dashboard ? '/hr/dashboard' : '/hr/modules';
        if (path != route) context.go(route);
      },
    );
  }
}
