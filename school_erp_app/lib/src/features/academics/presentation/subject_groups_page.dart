import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/core/auth/user_role.dart';
import 'package:school_erp_app/src/features/academics/data/academic_structure_repository.dart';
import 'package:school_erp_app/src/features/academics/providers/academic_structure_provider.dart';
import 'package:school_erp_app/src/features/authentication/providers/auth_provider.dart';
import 'package:school_erp_app/src/shared/widgets/erp_empty_state.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';
import 'package:school_erp_app/src/shared/widgets/academic_class_dropdown.dart';
import 'package:school_erp_app/src/features/students/providers/admission_options_provider.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';

class SubjectGroupsPage extends ConsumerWidget {
  const SubjectGroupsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final groupsAsync = ref.watch(subjectGroupsProvider);
    return ErpPageScaffold(
      scrollBody: false,
      title: context.l10n.subjectGroupsTitle,
      subtitle: context.l10n.subjectGroupsSubtitle,
      showBack: true,
      actions: [
        FilledButton.icon(
          onPressed: () => _create(context, ref),
          icon: const Icon(Icons.add, size: 18),
          label: Text(context.l10n.subjectGroupsAddGroup),
        ),
      ],
      child: groupsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErpEmptyState(title: context.l10n.error, error: e, icon: Icons.error_outline),
        data: (groups) {
          if (groups.isEmpty) {
            return ErpEmptyState(
              title: context.l10n.subjectGroupsEmptyTitle,
              message: context.l10n.subjectGroupsEmptyMessage,
              icon: Icons.category_outlined,
            );
          }
          return ListView.separated(
            itemCount: groups.length,
            separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.sm),
            itemBuilder: (_, i) {
              final g = groups[i];
              final id = g['id'] as String? ?? '';
              return Card(
                child: ListTile(
                  title: Text('${g['name'] ?? g['label'] ?? context.l10n.subjectGroupsGroupFallback}'),
                  subtitle: Text(context.l10n.subjectGroupsClassSubjects('${g['className'] ?? ''}', (g['subjects'] as List?)?.length ?? 0)),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline),
                    onPressed: id.isEmpty ? null : () => _delete(context, ref, id),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Future<void> _create(BuildContext context, WidgetRef ref) async {
    final nameCtrl = TextEditingController();
    final subjectsCtrl = TextEditingController();
    String? className;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => Consumer(
        builder: (ctx, ref, _) {
          className ??= ref.read(academicClassOptionsProvider).firstOrNull;
          return StatefulBuilder(
            builder: (ctx, setLocal) => AlertDialog(
              title: Text(context.l10n.subjectGroupsNewTitle),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(controller: nameCtrl, decoration: InputDecoration(labelText: context.l10n.subjectGroupsGroupName)),
                  AcademicClassDropdown(
                    value: className,
                    onChanged: (v) => setLocal(() => className = v),
                  ),
                  TextField(
                    controller: subjectsCtrl,
                    decoration: InputDecoration(labelText: context.l10n.subjectGroupsSubjectsComma),
                  ),
                ],
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(ctx), child: Text(context.l10n.cancel)),
                FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(context.l10n.save)),
              ],
            ),
          );
        },
      ),
    );
    if (ok != true) {
      nameCtrl.dispose();
      subjectsCtrl.dispose();
      return;
    }
    final role = ref.read(authSessionProvider)?.primaryRoleCode ?? UserRole.academicMaster.name;
    final subjects = subjectsCtrl.text.split(',').map((s) => s.trim()).where((s) => s.isNotEmpty).toList();
    try {
      await ref.read(academicStructureRepositoryProvider).createSubjectGroup(
            body: {
              'name': nameCtrl.text.trim(),
              'className': className ?? '',
              'subjects': subjects,
            },
            roleHeader: role,
          );
      ref.invalidate(subjectGroupsProvider);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.subjectGroupsCreated)));
      }
    } catch (e) {
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.failedWithError('$e'))));
    } finally {
      nameCtrl.dispose();
      subjectsCtrl.dispose();
    }
  }

  Future<void> _delete(BuildContext context, WidgetRef ref, String id) async {
    final role = ref.read(authSessionProvider)?.primaryRoleCode ?? UserRole.academicMaster.name;
    try {
      await ref.read(academicStructureRepositoryProvider).deleteSubjectGroup(id: id, roleHeader: role);
      ref.invalidate(subjectGroupsProvider);
    } catch (e) {
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.failedWithError('$e'))));
    }
  }
}
