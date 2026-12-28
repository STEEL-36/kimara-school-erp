import 'package:school_erp_server/src/models/hr_models.dart';
import 'package:school_erp_server/src/services/export_letterhead.dart';
import 'package:school_erp_server/src/services/export_service.dart';
import 'package:school_erp_server/src/services/form_pdf.dart';

class HrExportService {
  HrExportService({ExportService? export, ExportLetterhead? letterhead})
      : _letterhead = letterhead ?? ExportLetterhead.defaults(),
        _export = export ?? ExportService(letterhead: letterhead);

  final ExportService _export;
  final ExportLetterhead _letterhead;

  Map<String, dynamic> exportReport({
    required String title,
    required List<Map<String, dynamic>> rows,
    required String format,
    ExportLetterhead? letterhead,
  }) {
    final flat = rows.map(_flattenRow).toList();
    return _export.executiveReport(title: title, rows: flat, format: format, letterhead: letterhead);
  }

  Map<String, dynamic> exportPayslip(Payslip slip, {String format = 'pdf', ExportLetterhead? letterhead}) {
    final head = letterhead ?? _letterhead;
    if (format.toLowerCase() == 'pdf') {
      final sections = <FormPdfSection>[
        FormPdfSection(
          title: 'Employee',
          fields: [
            FormPdfField('Name', slip.employeeName),
            FormPdfField('Employee number', slip.employeeNumber),
            FormPdfField('Period', slip.periodLabel),
          ],
        ),
        FormPdfSection(
          title: 'Earnings',
          fields: [
            ...slip.earnings.entries.map((e) => FormPdfField(e.key, '${e.value} TZS')),
            FormPdfField('Gross pay', '${slip.grossSalary} TZS'),
          ],
        ),
        FormPdfSection(
          title: 'Deductions',
          fields: [
            ...slip.deductions.entries.map((e) => FormPdfField(e.key, '${e.value} TZS')),
            FormPdfField('Net pay', '${slip.netSalary} TZS'),
          ],
        ),
      ];
      final pdf = FormPdf(
        letterhead: head,
        documentTitle: 'Payslip',
        referenceLabel: 'Period',
        referenceNo: slip.periodLabel,
        sections: sections,
        signatures: const [
          FormPdfSignature('Authorized signatory'),
        ],
      ).build();
      return {
        'format': 'pdf',
        'fileName': 'payslip-${slip.employeeNumber}-${_slug(slip.periodLabel)}.pdf',
        'contentType': 'application/pdf',
        'contentBase64': pdfToBase64(pdf),
      };
    }
    final rows = [
      ...slip.earnings.entries.map((e) => {'line': 'Earning', 'item': e.key, 'amount': e.value}),
      ...slip.deductions.entries.map((e) => {'line': 'Deduction', 'item': e.key, 'amount': e.value}),
      {'line': 'Net', 'item': 'NET_PAY', 'amount': slip.netSalary},
    ];
    return _export.executiveReport(title: 'Payslip ${slip.employeeNumber}', rows: rows.map(_flattenRow).toList(), format: format, letterhead: head);
  }

  Map<String, dynamic> _flattenRow(Map<String, dynamic> row) {
    if (row.containsKey('metric') && row.containsKey('value')) return row;
    if (row.length == 1) {
      final key = row.keys.first;
      return {'metric': key, 'value': row[key]};
    }
    return row.map((k, v) => MapEntry(k.toString(), v));
  }

  String _slug(String value) =>
      value.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '-').replaceAll(RegExp(r'^-|-$'), '');
}
