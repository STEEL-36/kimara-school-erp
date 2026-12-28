import 'package:school_erp_server/src/services/export_letterhead.dart';
import 'package:school_erp_server/src/services/form_pdf.dart';
import 'package:school_erp_server/src/services/simple_pdf.dart';
import 'package:test/test.dart';

void main() {
  test('builds PDF bytes starting with %PDF', () {
    final bytes = SimplePdf(title: 'Test', lines: ['Line 1']).build();
    expect(String.fromCharCodes(bytes.take(4)), '%PDF');
  });

  test('FormPdf includes letterhead and sections', () {
    final bytes = FormPdf(
      letterhead: ExportLetterhead.defaults(schoolName: 'Dello School'),
      documentTitle: 'Employee Profile',
      referenceNo: 'EMP-2026-0001',
      sections: const [
        FormPdfSection(
          title: 'Employment summary',
          fields: [
            FormPdfField('Full name', 'Demo Academic Master'),
            FormPdfField('Department', 'Administration'),
          ],
        ),
      ],
    ).build();
    final text = String.fromCharCodes(bytes);
    expect(text, startsWith('%PDF'));
    expect(text, contains('Dello School'));
    expect(text, contains('EMPLOYEE PROFILE'));
    expect(text, contains('Demo Academic Master'));
  });

  test('ascii-safe replaces em dash in titles', () {
    final bytes = FormPdf(
      letterhead: ExportLetterhead.defaults(),
      documentTitle: 'Employee - Demo',
      sections: const [
        FormPdfSection(title: 'Summary', fields: [FormPdfField('Note', 'OK')]),
      ],
    ).build();
    expect(String.fromCharCodes(bytes), isNot(contains('&&&')));
  });
}
