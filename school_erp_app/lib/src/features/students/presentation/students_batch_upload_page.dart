import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/features/authentication/providers/auth_provider.dart';
import 'package:school_erp_app/src/features/students/data/student_repository.dart';
import 'package:school_erp_app/src/shared/utils/file_download.dart';
import 'package:school_erp_app/src/shared/widgets/erp_page_scaffold.dart';
import 'package:school_erp_app/src/shared/widgets/erp_section_card.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';

class StudentsBatchUploadPage extends ConsumerStatefulWidget {
  const StudentsBatchUploadPage({super.key});

  @override
  ConsumerState<StudentsBatchUploadPage> createState() => _StudentsBatchUploadPageState();
}

class _StudentsBatchUploadPageState extends ConsumerState<StudentsBatchUploadPage> {
  bool _downloading = false;
  bool _uploading = false;
  String? _selectedFileName;
  Map<String, dynamic>? _result;

  Future<void> _downloadTemplate() async {
    final session = ref.read(authSessionProvider);
    if (session == null) return;
    setState(() {
      _downloading = true;
      _result = null;
    });
    try {
      final bytes = await ref.read(studentRepositoryProvider).downloadBatchRegistrationTemplate(
            roleHeader: session.primaryRoleCode,
          );
      downloadFile(
        bytes: bytes,
        filename: 'student_batch_registration_template.xlsx',
        mimeType: 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.batchTemplateDownloaded)),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.downloadFailedWithError('$e'))),
        );
      }
    } finally {
      if (mounted) setState(() => _downloading = false);
    }
  }

  Future<void> _pickAndUpload() async {
    final session = ref.read(authSessionProvider);
    if (session == null) return;

    final picked = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['xlsx'],
      withData: true,
    );
    if (picked == null || picked.files.isEmpty) return;

    final file = picked.files.first;
    final bytes = file.bytes;
    if (bytes == null || bytes.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.couldNotReadSelectedFile)),
        );
      }
      return;
    }

    setState(() {
      _uploading = true;
      _selectedFileName = file.name;
      _result = null;
    });

    try {
      final result = await ref.read(studentRepositoryProvider).uploadBatchRegistration(
            fileBase64: base64Encode(bytes),
            roleHeader: session.primaryRoleCode,
          );
      if (mounted) {
        setState(() => _result = result);
        final created = result['created'] as int? ?? 0;
        final failed = result['failed'] as int? ?? 0;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.batchImportFinished(created, failed))),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.uploadFailedWithError('$e'))),
        );
      }
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final created = _result?['created'] as int? ?? 0;
    final failed = _result?['failed'] as int? ?? 0;
    final skipped = _result?['skipped'] as int? ?? 0;
    final errors = (_result?['errors'] as List<dynamic>? ?? [])
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();
    final items = (_result?['items'] as List<dynamic>? ?? [])
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();

    return ErpPageScaffold(
      title: l10n.batchRegistration,
      subtitle: l10n.batchRegistrationSubtitle,
      showBack: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ErpSectionCard(
            title: l10n.batchStepDownloadTemplate,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.batchDownloadTemplateHelp),
                const SizedBox(height: AppSpacing.md),
                FilledButton.icon(
                  onPressed: _downloading ? null : _downloadTemplate,
                  icon: _downloading
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.download_outlined),
                  label: Text(_downloading ? l10n.downloading : l10n.downloadExcelTemplate),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          ErpSectionCard(
            title: l10n.batchStepUploadCompletedFile,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.batchUploadHelp),
                if (_selectedFileName != null) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Text(l10n.selectedFileLabel(_selectedFileName!), style: Theme.of(context).textTheme.bodySmall),
                ],
                const SizedBox(height: AppSpacing.md),
                FilledButton.tonalIcon(
                  onPressed: _uploading ? null : _pickAndUpload,
                  icon: _uploading
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.upload_file_outlined),
                  label: Text(_uploading ? l10n.uploading : l10n.chooseXlsxAndUpload),
                ),
              ],
            ),
          ),
          if (_result != null) ...[
            const SizedBox(height: AppSpacing.md),
            ErpSectionCard(
              title: l10n.importSummary,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _SummaryChip(label: l10n.createdCount(created), color: scheme.primaryContainer),
                      _SummaryChip(label: l10n.failedCount(failed), color: scheme.errorContainer),
                      _SummaryChip(label: l10n.skippedCount(skipped), color: scheme.surfaceContainerHighest),
                    ],
                  ),
                  if (items.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.md),
                    Text(l10n.registeredStudents, style: Theme.of(context).textTheme.titleSmall),
                    const SizedBox(height: AppSpacing.sm),
                    ...items.map(
                      (item) {
                        final status = '${item['studentStatus'] ?? 'ACTIVE'}';
                        final parentStatus = '${item['parentAccountStatus'] ?? ''}';
                        final studentAcct = '${item['studentAccountStatus'] ?? ''}';
                        final invoices = item['invoicesCreated'] ?? 0;
                        final details = <String>[
                          '${item['admissionNo']} · ${item['className']} ${item['streamName']}',
                          'Status: $status',
                          if (parentStatus.isNotEmpty && parentStatus != 'skipped_no_email') 'Parent login: $parentStatus',
                          if (studentAcct.isNotEmpty && studentAcct != 'skipped_no_email') 'Student login: $studentAcct',
                          if ((invoices is num && invoices > 0)) 'Invoices: $invoices',
                        ];
                        return ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: const Icon(Icons.person_outline),
                          title: Text(item['fullName'] as String? ?? ''),
                          subtitle: Text(details.join(' · ')),
                          isThreeLine: true,
                          trailing: IconButton(
                            icon: const Icon(Icons.open_in_new),
                            onPressed: () => context.go('/students/${item['id']}'),
                          ),
                        );
                      },
                    ),
                  ],
                  if (errors.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.md),
                    Text(l10n.errors, style: Theme.of(context).textTheme.titleSmall),
                    const SizedBox(height: AppSpacing.sm),
                    ...errors.map(
                      (error) => ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: Icon(Icons.error_outline, color: scheme.error),
                        title: Text(l10n.rowLabel('${error['row']}')),
                        subtitle: Text(error['message'] as String? ?? ''),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _SummaryChip extends StatelessWidget {
  const _SummaryChip({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Chip(
      label: Text(label),
      backgroundColor: color,
      visualDensity: VisualDensity.compact,
    );
  }
}
