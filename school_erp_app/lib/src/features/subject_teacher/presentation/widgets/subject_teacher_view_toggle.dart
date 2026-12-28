import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

enum SubjectTeacherView { dashboard, modules }

SubjectTeacherView subjectTeacherViewForPath(String path) {
  if (path == '/subject-teacher/modules') return SubjectTeacherView.modules;
  if (path == '/subject-teacher/dashboard' || path == '/subject-teacher') {
    return SubjectTeacherView.dashboard;
  }
  if (path.startsWith('/subject-teacher/')) return SubjectTeacherView.modules;
  return SubjectTeacherView.dashboard;
}

/// Switch between the subject teacher dashboard and the full module list.
class SubjectTeacherViewToggle extends StatelessWidget {
  const SubjectTeacherViewToggle({super.key});

  @override
  Widget build(BuildContext context) {
    final path = GoRouterState.of(context).uri.path;
    final current = subjectTeacherViewForPath(path);

    final l10n = context.l10n;
    return SegmentedButton<SubjectTeacherView>(
      segments: [
        ButtonSegment(
          value: SubjectTeacherView.dashboard,
          label: Text(l10n.navDashboard),
          icon: const Icon(Icons.space_dashboard_outlined, size: 18),
        ),
        ButtonSegment(
          value: SubjectTeacherView.modules,
          label: Text(l10n.navAllModules),
          icon: const Icon(Icons.apps_outlined, size: 18),
        ),
      ],
      selected: {current},
      onSelectionChanged: (values) {
        final view = values.first;
        final route = view == SubjectTeacherView.dashboard
            ? '/subject-teacher/dashboard'
            : '/subject-teacher/modules';
        if (path != route) context.go(route);
      },
    );
  }
}
