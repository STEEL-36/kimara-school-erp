import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/features/parent/providers/parent_provider.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';

class ParentChildSelector extends StatelessWidget {
  const ParentChildSelector({super.key, required this.children, required this.selectedId, required this.onChanged});

  final List<Map<String, dynamic>> children;
  final String selectedId;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Text(
            l10n.parentSelectChild,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
        ),
        DropdownButtonFormField<String>(
          initialValue: selectedId,
          isExpanded: true,
          decoration: const InputDecoration(
            border: OutlineInputBorder(),
            contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          ),
          items: [
            for (final c in children)
              DropdownMenuItem(
                value: c['id'] as String,
                child: Text('${c['fullName']} (${c['classLabel'] ?? c['className']})'),
              ),
          ],
          onChanged: (v) {
            if (v != null) onChanged(v);
          },
        ),
      ],
    );
  }
}

/// Resolves selected student id for sub-pages.
String? useParentStudentId(WidgetRef ref) {
  final selected = ref.watch(selectedParentStudentIdProvider);
  if (selected != null) return selected;
  final children = ref.watch(parentChildrenProvider).valueOrNull;
  if (children != null && children.isNotEmpty) return children.first['id'] as String?;
  return null;
}

class ParentStudentScope extends ConsumerWidget {
  const ParentStudentScope({super.key, required this.builder});

  final Widget Function(BuildContext context, WidgetRef ref, String studentId) builder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final childrenAsync = ref.watch(parentChildrenProvider);
    return childrenAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text(l10n.parentCouldNotLoadChildren('$e'))),
      data: (children) {
        if (children.isEmpty) return Center(child: Text(l10n.parentNoLinkedStudents));
        final selected = ref.watch(selectedParentStudentIdProvider) ?? children.first['id'] as String;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (children.length > 1) ...[
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.lg),
                child: ParentChildSelector(
                  children: children,
                  selectedId: selected,
                  onChanged: (id) => ref.read(selectedParentStudentIdProvider.notifier).state = id,
                ),
              ),
            ],
            Expanded(child: builder(context, ref, selected)),
          ],
        );
      },
    );
  }
}
