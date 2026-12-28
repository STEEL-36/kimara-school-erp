import 'dart:typed_data';

import 'package:school_erp_server/src/services/export_letterhead.dart';
import 'package:school_erp_server/src/services/form_pdf.dart';

export 'package:school_erp_server/src/services/form_pdf.dart' show FormPdf, FormPdfField, FormPdfSection, FormPdfSignature, pdfToBase64;

/// Backward-compatible plain PDF writer; prefer [FormPdf] for official forms.
class SimplePdf {
  SimplePdf({required this.title, required this.lines, ExportLetterhead? letterhead})
      : _letterhead = letterhead ?? ExportLetterhead.defaults();

  final String title;
  final List<String> lines;
  final ExportLetterhead _letterhead;

  Uint8List build() {
    final fields = <FormPdfField>[];
    for (final line in lines) {
      final trimmed = line.trim();
      if (trimmed.isEmpty) continue;
      if (trimmed.startsWith('---') && trimmed.endsWith('---')) continue;
      final colon = trimmed.indexOf(':');
      if (colon > 0) {
        fields.add(FormPdfField(trimmed.substring(0, colon).trim(), trimmed.substring(colon + 1).trim()));
      } else {
        fields.add(FormPdfField('', trimmed));
      }
    }
    return FormPdf(
      letterhead: _letterhead,
      documentTitle: title,
      sections: [FormPdfSection(title: 'Details', fields: fields)],
    ).build();
  }
}
