import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/core/auth/user_role.dart';
import 'package:school_erp_app/src/features/academics/data/academic_structure_repository.dart';
import 'package:school_erp_app/src/features/academics/domain/timetable.dart';
import 'package:school_erp_app/src/features/academics/providers/academic_structure_provider.dart';
import 'package:school_erp_app/src/features/authentication/providers/auth_provider.dart';
import 'package:school_erp_app/src/shared/widgets/erp_empty_state.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';
import 'package:school_erp_app/src/shared/widgets/erp_section_card.dart';
import 'package:school_erp_app/src/theme/app_colors.dart';
import 'package:school_erp_app/src/shared/widgets/academic_class_dropdown.dart';
import 'package:school_erp_app/src/features/students/providers/admission_options_provider.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';

class TimetableBuilderPage extends ConsumerWidget {
  const TimetableBuilderPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final slotsAsync = ref.watch(timetableSlotsProvider);
    final conflictsAsync = ref.watch(timetableConflictsProvider);
    return ErpPageScaffold(
      scrollBody: false,
      title: context.l10n.timetableBuilderTitle,
      subtitle: context.l10n.timetableBuilderSubtitle,
      showBack: true,
      actions: [
        FilledButton.tonalIcon(
          onPressed: () => _publish(context, ref),
          icon: const Icon(Icons.publish, size: 18),
          label: Text(context.l10n.timetablePublish),
        ),
        FilledButton.icon(
          onPressed: () => _openAdd(context, ref),
          icon: const Icon(Icons.add, size: 18),
          label: Text(context.l10n.timetableAddSlot),
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          conflictsAsync.when(
            loading: () => const SizedBox.shrink(),
            error: (_, __) => const SizedBox.shrink(),
            data: (conflicts) {
              if (conflicts.isEmpty) return const SizedBox.shrink();
              return Container(
                margin: const EdgeInsets.only(bottom: AppSpacing.lg),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.danger.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.danger.withValues(alpha: 0.3)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(context.l10n.timetableConflictsDetected(conflicts.length), style: const TextStyle(color: AppColors.danger, fontWeight: FontWeight.w700)),
                    for (final c in conflicts) Text('• ${c.message}'),
                  ],
                ),
              );
            },
          ),
          Expanded(
            child: slotsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => ErpEmptyState(title: context.l10n.error, error: e, icon: Icons.error_outline),
              data: (slots) => ListView.separated(
                itemCount: slots.length,
                separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.md),
                itemBuilder: (_, i) => _SlotTile(slot: slots[i]),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _publish(BuildContext context, WidgetRef ref) async {
    final role = ref.read(authSessionProvider)?.primaryRoleCode ?? UserRole.academicMaster.name;
    try {
      await ref.read(academicStructureRepositoryProvider).publishTimetable(roleHeader: role);
      ref.invalidate(timetableSlotsProvider);
      ref.invalidate(timetableConflictsProvider);
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.timetablePublished)));
    } catch (e) {
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.failedWithError('$e'))));
    }
  }

  Future<void> _openAdd(BuildContext context, WidgetRef ref) async {
    final ok = await showDialog<bool>(context: context, builder: (_) => const _AddSlotDialog());
    if (ok == true) {
      ref.invalidate(timetableSlotsProvider);
      ref.invalidate(timetableConflictsProvider);
    }
  }
}

class _SlotTile extends ConsumerWidget {
  const _SlotTile({required this.slot});
  final TimetableSlot slot;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ErpSectionCard(
      title: context.l10n.subjectTeacherDayPeriod(slot.day, '${slot.period}'),
      subtitle: '${slot.className} · ${slot.subject}',
      trailing: Chip(label: Text(slot.status)),
      child: Row(
        children: [
          Expanded(child: Text('${slot.teacher} · ${slot.room}')),
          if (slot.status == 'DRAFT')
            TextButton(onPressed: () => _approve(context, ref), child: Text(context.l10n.reportCardsSubmitForHeadmasterApproval)),
        ],
      ),
    );
  }

  Future<void> _approve(BuildContext context, WidgetRef ref) async {
    final role = ref.read(authSessionProvider)?.primaryRoleCode ?? UserRole.academicMaster.name;
    await ref.read(academicStructureRepositoryProvider).approveTimetableSlot(id: slot.id, roleHeader: role);
    ref.invalidate(timetableSlotsProvider);
    ref.invalidate(timetableConflictsProvider);
  }
}

class _AddSlotDialog extends ConsumerStatefulWidget {
  const _AddSlotDialog();
  @override
  ConsumerState<_AddSlotDialog> createState() => _AddSlotDialogState();
}

class _AddSlotDialogState extends ConsumerState<_AddSlotDialog> {
  String _day = 'Monday';
  int _period = 1;
  String? _className;
  final _subjectCtrl = TextEditingController();
  final _teacherCtrl = TextEditingController();
  final _roomCtrl = TextEditingController();

  @override
  void dispose() {
    _subjectCtrl.dispose();
    _teacherCtrl.dispose();
    _roomCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    _className ??= ref.watch(academicClassOptionsProvider).firstOrNull;
    final weekdays = [
      ('Monday', l10n.ttbMonday),
      ('Tuesday', l10n.ttbTuesday),
      ('Wednesday', l10n.ttbWednesday),
      ('Thursday', l10n.ttbThursday),
      ('Friday', l10n.ttbFriday),
    ];
    return AlertDialog(
      title: Text(l10n.timetableAddSlotDialogTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          DropdownButtonFormField<String>(
            initialValue: _day,
            items: weekdays.map((d) => DropdownMenuItem(value: d.$1, child: Text(d.$2))).toList(),
            onChanged: (v) => setState(() => _day = v ?? _day),
          ),
          DropdownButtonFormField<int>(
            initialValue: _period,
            items: List.generate(8, (i) => DropdownMenuItem(value: i + 1, child: Text(l10n.timetablePeriod(i + 1)))),
            onChanged: (v) => setState(() => _period = v ?? _period),
          ),
          AcademicClassDropdown(
            value: _className,
            onChanged: (v) => setState(() => _className = v),
          ),
          TextField(controller: _subjectCtrl, decoration: InputDecoration(labelText: l10n.hmSubject)),
          TextField(controller: _teacherCtrl, decoration: InputDecoration(labelText: l10n.teacherAllocationTeacher)),
          TextField(controller: _roomCtrl, decoration: InputDecoration(labelText: l10n.student360Room)),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.cancel)),
        FilledButton(onPressed: _save, child: Text(l10n.add)),
      ],
    );
  }

  Future<void> _save() async {
    final role = ref.read(authSessionProvider)?.primaryRoleCode ?? UserRole.academicMaster.name;
    await ref.read(academicStructureRepositoryProvider).createTimetableSlot(
          body: {
            'day': _day,
            'period': _period,
            'className': _className ?? '',
            'subject': _subjectCtrl.text.trim(),
            'teacher': _teacherCtrl.text.trim(),
            'room': _roomCtrl.text.trim(),
          },
          roleHeader: role,
        );
    if (mounted) Navigator.pop(context, true);
  }
}
