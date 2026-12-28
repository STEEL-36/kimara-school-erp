import 'package:school_erp_server/src/models/school_document_branding.dart';
import 'package:school_erp_server/src/services/export_form_sections.dart';
import 'package:school_erp_server/src/services/export_letterhead.dart';
import 'package:school_erp_server/src/services/form_pdf.dart';

/// Printable employee enrollment confirmation (onboarding packet).
class HrEmployeeEnrollmentExport {
  Map<String, dynamic> exportConfirmation({
    required Map<String, dynamic> employee,
    required List<Map<String, dynamic>> documents,
    ExportLetterhead? letterhead,
    SchoolDocumentBranding? documentBranding,
  }) {
    final head = letterhead ?? ExportLetterhead.defaults();
    final docs = documentBranding ?? SchoolDocumentBranding.defaults();
    final slug = _slug('${employee['employeeNumber'] ?? employee['id']}');
    final ref = employee['employeeNumber']?.toString() ?? '';
    final sections = ExportFormSections.employeeSections(
      employee,
      documents: documents,
      includeWorkflowNotes: true,
    );
    final pdf = FormPdf(
      letterhead: head,
      documentTitle: docs.resolvedStaffEnrollmentTitle(),
      referenceLabel: 'Employee #',
      referenceNo: ref,
      sections: sections,
      signatures: const [
        FormPdfSignature('Employee signature'),
        FormPdfSignature('HR officer signature'),
        FormPdfSignature('Head of school signature'),
      ],
      footerNote: docs.staffFormFooter.trim().isEmpty ? docs.resolvedFooter() : docs.staffFormFooter.trim(),
    ).build();
    return {
      'format': 'pdf',
      'fileName': 'enrollment-$slug.pdf',
      'contentType': 'application/pdf',
      'contentBase64': pdfToBase64(pdf),
      'employeeId': employee['id'],
      'employeeNumber': employee['employeeNumber'],
    };
  }

  static String _slug(String value) =>
      value.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '-').replaceAll(RegExp(r'^-|-$'), '');
}
