import 'package:school_erp_server/src/models/school_document_branding.dart';
import 'package:school_erp_server/src/models/student_registration.dart';
import 'package:school_erp_server/src/services/export_form_sections.dart';
import 'package:school_erp_server/src/services/export_letterhead.dart';
import 'package:school_erp_server/src/services/form_pdf.dart';

/// Printable admission confirmation inspired by school enrollment packets.
class StudentAdmissionExport {
  Map<String, dynamic> exportConfirmation({
    required StudentRegistration student,
    required List<Map<String, dynamic>> documents,
    ExportLetterhead? letterhead,
    SchoolDocumentBranding? documentBranding,
  }) {
    final head = letterhead ?? ExportLetterhead.defaults();
    final docs = documentBranding ?? SchoolDocumentBranding.defaults();
    final slug = _slug(student.admissionNo.isNotEmpty ? student.admissionNo : student.id);
    final ref = student.admissionNo.isNotEmpty ? student.admissionNo : student.id;
    final sections = ExportFormSections.studentSections(student, documents);
    final pdf = FormPdf(
      letterhead: head,
      documentTitle: docs.resolvedAdmissionTitle(),
      referenceLabel: 'Admission #',
      referenceNo: ref,
      sections: sections,
      signatures: const [
        FormPdfSignature('Parent / guardian signature'),
        FormPdfSignature('School registrar signature'),
      ],
      footerNote: docs.admissionFormFooter.trim().isEmpty ? docs.resolvedFooter() : docs.admissionFormFooter.trim(),
    ).build();
    return {
      'format': 'pdf',
      'fileName': 'admission-$slug.pdf',
      'contentType': 'application/pdf',
      'contentBase64': pdfToBase64(pdf),
      'studentId': student.id,
      'admissionNo': student.admissionNo,
    };
  }

  static String _slug(String value) =>
      value.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '-').replaceAll(RegExp(r'^-|-$'), '');
}
