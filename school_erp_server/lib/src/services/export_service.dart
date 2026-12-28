import 'dart:convert';

import 'package:excel/excel.dart';
import 'package:school_erp_server/src/services/export_letterhead.dart';
import 'package:school_erp_server/src/services/form_pdf.dart';
import 'package:school_erp_server/src/services/report_card_pdf.dart';
import 'package:school_erp_server/src/services/simple_pptx.dart';

class ExportService {
  ExportService({ExportLetterhead? letterhead}) : _letterhead = letterhead ?? ExportLetterhead.defaults();

  final ExportLetterhead _letterhead;

  Map<String, dynamic> workflowAudit({
    required List<Map<String, dynamic>> rows,
    required String format,
    ExportLetterhead? letterhead,
  }) {
    return _export(rows: rows, format: format, title: 'Workflow Audit', letterhead: letterhead);
  }

  Map<String, dynamic> executiveReport({
    required String title,
    required List<Map<String, dynamic>> rows,
    required String format,
    ExportLetterhead? letterhead,
  }) {
    return _export(rows: rows, format: format, title: title, letterhead: letterhead);
  }

  Map<String, dynamic> reportCardPdf(ReportCardPdfData data) {
    final bytes = ReportCardPdf(data).build();
    return {
      'format': 'pdf',
      'fileName': 'report-card-${reportCardFileSlug(data.card.studentName)}.pdf',
      'contentType': 'application/pdf',
      'contentBase64': pdfToBase64(bytes),
    };
  }

  Map<String, dynamic> reportCardsBookletPdf({
    required List<ReportCardPdfData> cards,
    required String className,
    String format = 'pdf',
  }) {
    final normalized = format.toLowerCase();
    if (normalized != 'pdf') {
      return _export(
        rows: cards
            .map(
              (c) => {
                'student': c.card.studentName,
                'class': c.card.className,
                'stream': c.card.streamName,
                'term': c.card.term,
                'average': c.card.average,
                'grade': c.card.grade,
                'position': c.card.position,
              },
            )
            .toList(),
        format: format,
        title: 'Class report cards — $className',
      );
    }
    final bytes = ReportCardPdf.buildBooklet(cards);
    return {
      'format': 'pdf',
      'fileName': 'report-cards-${reportCardFileSlug(className)}.pdf',
      'contentType': 'application/pdf',
      'contentBase64': pdfToBase64(bytes),
    };
  }

  Map<String, dynamic> _export({
    required List<Map<String, dynamic>> rows,
    required String format,
    required String title,
    ExportLetterhead? letterhead,
  }) {
    final head = letterhead ?? _letterhead;
    final normalized = format.toLowerCase();
    if (normalized == 'csv') {
      return {
        'format': 'csv',
        'fileName': '${_slug(title)}.csv',
        'contentType': 'text/csv',
        'content': _toCsv(rows),
      };
    }
    if (normalized == 'excel' || normalized == 'xlsx') {
      return _toXlsx(title: title, rows: rows);
    }
    if (normalized == 'pdf') {
      final fields = _pdfFields(rows);
      final pdfBytes = FormPdf(
        letterhead: head,
        documentTitle: title,
        referenceLabel: 'Report',
        referenceNo: DateTime.now().toUtc().toIso8601String().substring(0, 10),
        sections: [FormPdfSection(title: 'Report data', fields: fields)],
      ).build();
      return {
        'format': 'pdf',
        'fileName': '${_slug(title)}.pdf',
        'contentType': 'application/pdf',
        'contentBase64': pdfToBase64(pdfBytes),
      };
    }
    if (normalized == 'powerpoint' || normalized == 'ppt' || normalized == 'pptx') {
      final bullets = rows
          .map((r) => '${r['metric'] ?? r.keys.first}: ${r['value'] ?? r.values.first}')
          .toList();
      final bytes = SimplePptx(title: title, bullets: bullets).build();
      return {
        'format': 'powerpoint',
        'fileName': '${_slug(title)}.pptx',
        'contentType': 'application/vnd.openxmlformats-officedocument.presentationml.presentation',
        'contentBase64': pptxToBase64(bytes),
      };
    }
    return {
      'format': 'json_rows',
      'fileName': '${_slug(title)}.json',
      'contentType': 'application/json',
      'rows': rows,
    };
  }

  List<FormPdfField> _pdfFields(List<Map<String, dynamic>> rows) {
    if (rows.isEmpty) return const [FormPdfField('Note', 'No data')];
    final headers = rows.first.keys.toList();
    final fields = <FormPdfField>[];
    for (var i = 0; i < rows.length && i < 80; i++) {
      final row = rows[i];
      fields.add(FormPdfField('Row ${i + 1}', headers.map((h) => '${_label(h)}: ${row[h] ?? ''}').join(' | ')));
    }
    if (rows.length > 80) {
      fields.add(FormPdfField('Note', '... and ${rows.length - 80} more rows'));
    }
    return fields;
  }

  String _label(String key) =>
      key.replaceAllMapped(RegExp(r'([A-Z])'), (m) => ' ${m.group(0)}').trim();

  String _slug(String value) =>
      value.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '-').replaceAll(RegExp(r'^-|-$'), '');

  Map<String, dynamic> _toXlsx({
    required String title,
    required List<Map<String, dynamic>> rows,
  }) {
    final excel = Excel.createExcel();
    final defaultName = excel.sheets.keys.first;
    final sheet = excel[defaultName];
    if (rows.isEmpty) {
      sheet.appendRow([TextCellValue(title)]);
      sheet.appendRow([TextCellValue('No data')]);
    } else {
      final headers = rows.first.keys.toList();
      sheet.appendRow(headers.map((h) => TextCellValue(_label(h))).toList());
      for (final row in rows) {
        sheet.appendRow(
          headers.map((h) {
            final value = row[h];
            if (value is int) return IntCellValue(value);
            if (value is double) return DoubleCellValue(value);
            if (value is num) return DoubleCellValue(value.toDouble());
            if (value is bool) return BoolCellValue(value);
            return TextCellValue(value?.toString() ?? '');
          }).toList(),
        );
      }
    }
    final safeSheetName = title.replaceAll(RegExp(r'[\[\]\*\?:/\\]'), ' ').trim();
    final sheetName = safeSheetName.isEmpty ? 'Report' : (safeSheetName.length > 31 ? safeSheetName.substring(0, 31) : safeSheetName);
    excel.rename(defaultName, sheetName);
    final bytes = excel.encode();
    if (bytes == null) throw StateError('Could not encode Excel workbook');
    return {
      'format': 'excel',
      'fileName': '${_slug(title)}.xlsx',
      'contentType': 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
      'contentBase64': base64Encode(bytes),
    };
  }

  String _toCsv(List<Map<String, dynamic>> rows) {
    if (rows.isEmpty) return '';
    final headers = rows.first.keys.toList();
    final lines = <String>[
      headers.join(','),
      ...rows.map((row) {
        return headers.map((h) => _escapeCsv(row[h]?.toString() ?? '')).join(',');
      }),
    ];
    return lines.join('\n');
  }

  String _escapeCsv(String value) {
    final escaped = value.replaceAll('"', '""');
    return '"$escaped"';
  }
}
