import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:school_erp_app/src/core/l10n/class_teacher_module_l10n.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/core/auth/role_access.dart';
import 'package:school_erp_app/src/features/authentication/providers/auth_provider.dart';
import 'package:school_erp_app/src/features/class_teacher/config/class_teacher_modules.dart';
import 'package:school_erp_app/src/features/class_teacher/presentation/widgets/class_teacher_view_toggle.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';
import 'package:school_erp_app/src/shared/widgets/fedena_module_tile.dart';

class ClassTeacherHubPage extends ConsumerWidget {
  const ClassTeacherHubPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final session = ref.watch(authSessionProvider);
    final isTeacher = session != null && isClassTeacherOnly(session.roles);

    return ErpPageScaffold(
      title: context.l10n.classTeacherTitle,
      subtitle: context.l10n.classTeacherSubtitle,
      actions: isTeacher ? const [ClassTeacherViewToggle()] : null,
      child: FedenaModuleGrid(
        title: context.l10n.classTeacherModules,
        showTitle: true,
        useListLayout: true,
        modules: ClassTeacherModules.all
            .map(
              (m) => (
                label: localizedClassTeacherModuleTitle(l10n, m.id),
                icon: m.icon,
                route: m.route,
                subtitle: localizedClassTeacherModuleSubtitle(l10n, m.id),
              ),
            )
            .toList(),
        onModuleTap: (route) => context.go(route),
      ),
    );
  }
}
