import 'dart:convert';

import 'package:excel/excel.dart';
import 'package:school_erp_server/src/models/school_document_branding.dart';
import 'package:school_erp_server/src/services/export_form_sections.dart';
import 'package:school_erp_server/src/services/export_letterhead.dart';
import 'package:school_erp_server/src/services/form_docx.dart';
import 'package:school_erp_server/src/services/form_pdf.dart';

/// Builds employee profile exports (PDF, DOCX, Excel).
class HrEmployeeExport {
  static const tableHeaders = [
    'Employee #',
    'Full name',
    'First name',
    'Last name',
    'Gender',
    'Date of birth',
    'Phone',
    'Email',
    'Department',
    'Position',
    'Role',
    'Status',
    'Employment type',
    'Hire date',
    'National ID',
    'TIN',
    'NSSF',
    'Nationality',
    'Address',
    'Basic salary (TZS)',
    'Marital status',
    'Voter ID',
    'Driving licence',
    'Alt phone',
    'Region',
    'District',
    'Ward',
    'Staff type',
    'Bank name',
    'Account number',
  ];

  Map<String, dynamic> exportOne(
    Map<String, dynamic> employee, {
    required String format,
    ExportLetterhead? letterhead,
    SchoolDocumentBranding? documentBranding,
  }) {
    final normalized = format.toLowerCase();
    final slug = _slug('${employee['employeeNumber'] ?? employee['id']}');
    final ref = employee['employeeNumber']?.toString() ?? employee['id']?.toString() ?? '';
    final head = letterhead ?? ExportLetterhead.defaults();
    final branding = documentBranding ?? SchoolDocumentBranding.defaults();
    final employeeDocs = (employee['documents'] as List? ?? [])
        .whereType<Map>()
        .map((d) => Map<String, dynamic>.from(d))
        .toList();
    final sections = ExportFormSections.employeeSections(employee, documents: employeeDocs);

    if (normalized == 'pdf') {
      final pdf = FormPdf(
        letterhead: head,
        documentTitle: branding.resolvedStaffTitle(),
        referenceLabel: 'Employee #',
        referenceNo: ref,
        sections: sections,
        footerNote: branding.staffFormFooter.trim().isEmpty ? branding.resolvedFooter() : branding.staffFormFooter.trim(),
      ).build();
      return {
        'format': 'pdf',
        'fileName': 'employee-$slug.pdf',
        'contentType': 'application/pdf',
        'contentBase64': pdfToBase64(pdf),
      };
    }

    if (normalized == 'docx' || normalized == 'word') {
      final docx = FormDocx(
        letterhead: head,
        documentTitle: branding.resolvedStaffTitle(),
        referenceLabel: 'Employee #',
        referenceNo: ref,
        sections: sections,
      ).build();
      return {
        'format': 'docx',
        'fileName': 'employee-$slug.docx',
        'contentType': 'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
        'contentBase64': docxToBase64(docx),
      };
    }

    if (normalized == 'excel' || normalized == 'xlsx' || normalized == 'csv') {
      return _tabularExport(
        title: 'Employee Profile',
        fileName: 'employee-$slug.xlsx',
        rows: [employeeExportRow(employee)],
        singleRow: true,
      );
    }

    throw ArgumentError('Unsupported format: $format');
  }

  Map<String, dynamic> exportMany(
    List<Map<String, dynamic>> employees, {
    required String format,
    ExportLetterhead? letterhead,
  }) {
    final normalized = format.toLowerCase();
    final title = 'Employee Directory';
    final slug = _slug(title);
    final count = employees.length;
    final head = letterhead ?? ExportLetterhead.defaults();
    final generated = DateTime.now().toUtc().toIso8601String().substring(0, 10);

    if (normalized == 'pdf') {
      final sections = <FormPdfSection>[
        FormPdfSection(
          title: 'Summary',
          fields: [
            FormPdfField('Total employees', '$count'),
            FormPdfField('Generated', generated),
          ],
        ),
        FormPdfSection(
          title: 'Staff listing',
          fields: employees
              .map(
                (e) => FormPdfField(
                  e['employeeNumber']?.toString() ?? '',
                  '${e['fullName']} - ${e['departmentName'] ?? e['departmentId']} - ${e['status']}',
                ),
              )
              .toList(),
        ),
      ];
      final pdf = FormPdf(
        letterhead: head,
        documentTitle: title,
        referenceLabel: 'Report',
        referenceNo: 'DIR-$generated',
        sections: sections,
      ).build();
      return {
        'format': 'pdf',
        'fileName': '$slug.pdf',
        'contentType': 'application/pdf',
        'contentBase64': pdfToBase64(pdf),
      };
    }

    if (normalized == 'docx' || normalized == 'word') {
      final sections = <FormPdfSection>[
        FormPdfSection(
          title: 'Summary',
          fields: [
            FormPdfField('Total employees', '$count'),
            FormPdfField('Generated', generated),
          ],
        ),
        FormPdfSection(
          title: 'Staff listing',
          fields: employees
              .map(
                (e) => FormPdfField(
                  e['employeeNumber']?.toString() ?? '',
                  '${e['fullName']} - ${e['phone']} - ${e['email']}',
                ),
              )
              .toList(),
        ),
      ];
      final docx = FormDocx(
        letterhead: head,
        documentTitle: title,
        referenceLabel: 'Report',
        referenceNo: 'DIR-$generated',
        sections: sections,
      ).build();
      return {
        'format': 'docx',
        'fileName': '$slug.docx',
        'contentType': 'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
        'contentBase64': docxToBase64(docx),
      };
    }

    if (normalized == 'excel' || normalized == 'xlsx' || normalized == 'csv') {
      return _tabularExport(
        title: title,
        fileName: '$slug.xlsx',
        rows: employees.map(employeeExportRow).toList(),
        singleRow: false,
      );
    }

    throw ArgumentError('Unsupported format: $format');
  }

  Map<String, dynamic> _tabularExport({
    required String title,
    required String fileName,
    required List<List<String>> rows,
    required bool singleRow,
  }) {
    final excel = Excel.createExcel();
    final defaultName = excel.sheets.keys.first;
    final sheet = excel[defaultName];
    sheet.appendRow(tableHeaders.map(TextCellValue.new).toList());
    for (final row in rows) {
      sheet.appendRow(row.map(TextCellValue.new).toList());
    }
    if (!singleRow) {
      excel.rename(defaultName, 'Employees');
    } else {
      excel.rename(defaultName, 'Employee');
    }
    final bytes = excel.encode();
    if (bytes == null) throw StateError('Could not encode Excel file');
    return {
      'format': 'excel',
      'fileName': fileName,
      'contentType': 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
      'contentBase64': base64Encode(bytes),
    };
  }

  static List<String> employeeExportRow(Map<String, dynamic> e) {
    final profile = e['profile'] is Map ? Map<String, dynamic>.from(e['profile'] as Map) : <String, dynamic>{};
    final payroll = profile['payrollInfo'] is Map
        ? Map<String, dynamic>.from(profile['payrollInfo'] as Map)
        : <String, dynamic>{};
    String v(Object? value) => value?.toString() ?? '';
    return [
      v(e['employeeNumber']),
      v(e['fullName']),
      v(e['firstName']),
      v(e['lastName']),
      v(e['gender']),
      v(e['dateOfBirth']),
      v(e['phone']),
      v(e['email']),
      v(e['departmentName'] ?? e['departmentId']),
      v(profile['designation'] ?? e['designation']),
      v(e['roleId']),
      v(e['status']),
      v(e['employmentType']),
      v(e['hireDate']),
      v(e['nationalId']),
      v(e['tinNumber']),
      v(e['nssfNumber']),
      v(profile['nationality']),
      v(e['address']),
      v(e['basicSalary']),
      v(profile['maritalStatus']),
      v(profile['voterIdNumber']),
      v(profile['drivingLicenseNumber']),
      v(profile['altPhone']),
      v(profile['region']),
      v(profile['district']),
      v(profile['ward']),
      v(profile['staffType']),
      v(payroll['bankName']),
      v(payroll['accountNumber']),
    ];
  }

  static String _slug(String value) =>
      value.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '-').replaceAll(RegExp(r'^-|-$'), '');
}
