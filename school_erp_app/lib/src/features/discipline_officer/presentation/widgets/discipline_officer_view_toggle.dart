import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';

enum DisciplineOfficerView { dashboard, modules }

DisciplineOfficerView disciplineOfficerViewForPath(String path) {
  if (path == '/discipline-officer/modules') return DisciplineOfficerView.modules;
  if (path == '/discipline-officer/dashboard' || path == '/discipline-officer') {
    return DisciplineOfficerView.dashboard;
  }
  if (path.startsWith('/discipline-officer/')) return DisciplineOfficerView.modules;
  return DisciplineOfficerView.dashboard;
}

/// Switch between the discipline dashboard and the full module list.
class DisciplineOfficerViewToggle extends StatelessWidget {
  const DisciplineOfficerViewToggle({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final path = GoRouterState.of(context).uri.path;
    final current = disciplineOfficerViewForPath(path);

    return SegmentedButton<DisciplineOfficerView>(
      segments: [
        ButtonSegment(
          value: DisciplineOfficerView.dashboard,
          label: Text(l10n.navDashboard),
          icon: const Icon(Icons.space_dashboard_outlined, size: 18),
        ),
        ButtonSegment(
          value: DisciplineOfficerView.modules,
          label: Text(l10n.navAllModules),
          icon: const Icon(Icons.apps_outlined, size: 18),
        ),
      ],
      selected: {current},
      onSelectionChanged: (values) {
        final view = values.first;
        final route = view == DisciplineOfficerView.dashboard
            ? '/discipline-officer/dashboard'
            : '/discipline-officer/modules';
        if (path != route) context.go(route);
      },
    );
  }
}
