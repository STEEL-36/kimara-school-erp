import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

enum AcademicMasterView { dashboard, modules }

AcademicMasterView academicMasterViewForPath(String path) {
  if (path == '/academic-master' || path == '/dashboard') {
    return AcademicMasterView.dashboard;
  }
  if (path == '/academics' || path.startsWith('/academics/')) {
    return AcademicMasterView.modules;
  }
  return AcademicMasterView.dashboard;
}

/// Switch between the Academic Master dashboard and the full module list.
class AcademicMasterViewToggle extends StatelessWidget {
  const AcademicMasterViewToggle({super.key});

  @override
  Widget build(BuildContext context) {
    final path = GoRouterState.of(context).uri.path;
    final current = academicMasterViewForPath(path);

    final l10n = context.l10n;
    return SegmentedButton<AcademicMasterView>(
      segments: [
        ButtonSegment(
          value: AcademicMasterView.dashboard,
          label: Text(l10n.navDashboard),
          icon: const Icon(Icons.space_dashboard_outlined, size: 18),
        ),
        ButtonSegment(
          value: AcademicMasterView.modules,
          label: Text(l10n.navAllModules),
          icon: const Icon(Icons.apps_outlined, size: 18),
        ),
      ],
      selected: {current},
      onSelectionChanged: (values) {
        final view = values.first;
        final route = view == AcademicMasterView.dashboard ? '/academic-master' : '/academics';
        if (path != route) context.go(route);
      },
    );
  }
}
