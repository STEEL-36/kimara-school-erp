import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/shared/utils/file_download.dart';
import 'package:school_erp_app/src/core/auth/user_role.dart';
import 'package:school_erp_app/src/features/academics/data/academic_structure_repository.dart';
import 'package:school_erp_app/src/features/academics/domain/report_card.dart';
import 'package:school_erp_app/src/features/academics/providers/academic_structure_provider.dart';
import 'package:school_erp_app/src/features/authentication/providers/auth_provider.dart';
import 'package:school_erp_app/src/shared/widgets/erp_empty_state.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';
import 'package:school_erp_app/src/shared/widgets/academic_class_dropdown.dart';
import 'package:school_erp_app/src/features/students/providers/admission_options_provider.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';

class ReportCardsPage extends ConsumerWidget {
  const ReportCardsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cardsAsync = ref.watch(reportCardsProvider);
    return ErpPageScaffold(
      scrollBody: false,
      title: context.l10n.reportCardsTitle,
      subtitle: context.l10n.reportCardsSubtitle,
      showBack: true,
      actions: [
        OutlinedButton.icon(
          onPressed: () => _exportClass(context, ref),
          icon: const Icon(Icons.download_outlined, size: 18),
          label: Text(context.l10n.reportCardsExportClassPdf),
        ),
        FilledButton.icon(
          onPressed: () => _generate(context, ref),
          icon: const Icon(Icons.description_outlined, size: 18),
          label: Text(context.l10n.resultProcessingGenerate),
        ),
      ],
      child: cardsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErpEmptyState(title: context.l10n.error, error: e, icon: Icons.error_outline),
        data: (cards) {
          final draftCount = cards.where((c) => c.status == 'DRAFT').length;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (draftCount > 0)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.md),
                  child: OutlinedButton.icon(
                    onPressed: () => _submitAllDrafts(context, ref),
                    icon: const Icon(Icons.send_outlined, size: 18),
                    label: Text(context.l10n.reportCardsSubmitDrafts(draftCount)),
                  ),
                ),
              Expanded(
                child: ListView.separated(
                  itemCount: cards.length,
                  separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.sm),
                  itemBuilder: (_, i) => _ReportCardTile(card: cards[i]),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _generate(BuildContext context, WidgetRef ref) async {
    final termController = TextEditingController(text: 'Term I');
    String? className;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => Consumer(
        builder: (ctx, ref, _) {
          className ??= ref.read(academicClassOptionsProvider).firstOrNull;
          return StatefulBuilder(
            builder: (ctx, setLocal) => AlertDialog(
              title: Text(context.l10n.reportCardsGenerateDialogTitle),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AcademicClassDropdown(
                    value: className,
                    onChanged: (v) => setLocal(() => className = v),
                  ),
                  TextField(controller: termController, decoration: InputDecoration(labelText: context.l10n.marksApprovalTerm)),
                ],
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(context.l10n.cancel)),
                FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(context.l10n.resultProcessingGenerate)),
              ],
            ),
          );
        },
      ),
    );
    if (confirmed != true || (className ?? '').trim().isEmpty) return;
    final role = ref.read(authSessionProvider)?.primaryRoleCode ?? UserRole.academicMaster.name;
    try {
      await ref.read(academicStructureRepositoryProvider).generateReportCards(
            className: className!.trim(),
            term: termController.text.trim(),
            roleHeader: role,
          );
      ref.invalidate(reportCardsProvider);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.reportCardsGeneratedMessage)),
        );
      }
    } catch (e) {
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.failedWithError('$e'))));
    }
  }

  Future<void> _exportClass(BuildContext context, WidgetRef ref) async {
    final termController = TextEditingController(text: 'Term I');
    String? className;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => Consumer(
        builder: (ctx, ref, _) {
          className ??= ref.read(academicClassOptionsProvider).firstOrNull;
          return StatefulBuilder(
            builder: (ctx, setLocal) => AlertDialog(
              title: Text(context.l10n.reportCardsExportDialogTitle),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AcademicClassDropdown(
                    value: className,
                    onChanged: (v) => setLocal(() => className = v),
                  ),
                  TextField(controller: termController, decoration: InputDecoration(labelText: context.l10n.reportCardsTermOptional)),
                ],
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(context.l10n.cancel)),
                FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(context.l10n.reportCardsExportPdf)),
              ],
            ),
          );
        },
      ),
    );
    if (confirmed != true || (className ?? '').trim().isEmpty) return;
    final role = ref.read(authSessionProvider)?.primaryRoleCode ?? UserRole.academicMaster.name;
    try {
      final result = await ref.read(academicStructureRepositoryProvider).exportClassReportCards(
            className: className!.trim(),
            term: termController.text.trim(),
            roleHeader: role,
          );
      final contentBase64 = result['contentBase64'] as String?;
      if (contentBase64 != null && contentBase64.isNotEmpty) {
        downloadFile(
          bytes: base64Decode(contentBase64),
          filename: result['fileName'] as String? ?? 'class-report-cards.pdf',
          mimeType: result['contentType'] as String? ?? 'application/pdf',
        );
      }
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.reportCardsClassExported)));
      }
    } catch (e) {
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.failedWithError('$e'))));
    }
  }

  Future<void> _submitAllDrafts(BuildContext context, WidgetRef ref) async {
    final role = ref.read(authSessionProvider)?.primaryRoleCode ?? UserRole.academicMaster.name;
    try {
      final items = await ref.read(academicStructureRepositoryProvider).submitAllReportCardsForRelease(roleHeader: role);
      ref.invalidate(reportCardsProvider);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.reportCardsSentForApproval(items.length))),
        );
      }
    } catch (e) {
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.failedWithError('$e'))));
    }
  }
}

class _ReportCardTile extends ConsumerWidget {
  const _ReportCardTile({required this.card});
  final ReportCard card;

  Color _statusColor(BuildContext context) {
    return switch (card.status) {
      'DRAFT' => Theme.of(context).colorScheme.outline,
      'PENDING_HEADMASTER' => Colors.orange.shade800,
      'PUBLISHED' => Colors.green.shade800,
      _ => Theme.of(context).colorScheme.primary,
    };
  }

  String _statusLabel(BuildContext context) {
    return switch (card.status) {
      'PENDING_HEADMASTER' => context.l10n.reportCardsAwaitingHeadmaster,
      'PUBLISHED' => context.l10n.reportCardsReleasedToParents,
      _ => card.status,
    };
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Card(
      child: ListTile(
        title: Text(card.studentName),
        subtitle: Text(context.l10n.reportCardsRowSubtitle(card.className, card.term, '${card.average}', card.grade, card.position)),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.picture_as_pdf_outlined),
          tooltip: context.l10n.reportCardsExportPdf,
              onPressed: () => _exportPdf(context, ref),
            ),
            Chip(label: Text(_statusLabel(context)), backgroundColor: _statusColor(context).withValues(alpha: 0.12)),
            if (card.status == 'DRAFT')
              IconButton(
                icon: const Icon(Icons.send_outlined),
                tooltip: context.l10n.reportCardsSubmitForHeadmasterApproval,
                onPressed: () => _submit(context, ref),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _exportPdf(BuildContext context, WidgetRef ref) async {
    final role = ref.read(authSessionProvider)?.primaryRoleCode ?? UserRole.academicMaster.name;
    try {
      final result = await ref.read(academicStructureRepositoryProvider).exportReportCard(
            id: card.id,
            roleHeader: role,
            format: 'pdf',
          );
      final contentBase64 = result['contentBase64'] as String?;
      if (contentBase64 != null && contentBase64.isNotEmpty) {
        downloadFile(
          bytes: base64Decode(contentBase64),
          filename: result['fileName'] as String? ?? 'report-card.pdf',
          mimeType: result['contentType'] as String? ?? 'application/pdf',
        );
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.reportCardsPdfDownloaded)));
        }
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.failedWithError('$e'))));
      }
    }
  }

  Future<void> _submit(BuildContext context, WidgetRef ref) async {
    final role = ref.read(authSessionProvider)?.primaryRoleCode ?? UserRole.academicMaster.name;
    await ref.read(academicStructureRepositoryProvider).publishReportCard(id: card.id, roleHeader: role);
    ref.invalidate(reportCardsProvider);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.reportCardsStudentSentForApproval(card.studentName))),
      );
    }
  }
}
