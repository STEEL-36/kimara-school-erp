import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:file_picker/file_picker.dart';
import 'package:school_erp_app/src/core/l10n/l10n_extensions.dart';
import 'package:school_erp_app/src/shared/import/csv_import_parser.dart';
import 'package:school_erp_app/src/shared/utils/file_download.dart';
import 'package:school_erp_app/src/shared/widgets/erp_section_card.dart';
import 'package:school_erp_app/src/theme/app_spacing.dart';

typedef ImportRowValidator = String? Function(Map<String, String> row, int index);
typedef ImportRowExecutor = Future<String?> Function(Map<String, String> row, int index);
typedef ImportRollback = Future<void> Function(List<String> createdIds);

/// Reusable CSV import panel: template, preview, validate, import, rollback.
class CsvImportPanel extends StatefulWidget {
  const CsvImportPanel({
    super.key,
    required this.title,
    required this.description,
    required this.templateHeaders,
    required this.sampleRows,
    required this.validateRow,
    required this.importRow,
    this.rollback,
    this.supportsExcel = false,
  });

  final String title;
  final String description;
  final List<String> templateHeaders;
  final List<List<String>> sampleRows;
  final ImportRowValidator validateRow;
  final ImportRowExecutor importRow;
  final ImportRollback? rollback;
  final bool supportsExcel;

  @override
  State<CsvImportPanel> createState() => _CsvImportPanelState();
}

class _CsvImportPanelState extends State<CsvImportPanel> {
  List<Map<String, String>> _preview = [];
  final _errors = <String>[];
  final _createdIds = <String>[];
  var _importing = false;
  var _imported = 0;
  var _failed = 0;

  Future<void> _pickFile() async {
    final picked = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: widget.supportsExcel ? ['csv', 'xlsx'] : ['csv'],
      withData: true,
    );
    if (picked == null || picked.files.isEmpty) return;
    final bytes = picked.files.first.bytes;
    if (bytes == null) return;

    if (picked.files.first.extension == 'xlsx') {
      if (!mounted) return;
      setState(() {
        _errors.add(context.l10n.impExcelUseBatch);
        _preview = [];
      });
      return;
    }

    final text = String.fromCharCodes(bytes);
    if (!mounted) return;
    setState(() {
      _preview = CsvImportParser.parse(text);
      _errors.clear();
      _imported = 0;
      _failed = 0;
      _createdIds.clear();
      for (var i = 0; i < _preview.length; i++) {
        final err = widget.validateRow(_preview[i], i + 2);
        if (err != null) _errors.add(context.l10n.impRowError(i + 2, err));
      }
    });
  }

  Future<void> _runImport() async {
    if (_preview.isEmpty || _errors.isNotEmpty) return;
    setState(() => _importing = true);
    var ok = 0;
    var fail = 0;
    final ids = <String>[];
    final runtimeErrors = <String>[];

    for (var i = 0; i < _preview.length; i++) {
      try {
        final id = await widget.importRow(_preview[i], i + 2);
        if (id != null && id.isNotEmpty) ids.add(id);
        ok++;
      } catch (e) {
        fail++;
        if (mounted) runtimeErrors.add(context.l10n.impRowError(i + 2, '$e'));
      }
    }

    if (mounted) {
      setState(() {
        _importing = false;
        _imported = ok;
        _failed = fail;
        _createdIds.addAll(ids);
        _errors.addAll(runtimeErrors);
      });
    }
  }

  Future<void> _rollback() async {
    if (widget.rollback == null || _createdIds.isEmpty) return;
    await widget.rollback!(_createdIds);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.impRollbackAttempted)));
      setState(() => _createdIds.clear());
    }
  }

  void _copyTemplate() {
    final csv = CsvImportParser.templateCsv(widget.templateHeaders, widget.sampleRows);
    Clipboard.setData(ClipboardData(text: csv));
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.impTemplateCopied)));
  }

  void _downloadTemplate() {
    final csv = CsvImportParser.templateCsv(widget.templateHeaders, widget.sampleRows);
    final slug = widget.title.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '_').replaceAll(RegExp(r'^_|_$'), '');
    downloadFile(
      bytes: utf8.encode(csv),
      filename: '${slug.isEmpty ? 'import' : slug}_template.csv',
      mimeType: 'text/csv',
    );
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.impTemplateDownloaded)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ErpSectionCard(
      title: widget.title,
      subtitle: widget.description,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              OutlinedButton.icon(onPressed: _downloadTemplate, icon: const Icon(Icons.download_outlined, size: 18), label: Text(l10n.impDownloadTemplate)),
              OutlinedButton.icon(onPressed: _copyTemplate, icon: const Icon(Icons.copy_outlined, size: 18), label: Text(l10n.impCopyTemplate)),
              FilledButton.tonalIcon(onPressed: _pickFile, icon: const Icon(Icons.upload_file_outlined, size: 18), label: Text(l10n.impSelectCsv)),
              if (_preview.isNotEmpty && _errors.isEmpty)
                FilledButton.icon(
                  onPressed: _importing ? null : _runImport,
                  icon: _importing
                      ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                      : const Icon(Icons.cloud_upload_outlined, size: 18),
                  label: Text(_importing ? l10n.impImporting : l10n.impImportRows(_preview.length)),
                ),
              if (widget.rollback != null && _createdIds.isNotEmpty)
                OutlinedButton(onPressed: _rollback, child: Text(l10n.impRollbackBatch)),
            ],
          ),
          if (_preview.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.md),
            Text(l10n.impPreviewSummary(_preview.length, _errors.length), style: Theme.of(context).textTheme.bodySmall),
            if (_imported > 0 || _failed > 0)
              Text(l10n.impResultSummary(_imported, _failed), style: Theme.of(context).textTheme.bodyMedium),
          ],
          if (_errors.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.sm),
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.errorContainer.withValues(alpha: 0.4),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.impErrorReport, style: Theme.of(context).textTheme.titleSmall),
                  const SizedBox(height: 8),
                  for (final e in _errors.take(20)) Text('• $e', style: Theme.of(context).textTheme.bodySmall),
                  if (_errors.length > 20) Text(l10n.impMoreErrors(_errors.length - 20)),
                ],
              ),
            ),
          ],
          if (_preview.isNotEmpty && _errors.isEmpty) ...[
            const SizedBox(height: AppSpacing.md),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                columns: [for (final h in widget.templateHeaders) DataColumn(label: Text(h))],
                rows: [
                  for (final row in _preview.take(5))
                    DataRow(cells: [for (final h in widget.templateHeaders) DataCell(Text(row[h] ?? ''))]),
                ],
              ),
            ),
            if (_preview.length > 5) Text(l10n.impShowingFirstRows(_preview.length)),
          ],
        ],
      ),
    );
  }
}
