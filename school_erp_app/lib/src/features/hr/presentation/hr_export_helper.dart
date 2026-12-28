import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:school_erp_app/src/features/hr/data/hr_repository.dart';
import 'package:school_erp_app/src/services/network/api_error_message.dart';
import 'package:school_erp_app/src/shared/utils/file_download.dart';

const hrExportFormats = [
  ('pdf', 'PDF'),
  ('docx', 'Word (DOCX)'),
  ('excel', 'Excel (XLSX)'),
];

Future<void> _downloadExportResult(BuildContext context, Map<String, dynamic> result) async {
  final fileName = result['fileName'] as String? ?? 'export';
  final contentBase64 = result['contentBase64'] as String?;
  final content = result['content'] as String?;

  if (contentBase64 != null && contentBase64.isNotEmpty) {
    final bytes = base64Decode(contentBase64);
    downloadFile(
      bytes: bytes,
      filename: fileName,
      mimeType: result['contentType'] as String? ?? 'application/octet-stream',
    );
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Downloaded $fileName')));
    }
    return;
  }

  if (content != null && content.isNotEmpty) {
    await Clipboard.setData(ClipboardData(text: content));
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$fileName copied to clipboard')));
    }
    return;
  }

  if (context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Exported $fileName')));
  }
}

void _showExportError(BuildContext context, Object error) {
  if (!context.mounted) return;
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text('Export failed: ${apiErrorMessage(error)}')),
  );
}

Future<void> exportHrReport(
  WidgetRef ref,
  BuildContext context, {
  required String reportType,
  required String format,
}) async {
  try {
    final result = await ref.read(hrRepositoryProvider).exportReport(type: reportType, format: format);
    await _downloadExportResult(context, result);
  } catch (e) {
    _showExportError(context, e);
  }
}

Future<void> exportHrEmployee(
  WidgetRef ref,
  BuildContext context, {
  required String employeeId,
  required String format,
}) async {
  try {
    final result = await ref.read(hrRepositoryProvider).exportEmployee(employeeId, format: format);
    await _downloadExportResult(context, result);
  } catch (e) {
    _showExportError(context, e);
  }
}

Future<void> exportHrEmployees(
  WidgetRef ref,
  BuildContext context, {
  required String format,
  List<String>? employeeIds,
}) async {
  try {
    final result = await ref.read(hrRepositoryProvider).exportEmployees(format: format, employeeIds: employeeIds);
    await _downloadExportResult(context, result);
  } catch (e) {
    _showExportError(context, e);
  }
}

Future<void> showHrExportFormatMenu(
  BuildContext context, {
  required void Function(String format) onSelected,
  String title = 'Export as',
}) async {
  await showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (ctx) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Text(title, style: Theme.of(ctx).textTheme.titleMedium),
          ),
          for (final (value, label) in hrExportFormats)
            ListTile(
              leading: Icon(switch (value) {
                'pdf' => Icons.picture_as_pdf_outlined,
                'docx' => Icons.description_outlined,
                _ => Icons.table_chart_outlined,
              }),
              title: Text(label),
              onTap: () {
                Navigator.pop(ctx);
                onSelected(value);
              },
            ),
        ],
      ),
    ),
  );
}

Future<void> downloadHrPayslip(WidgetRef ref, BuildContext context, String payslipId) async {
  try {
    final result = await ref.read(hrRepositoryProvider).exportPayslip(payslipId);
    await _downloadExportResult(context, result);
  } catch (e) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Download failed: ${apiErrorMessage(e)}')),
      );
    }
  }
}
