import 'package:school_erp_server/src/models/school_document_branding.dart';
import 'package:school_erp_server/src/services/export_letterhead.dart';
import 'package:school_erp_server/src/services/form_pdf.dart';

/// Printable gate pass for approved student leave.
class GatePassExport {
  Map<String, dynamic> exportGatePass({
    required Map<String, dynamic> gatePass,
    required ExportLetterhead letterhead,
    SchoolDocumentBranding? documentBranding,
  }) {
    final docs = documentBranding ?? SchoolDocumentBranding.defaults();
    final passNo = gatePass['gatePassNumber']?.toString() ?? '';
    final slug = passNo.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '-');
    final sections = <FormPdfSection>[
      FormPdfSection(
        title: 'Student',
        fields: [
          FormPdfField('Full name', gatePass['studentName']?.toString() ?? ''),
          FormPdfField('Admission #', gatePass['admissionNumber']?.toString() ?? ''),
          FormPdfField('Class', gatePass['classLabel']?.toString() ?? gatePass['class']?.toString() ?? ''),
        ],
      ),
      FormPdfSection(
        title: 'Leave details',
        fields: [
          FormPdfField('Reason', gatePass['leaveReason']?.toString() ?? ''),
          FormPdfField('Departure', gatePass['departureDate']?.toString() ?? ''),
          FormPdfField('Expected return', gatePass['returnDate']?.toString() ?? ''),
          FormPdfField('Status', gatePass['statusLabel']?.toString() ?? gatePass['status']?.toString() ?? ''),
        ],
      ),
      FormPdfSection(
        title: 'Guardian',
        fields: [
          FormPdfField('Name', gatePass['guardianName']?.toString() ?? ''),
          FormPdfField('Phone', gatePass['guardianPhone']?.toString() ?? ''),
        ],
      ),
      FormPdfSection(
        title: 'Authorization',
        fields: [
          FormPdfField('Approved by', gatePass['approvedBy']?.toString() ?? ''),
        ],
        notes: [docs.resolvedGatePassNotice()],
      ),
    ];
    final pdf = FormPdf(
      letterhead: letterhead,
      documentTitle: docs.resolvedGatePassTitle(),
      referenceLabel: 'Gate pass #',
      referenceNo: passNo,
      sections: sections,
      signatures: const [
        FormPdfSignature('Security officer'),
        FormPdfSignature('Parent / guardian'),
      ],
      footerNote: docs.resolvedFooter(),
    ).build();
    return {
      'format': 'pdf',
      'fileName': 'gate-pass-${slug.isEmpty ? 'document' : slug}.pdf',
      'contentType': 'application/pdf',
      'contentBase64': pdfToBase64(pdf),
      'gatePassNumber': passNo,
    };
  }
}
