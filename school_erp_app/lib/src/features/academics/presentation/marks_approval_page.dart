import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/core/auth/user_role.dart';
import 'package:school_erp_app/src/features/academics/data/academic_structure_repository.dart';
import 'package:school_erp_app/src/features/academics/domain/mark_sheet.dart';
import 'package:school_erp_app/src/features/academics/providers/academic_structure_provider.dart';
import 'package:school_erp_app/src/features/authentication/providers/auth_provider.dart';
import 'package:school_erp_app/src/shared/widgets/erp_empty_state.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';
import 'package:school_erp_app/src/shared/widgets/erp_section_card.dart';
import 'package:school_erp_app/src/theme/app_colors.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';
import 'package:school_erp_app/src/theme/sis_theme.dart';
import 'package:school_erp_app/src/shared/widgets/academic_class_dropdown.dart';

/// Marks approval — HOD (academicStaff) then Academic Master.
class MarksApprovalPage extends ConsumerStatefulWidget {
  const MarksApprovalPage({super.key});

  @override
  ConsumerState<MarksApprovalPage> createState() => _MarksApprovalPageState();
}

class _MarksApprovalPageState extends ConsumerState<MarksApprovalPage> {
  String? _academicYear;
  String? _term;
  String? _className;
  String? _streamName;
  String? _subject;
  String? _teacherName;

  MarkApprovalFilters get _filters => (
        academicYear: _academicYear,
        term: _term,
        className: _className,
        streamName: _streamName,
        subject: _subject,
        teacherName: _teacherName,
      );

  bool get _isHodQueue {
    final role = ref.read(authSessionProvider)?.primaryRoleCode;
    return role == UserRole.academicStaff.name;
  }

  @override
  Widget build(BuildContext context) {
    final isHod = _isHodQueue;
    final pendingAsync = isHod
        ? ref.watch(pendingHodMarkApprovalsProvider(_filters))
        : ref.watch(pendingMarkApprovalsProvider(_filters));

    return ErpPageScaffold(
      title: isHod ? context.l10n.marksApprovalHodTitle : context.l10n.marksApprovalTitle,
      subtitle: isHod ? context.l10n.marksApprovalHodSubtitle : context.l10n.marksApprovalSubtitle,
      showBack: true,
      scrollBody: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _FilterBar(
            academicYear: _academicYear,
            term: _term,
            className: _className,
            streamName: _streamName,
            subject: _subject,
            teacherName: _teacherName,
            onChanged: (f) => setState(() {
              _academicYear = f.academicYear;
              _term = f.term;
              _className = f.className;
              _streamName = f.streamName;
              _subject = f.subject;
              _teacherName = f.teacherName;
            }),
          ),
          const SizedBox(height: AppSpacing.lg),
          Expanded(
            child: pendingAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => ErpEmptyState(
                title: context.l10n.marksApprovalLoadFailed,
                error: e,
                icon: Icons.error_outline,
                action: FilledButton(onPressed: _invalidate, child: Text(context.l10n.retry)),
              ),
              data: (sheets) {
                if (sheets.isEmpty) {
                  return ErpEmptyState(
                    title: context.l10n.hmNoPendingApprovals,
                    message: isHod
                        ? 'Mark sheets awaiting HOD approval will appear here.'
                        : 'Mark sheets awaiting Academic Master approval will appear here.',
                    icon: Icons.task_alt_outlined,
                  );
                }
                return ListView.separated(
                  itemCount: sheets.length,
                  separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.lg),
                  itemBuilder: (context, index) => _MarkSheetCard(sheet: sheets[index], isHod: isHod, onAction: _invalidate),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void _invalidate() {
    if (_isHodQueue) {
      ref.invalidate(pendingHodMarkApprovalsProvider(_filters));
    } else {
      ref.invalidate(pendingMarkApprovalsProvider(_filters));
    }
  }
}

class _FilterBar extends ConsumerWidget {
  const _FilterBar({
    required this.academicYear,
    required this.term,
    required this.className,
    required this.streamName,
    required this.subject,
    required this.teacherName,
    required this.onChanged,
  });

  final String? academicYear;
  final String? term;
  final String? className;
  final String? streamName;
  final String? subject;
  final String? teacherName;
  final void Function(MarkApprovalFilters f) onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        SizedBox(
          width: 140,
          child: TextField(
            decoration: InputDecoration(labelText: context.l10n.marksApprovalYear, isDense: true),
            controller: TextEditingController(text: academicYear ?? ''),
            onChanged: (v) => onChanged((
              academicYear: v.isEmpty ? null : v,
              term: term,
              className: className,
              streamName: streamName,
              subject: subject,
              teacherName: teacherName,
            )),
          ),
        ),
        SizedBox(
          width: 120,
          child: TextField(
            decoration: InputDecoration(labelText: context.l10n.marksApprovalTerm, isDense: true),
            controller: TextEditingController(text: term ?? ''),
            onChanged: (v) => onChanged((
              academicYear: academicYear,
              term: v.isEmpty ? null : v,
              className: className,
              streamName: streamName,
              subject: subject,
              teacherName: teacherName,
            )),
          ),
        ),
        SizedBox(
          width: 140,
          child: AcademicClassDropdown(
            allowNull: true,
            nullLabel: context.l10n.hmAllClasses,
            value: className,
            isDense: true,
            onChanged: (v) => onChanged((
              academicYear: academicYear,
              term: term,
              className: v,
              streamName: streamName,
              subject: subject,
              teacherName: teacherName,
            )),
          ),
        ),
        SizedBox(
          width: 100,
          child: TextField(
            decoration: InputDecoration(labelText: context.l10n.hmStream, isDense: true),
            controller: TextEditingController(text: streamName ?? ''),
            onChanged: (v) => onChanged((
              academicYear: academicYear,
              term: term,
              className: className,
              streamName: v.isEmpty ? null : v,
              subject: subject,
              teacherName: teacherName,
            )),
          ),
        ),
        SizedBox(
          width: 140,
          child: TextField(
            decoration: InputDecoration(labelText: context.l10n.hmSubject, isDense: true),
            controller: TextEditingController(text: subject ?? ''),
            onChanged: (v) => onChanged((
              academicYear: academicYear,
              term: term,
              className: className,
              streamName: streamName,
              subject: v.isEmpty ? null : v,
              teacherName: teacherName,
            )),
          ),
        ),
        SizedBox(
          width: 140,
          child: TextField(
            decoration: InputDecoration(labelText: context.l10n.marksApprovalTeacher, isDense: true),
            controller: TextEditingController(text: teacherName ?? ''),
            onChanged: (v) => onChanged((
              academicYear: academicYear,
              term: term,
              className: className,
              streamName: streamName,
              subject: subject,
              teacherName: v.isEmpty ? null : v,
            )),
          ),
        ),
      ],
    );
  }
}

class _MarkSheetCard extends ConsumerWidget {
  const _MarkSheetCard({required this.sheet, required this.isHod, required this.onAction});
  final MarkSheet sheet;
  final bool isHod;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ErpSectionCard(
      title: '${sheet.subject} · ${sheet.className}',
      subtitle: '${sheet.examName} · ${sheet.term} · ${sheet.streamName.isNotEmpty ? '${sheet.className} ${sheet.streamName}' : sheet.className} · ${sheet.teacherName}',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (sheet.hasValidationErrors) ...[
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.danger.withValues(alpha: 0.1),
                borderRadius: SisTheme.radiusMd,
                border: Border.all(color: AppColors.danger.withValues(alpha: 0.3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(context.l10n.marksApprovalValidationErrors, style: const TextStyle(color: AppColors.danger, fontWeight: FontWeight.w600)),
                  for (final err in sheet.validationErrors) Text('• $err', style: TextStyle(color: context.sisTextPrimary)),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
          ],
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              headingRowHeight: 36,
              dataRowMinHeight: 36,
              dataRowMaxHeight: 44,
              columns: [
                DataColumn(label: Text(context.l10n.studentsColumnName)),
                DataColumn(label: Text(context.l10n.marksApprovalScore)),
                DataColumn(label: Text(context.l10n.marksApprovalMax)),
              ],
              rows: [
                for (final entry in sheet.entries)
                  DataRow(cells: [
                    DataCell(Text(entry.studentName)),
                    DataCell(Text(entry.score?.toStringAsFixed(0) ?? '—')),
                    DataCell(Text(entry.maxScore.toStringAsFixed(0))),
                  ]),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton.icon(
                onPressed: () => _returnForCorrection(context, ref),
                icon: const Icon(Icons.undo, size: 18),
                label: Text(context.l10n.marksApprovalReturn),
              ),
              const SizedBox(width: 8),
              TextButton.icon(
                onPressed: () => _reject(context, ref),
                icon: const Icon(Icons.close, size: 18),
                label: Text(context.l10n.hmReject),
              ),
              const SizedBox(width: 8),
              FilledButton.icon(
                onPressed: sheet.canApprove || (isHod && sheet.status == MarkSheetStatus.hodPending && !sheet.hasValidationErrors)
                    ? () => _approve(context, ref)
                    : null,
                icon: const Icon(Icons.check, size: 18),
                label: Text(isHod ? context.l10n.marksApprovalHodApprove : context.l10n.hmApprove),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _approve(BuildContext context, WidgetRef ref) async {
    final role = ref.read(authSessionProvider)?.primaryRoleCode ?? UserRole.academicMaster.name;
    final repo = ref.read(academicStructureRepositoryProvider);
    try {
      if (isHod) {
        await repo.hodApproveMarks(id: sheet.id, roleHeader: role);
      } else {
        await repo.approveMarks(id: sheet.id, roleHeader: role);
      }
      onAction();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.marksApproved(sheet.subject))));
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.failedWithError('$e'))));
      }
    }
  }

  Future<void> _returnForCorrection(BuildContext context, WidgetRef ref) async {
    final reasonCtrl = TextEditingController();
    final reason = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(context.l10n.marksApprovalReturnForCorrection),
        content: TextField(
          controller: reasonCtrl,
          decoration: InputDecoration(labelText: context.l10n.marksApprovalNotesForTeacher),
          maxLines: 3,
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(context.l10n.cancel)),
          FilledButton(onPressed: () => Navigator.pop(ctx, reasonCtrl.text.trim()), child: Text(context.l10n.marksApprovalReturn)),
        ],
      ),
    );
    reasonCtrl.dispose();
    if (reason == null) return;
    final role = ref.read(authSessionProvider)?.primaryRoleCode ?? UserRole.academicMaster.name;
    final repo = ref.read(academicStructureRepositoryProvider);
    try {
      if (isHod) {
        await repo.hodReturnMarks(id: sheet.id, reason: reason, roleHeader: role);
      } else {
        await repo.returnMarks(id: sheet.id, reason: reason, roleHeader: role);
      }
      onAction();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.marksApprovalReturned)));
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.failedWithError('$e'))));
      }
    }
  }

  Future<void> _reject(BuildContext context, WidgetRef ref) async {
    final reasonCtrl = TextEditingController();
    final reason = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(context.l10n.marksApprovalRejectMarks),
        content: TextField(
          controller: reasonCtrl,
          decoration: InputDecoration(labelText: context.l10n.marksApprovalReasonForRejection),
          maxLines: 3,
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(context.l10n.cancel)),
          FilledButton(onPressed: () => Navigator.pop(ctx, reasonCtrl.text.trim()), child: Text(context.l10n.hmReject)),
        ],
      ),
    );
    reasonCtrl.dispose();
    if (reason == null) return;
    final role = ref.read(authSessionProvider)?.primaryRoleCode ?? UserRole.academicMaster.name;
    final repo = ref.read(academicStructureRepositoryProvider);
    try {
      if (isHod) {
        await repo.hodRejectMarks(id: sheet.id, reason: reason, roleHeader: role);
      } else {
        await repo.rejectMarks(id: sheet.id, reason: reason, roleHeader: role);
      }
      onAction();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.marksApprovalRejected)));
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.failedWithError('$e'))));
      }
    }
  }
}
