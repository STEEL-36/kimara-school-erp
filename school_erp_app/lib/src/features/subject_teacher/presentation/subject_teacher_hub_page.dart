import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/core/l10n/subject_teacher_module_l10n.dart';
import 'package:school_erp_app/src/core/auth/role_access.dart';
import 'package:school_erp_app/src/features/authentication/providers/auth_provider.dart';
import 'package:school_erp_app/src/features/subject_teacher/config/subject_teacher_modules.dart';
import 'package:school_erp_app/src/features/subject_teacher/presentation/widgets/subject_teacher_view_toggle.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';
import 'package:school_erp_app/src/shared/widgets/fedena_module_tile.dart';

class SubjectTeacherHubPage extends ConsumerWidget {
  const SubjectTeacherHubPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final session = ref.watch(authSessionProvider);
    final isTeacher = session != null && isSubjectTeacherOnly(session.roles);

    return ErpPageScaffold(
      title: context.l10n.subjectTeacherTitle,
      subtitle: context.l10n.subjectTeacherSubtitle,
      actions: isTeacher ? const [SubjectTeacherViewToggle()] : null,
      child: FedenaModuleGrid(
        title: context.l10n.subjectTeacherModules,
        showTitle: true,
        useListLayout: true,
        modules: SubjectTeacherModules.all
            .map(
              (m) => (
                label: localizedSubjectTeacherModuleTitle(l10n, m.id),
                icon: m.icon,
                route: m.route,
                subtitle: localizedSubjectTeacherModuleSubtitle(l10n, m.id),
              ),
            )
            .toList(),
        onModuleTap: (route) => context.push(route),
      ),
    );
  }
}
