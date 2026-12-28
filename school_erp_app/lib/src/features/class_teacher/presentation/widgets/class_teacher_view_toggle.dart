import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

enum ClassTeacherView { dashboard, modules }

ClassTeacherView classTeacherViewForPath(String path) {
  if (path == '/class-teacher/modules') return ClassTeacherView.modules;
  if (path == '/class-teacher/dashboard' || path == '/class-teacher') {
    return ClassTeacherView.dashboard;
  }
  if (path.startsWith('/class-teacher/')) return ClassTeacherView.modules;
  return ClassTeacherView.dashboard;
}

/// Switch between the class teacher dashboard and the full module list.
class ClassTeacherViewToggle extends StatelessWidget {
  const ClassTeacherViewToggle({super.key});

  @override
  Widget build(BuildContext context) {
    final path = GoRouterState.of(context).uri.path;
    final current = classTeacherViewForPath(path);

    final l10n = context.l10n;
    return SegmentedButton<ClassTeacherView>(
      segments: [
        ButtonSegment(
          value: ClassTeacherView.dashboard,
          label: Text(l10n.navDashboard),
          icon: const Icon(Icons.space_dashboard_outlined, size: 18),
        ),
        ButtonSegment(
          value: ClassTeacherView.modules,
          label: Text(l10n.navAllModules),
          icon: const Icon(Icons.apps_outlined, size: 18),
        ),
      ],
      selected: {current},
      onSelectionChanged: (values) {
        final view = values.first;
        final route = view == ClassTeacherView.dashboard
            ? '/class-teacher/dashboard'
            : '/class-teacher/modules';
        if (path != route) context.go(route);
      },
    );
  }
}
