import 'dart:convert';

import 'package:archive/archive.dart';
import 'package:excel/excel.dart';
import 'package:school_erp_server/src/repositories/user_repository.dart';
import 'package:school_erp_server/src/services/fee_billing_service.dart';
import 'package:school_erp_server/src/services/in_memory_fee_billing_service.dart';
import 'package:school_erp_server/src/services/school_user_provisioning_service.dart';
import 'package:school_erp_server/src/services/student_service.dart';

class StudentBatchRowError {
  StudentBatchRowError({required this.row, required this.message});

  final int row;
  final String message;

  Map<String, dynamic> toJson() => {'row': row, 'message': message};
}

class StudentBatchRegistrationResult {
  StudentBatchRegistrationResult({
    required this.created,
    required this.failed,
    required this.skipped,
    required this.errors,
    required this.items,
  });

  final int created;
  final int failed;
  final int skipped;
  final List<StudentBatchRowError> errors;
  final List<Map<String, dynamic>> items;

  Map<String, dynamic> toJson() => {
        'created': created,
        'failed': failed,
        'skipped': skipped,
        'errors': errors.map((e) => e.toJson()).toList(),
        'items': items,
      };
}

class _BatchColumnSpec {
  const _BatchColumnSpec(this.key, this.sample, this.required, this.note);
  final String key;
  final String sample;
  final bool required;
  final String note;
}

/// Generates and parses the full Excel enrollment template so one upload
/// enrolls students across academics, parent & student portals, transport/boarding, and finance.
class StudentBatchService {
  StudentBatchService(
    this._studentService, {
    SchoolUserProvisioningService? userProvisioning,
    UserRepository? users,
    Object? feeBilling,
  })  : _userProvisioning = userProvisioning,
        _users = users,
        _feeBilling = feeBilling;

  final StudentService _studentService;
  SchoolUserProvisioningService? _userProvisioning;
  UserRepository? _users;
  Object? _feeBilling;

  void bindUserProvisioning(SchoolUserProvisioningService? service, {UserRepository? users}) {
    _userProvisioning = service;
    if (users != null) _users = users;
  }

  void bindFeeBilling(Object? feeBillingService) => _feeBilling = feeBillingService;

  static const templateFileName = 'student_batch_registration_template.xlsx';
  static const dataSheetName = 'Students';
  static const optionsSheetName = 'Options';
  static const int _templateValidationLastRow = 500;

  static const Map<String, List<String>> _dropdownOptions = {
    'gender': ['MALE', 'FEMALE'],
    'religion': ['Christianity', 'Islam', 'Hinduism', 'Traditional', 'Other'],
    'bloodGroup': ['A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-', 'UNKNOWN'],
    'academicUnit': ['LOWER', 'SECONDARY'],
    'division': ['PRE_PRIMARY', 'PRIMARY', 'SECONDARY', 'A_LEVEL'],
    'className': [
      'Baby Class',
      'Middle Class',
      'Pre-Unit',
      'Pre-Primary',
      'Standard I',
      'Standard II',
      'Standard III',
      'Standard IV',
      'Standard V',
      'Standard VI',
      'Standard VII',
      'Form 1',
      'Form 2',
      'Form 3',
      'Form 4',
      'Form 5',
      'Form 6',
    ],
    'streamName': ['A', 'B', 'C', 'D', 'E'],
    'studentType': ['DAY_SCHOLAR', 'BOARDING'],
    'transferStatus': ['NO', 'YES', 'NOT_APPLICABLE', 'PENDING', 'APPROVED'],
    'region': [
      'Arusha',
      'Dar es Salaam',
      'Dodoma',
      'Geita',
      'Iringa',
      'Kagera',
      'Katavi',
      'Kigoma',
      'Kilimanjaro',
      'Lindi',
      'Manyara',
      'Mara',
      'Mbeya',
      'Morogoro',
      'Mtwara',
      'Mwanza',
      'Njombe',
      'Pemba North',
      'Pemba South',
      'Pwani',
      'Rukwa',
      'Ruvuma',
      'Shinyanga',
      'Simiyu',
      'Singida',
      'Songwe',
      'Tabora',
      'Tanga',
      'Zanzibar North',
      'Zanzibar South',
      'Zanzibar Urban/West',
    ],
    'fatherLivingStatus': ['ALIVE', 'DECEASED'],
    'motherLivingStatus': ['ALIVE', 'DECEASED'],
    'primaryContact': ['FATHER', 'MOTHER', 'GUARDIAN'],
    'transportRequired': ['NO', 'YES'],
  };

  static const List<_BatchColumnSpec> _schema = [
    _BatchColumnSpec('admissionNo', '', false, 'Leave blank to auto-generate (ADM-YYYYMMDD-row-seq)'),
    _BatchColumnSpec('firstName', 'Example', true, 'Student given name'),
    _BatchColumnSpec('middleName', 'Middle', false, 'Optional middle name'),
    _BatchColumnSpec('lastName', 'Student', true, 'Student surname'),
    _BatchColumnSpec('gender', 'FEMALE', true, 'MALE or FEMALE'),
    _BatchColumnSpec('dateOfBirth', '2010-05-15', true, 'YYYY-MM-DD'),
    _BatchColumnSpec('nationality', 'Tanzanian', false, 'Defaults to Tanzanian if blank'),
    _BatchColumnSpec('religion', 'Islam', false, 'Christianity, Islam, Hinduism, Traditional, Other'),
    _BatchColumnSpec('nidaNumber', '', false, 'Optional student NIDA (20 digits)'),
    _BatchColumnSpec('birthCertificateNo', '', false, 'Optional birth certificate number'),
    _BatchColumnSpec('bloodGroup', '', false, 'Optional blood group (e.g. O+, A+)'),
    _BatchColumnSpec('studentPhone', '', false, 'Optional student phone number'),
    _BatchColumnSpec('studentEmail', 'example.student@school.tz', false, 'Optional student login email (creates Student Portal login automatically)'),
    _BatchColumnSpec('academicUnit', '', false, 'LOWER or SECONDARY (auto-inferred from className if blank)'),
    _BatchColumnSpec('division', '', false, 'PRE_PRIMARY, PRIMARY, SECONDARY, or A_LEVEL (auto-inferred if blank)'),
    _BatchColumnSpec('className', 'Form 1', true, 'e.g. Pre-Primary, Standard I-VII, Form 1-6'),
    _BatchColumnSpec('streamName', 'A', true, 'e.g. A, B, C, D'),
    _BatchColumnSpec('academicYear', '2026', true, 'e.g. 2026 or 2025-2026'),
    _BatchColumnSpec('admissionDate', '', false, 'YYYY-MM-DD (defaults to today if blank)'),
    _BatchColumnSpec('studentType', 'DAY_SCHOLAR', true, 'DAY_SCHOLAR or BOARDING'),
    _BatchColumnSpec('transferStatus', 'NO', false, 'NO or YES'),
    _BatchColumnSpec('previousSchool', '', false, 'Required if transferStatus is YES'),
    _BatchColumnSpec('previousSchoolHeadmasterPhone', '', false, 'Optional previous headmaster contact'),
    _BatchColumnSpec('region', 'Dar es Salaam', false, 'Home region'),
    _BatchColumnSpec('district', 'Kinondoni', false, 'Home district'),
    _BatchColumnSpec('ward', '', false, 'Home ward'),
    _BatchColumnSpec('address', '', false, 'Physical home address'),
    _BatchColumnSpec('healthNotes', '', false, 'Allergies / medical notes for clinic'),
    _BatchColumnSpec('emergencyContactName', '', false, 'Emergency contact full name'),
    _BatchColumnSpec('emergencyContactPhone', '', false, 'Emergency contact phone'),
    _BatchColumnSpec('emergencyContactRelation', '', false, 'Emergency contact relationship'),
    _BatchColumnSpec('fatherFirstName', 'Hassan', false, 'Father given name'),
    _BatchColumnSpec('fatherMiddleName', '', false, 'Father middle name'),
    _BatchColumnSpec('fatherLastName', 'Juma', false, 'Father surname'),
    _BatchColumnSpec('fatherOccupation', '', false, 'Father occupation'),
    _BatchColumnSpec('fatherLivingStatus', 'ALIVE', false, 'ALIVE or DECEASED'),
    _BatchColumnSpec('fatherPhone', '+255712345678', false, 'At least one parent/guardian phone required'),
    _BatchColumnSpec('fatherEmail', 'hassan.family@example.tz', false, 'Parent email (auto-creates & links Parent Portal account)'),
    _BatchColumnSpec('fatherNida', '', false, 'Optional father NIDA'),
    _BatchColumnSpec('motherFirstName', 'Fatuma', false, 'Mother given name'),
    _BatchColumnSpec('motherMiddleName', '', false, 'Mother middle name'),
    _BatchColumnSpec('motherLastName', 'Juma', false, 'Mother surname'),
    _BatchColumnSpec('motherOccupation', '', false, 'Mother occupation'),
    _BatchColumnSpec('motherLivingStatus', 'ALIVE', false, 'ALIVE or DECEASED'),
    _BatchColumnSpec('motherPhone', '+255712345679', false, 'Mother phone'),
    _BatchColumnSpec('motherEmail', '', false, 'Mother email (creates Parent Portal account if primary)'),
    _BatchColumnSpec('motherNida', '', false, 'Optional mother NIDA'),
    _BatchColumnSpec('guardianFirstName', '', false, 'Guardian given name'),
    _BatchColumnSpec('guardianMiddleName', '', false, 'Guardian middle name'),
    _BatchColumnSpec('guardianLastName', '', false, 'Guardian surname'),
    _BatchColumnSpec('guardianPhone', '', false, 'Guardian phone'),
    _BatchColumnSpec('guardianEmail', '', false, 'Guardian email'),
    _BatchColumnSpec('guardianNida', '', false, 'Optional guardian NIDA'),
    _BatchColumnSpec('guardianRelation', '', false, 'Guardian relationship'),
    _BatchColumnSpec('primaryContact', 'FATHER', false, 'FATHER, MOTHER, or GUARDIAN (used for primary parent portal login)'),
    _BatchColumnSpec('transportRequired', 'NO', false, 'YES or NO (DAY_SCHOLAR only)'),
    _BatchColumnSpec('route', '', false, 'Bus route when transportRequired is YES'),
    _BatchColumnSpec('pickupPoint', '', false, 'Pickup stop when transportRequired is YES'),
    _BatchColumnSpec('vehicle', '', false, 'Assigned vehicle / plate when transportRequired is YES'),
    _BatchColumnSpec('driver', '', false, 'Assigned driver name when transportRequired is YES'),
    _BatchColumnSpec('dormitory', '', false, 'Hostel/dormitory name when studentType is BOARDING'),
    _BatchColumnSpec('room', '', false, 'Room label when studentType is BOARDING'),
    _BatchColumnSpec('bed', '', false, 'Bed label when studentType is BOARDING'),
    _BatchColumnSpec('feeLabel', 'Term I Tuition', false, 'Optional fee label (auto-matches active school Fee Structure if amount blank)'),
    _BatchColumnSpec('feeAmountTzs', '', false, 'Optional tuition/fee amount in TZS to invoice immediately on upload'),
    _BatchColumnSpec('feeTermLabel', 'Term I', false, 'Optional fee term label'),
    _BatchColumnSpec('feeDueDate', '', false, 'Optional YYYY-MM-DD invoice due date'),
  ];

  static final Set<String> _requiredFields = {
    for (final col in _schema)
      if (col.required) col.key,
  };

  List<int> generateTemplateBytes() {
    final excel = Excel.createExcel();
    final defaultSheet = excel.getDefaultSheet() ?? excel.sheets.keys.first;
    if (defaultSheet != dataSheetName) {
      excel.rename(defaultSheet, dataSheetName);
    }
    excel.setDefaultSheet(dataSheetName);

    final sheet = excel[dataSheetName];
    final headerStyle = CellStyle(
      bold: true,
      fontColorHex: ExcelColor.fromHexString('#FFFFFF'),
      backgroundColorHex: ExcelColor.fromHexString('#1E3A8A'),
      verticalAlign: VerticalAlign.Center,
    );
    final requiredHeaderStyle = CellStyle(
      bold: true,
      fontColorHex: ExcelColor.fromHexString('#FFFFFF'),
      backgroundColorHex: ExcelColor.fromHexString('#0F766E'),
      verticalAlign: VerticalAlign.Center,
    );
    final sampleStyle = CellStyle(
      italic: true,
      fontColorHex: ExcelColor.fromHexString('#475569'),
      backgroundColorHex: ExcelColor.fromHexString('#F1F5F9'),
    );

    sheet.appendRow(_schema.map((c) => TextCellValue(c.key)).toList());
    sheet.appendRow(_schema.map((c) => TextCellValue(c.sample)).toList());

    for (var i = 0; i < _schema.length; i++) {
      final col = _schema[i];
      sheet.cell(CellIndex.indexByColumnRow(columnIndex: i, rowIndex: 0)).cellStyle =
          col.required ? requiredHeaderStyle : headerStyle;
      sheet.cell(CellIndex.indexByColumnRow(columnIndex: i, rowIndex: 1)).cellStyle = sampleStyle;
      sheet.setColumnWidth(i, (col.key.length + 6).clamp(16, 36).toDouble());
    }
    sheet.setRowHeight(0, 26);

    final instructions = excel['Instructions'];
    instructions.appendRow([TextCellValue('Column'), TextCellValue('Required'), TextCellValue('Notes')]);
    for (var c = 0; c < 3; c++) {
      instructions.cell(CellIndex.indexByColumnRow(columnIndex: c, rowIndex: 0)).cellStyle = headerStyle;
    }
    instructions.setColumnWidth(0, 32);
    instructions.setColumnWidth(1, 12);
    instructions.setColumnWidth(2, 72);
    for (final col in _schema) {
      instructions.appendRow([
        TextCellValue(col.key),
        TextCellValue(col.required ? 'Yes' : 'No'),
        TextCellValue(col.note),
      ]);
    }
    instructions.appendRow([
      TextCellValue('AUTO-ENROLL'),
      TextCellValue('Info'),
      TextCellValue('Uploaded rows are auto-enrolled across Academics, Parent Portal, Student Portal (if studentEmail filled), Boarding/Transport, and Finance invoices. Delete row 2 (Example) before upload.'),
    ]);

    final optionsSheet = excel[optionsSheetName];
    final dropdownColumns = _dropdownOptions.entries.toList();
    optionsSheet.appendRow(dropdownColumns.map((e) => TextCellValue(e.key)).toList());
    final maxOptionRows = dropdownColumns.fold<int>(0, (prev, e) => e.value.length > prev ? e.value.length : prev);
    for (var r = 0; r < maxOptionRows; r++) {
      optionsSheet.appendRow([
        for (final entry in dropdownColumns)
          TextCellValue(r < entry.value.length ? entry.value[r] : ''),
      ]);
    }
    for (var c = 0; c < dropdownColumns.length; c++) {
      optionsSheet.cell(CellIndex.indexByColumnRow(columnIndex: c, rowIndex: 0)).cellStyle = headerStyle;
      optionsSheet.setColumnWidth(c, 24);
    }

    final encoded = excel.encode();
    if (encoded == null) {
      throw StateError('Failed to generate Excel template');
    }
    return _injectStudentsSheetEnhancements(encoded);
  }

  Future<StudentBatchRegistrationResult> registerFromExcelBytes(
    List<int> bytes, {
    String schoolId = 'sch-1',
    String approvedBy = 'batch-import',
  }) async {
    final excel = Excel.decodeBytes(bytes);
    final sheet = excel.tables[dataSheetName] ?? excel.tables.values.firstOrNull;
    if (sheet == null || sheet.maxRows == 0) {
      throw ArgumentError('Excel file has no data sheet');
    }

    final headerRow = sheet.rows.first;
    final headerIndex = <String, int>{};
    for (var i = 0; i < headerRow.length; i++) {
      final key = _normalizeHeader(_cellText(headerRow[i]));
      if (key.isNotEmpty) headerIndex[key] = i;
    }

    if (!headerIndex.containsKey('firstname') || !headerIndex.containsKey('lastname')) {
      throw ArgumentError('Template header row is missing required columns (firstName, lastName)');
    }

    final schoolFeeStructures = await _listFeeStructures(schoolId);

    var created = 0;
    var failed = 0;
    var skipped = 0;
    final errors = <StudentBatchRowError>[];
    final items = <Map<String, dynamic>>[];

    for (var rowIndex = 1; rowIndex < sheet.rows.length; rowIndex++) {
      final row = sheet.rows[rowIndex];
      final excelRowNumber = rowIndex + 1;
      final data = _rowToMap(row, headerIndex);

      if (_isExampleRow(data) || _isEmptyRow(data)) {
        skipped++;
        continue;
      }

      final missing = _requiredFields.where((field) => (data[field] ?? '').trim().isEmpty).toList();
      if (missing.isNotEmpty) {
        failed++;
        errors.add(StudentBatchRowError(
          row: excelRowNumber,
          message: 'Missing required fields: ${missing.join(', ')}',
        ));
        continue;
      }

      final hasParentPhone = [
        data['fatherPhone'],
        data['motherPhone'],
        data['guardianPhone'],
      ].any((p) => (p ?? '').trim().isNotEmpty);
      if (!hasParentPhone) {
        failed++;
        errors.add(StudentBatchRowError(
          row: excelRowNumber,
          message: 'At least one parent or guardian phone number is required',
        ));
        continue;
      }

      try {
        final payload = _buildRegistrationPayload(data, excelRowNumber);
        final feeCharges = _resolveFeeCharges(data, schoolFeeStructures);
        final outcome = await _studentService.enrollBatchStudent(
          payload,
          schoolId: schoolId,
          approvedBy: approvedBy,
          feeCharges: feeCharges,
        );
        final student = outcome.student;

        final invoicesCreated = student.assignedFeeCharges.isNotEmpty
            ? await _createInvoices(studentId: student.id, feeCharges: student.assignedFeeCharges)
            : 0;

        final studentAccountStatus = await _provisionStudentPortalAccount(
          schoolId: schoolId,
          studentId: student.id,
          email: student.email,
          fullName: student.fullName,
        );

        created++;
        items.add({
          ...student.toSummary().toJson(),
          'studentStatus': student.studentStatus,
          'studentType': student.studentType,
          'academicApprovalStatus': student.academicApprovalStatus,
          'transportApprovalStatus': student.transportApprovalStatus,
          'boardingApprovalStatus': student.boardingApprovalStatus,
          'financeApprovalStatus': student.financeApprovalStatus,
          'parentAccountStatus': outcome.parentAccount?.status ?? 'skipped_no_email',
          if (outcome.parentAccount?.email != null) 'parentEmail': outcome.parentAccount!.email,
          'studentAccountStatus': studentAccountStatus,
          'invoicesCreated': invoicesCreated,
        });
      } catch (e) {
        failed++;
        errors.add(StudentBatchRowError(
          row: excelRowNumber,
          message: _cleanError(e),
        ));
      }
    }

    return StudentBatchRegistrationResult(
      created: created,
      failed: failed,
      skipped: skipped,
      errors: errors,
      items: items,
    );
  }

  Future<StudentBatchRegistrationResult> registerFromBase64(
    String fileBase64, {
    String schoolId = 'sch-1',
    String approvedBy = 'batch-import',
  }) async {
    final trimmed = fileBase64.trim();
    if (trimmed.isEmpty) throw ArgumentError('fileBase64 is required');
    final bytes = base64Decode(trimmed);
    return registerFromExcelBytes(bytes, schoolId: schoolId, approvedBy: approvedBy);
  }

  Future<List<Map<String, dynamic>>> _listFeeStructures(String schoolId) async {
    final svc = _feeBilling;
    if (svc is FeeBillingService) return svc.listFeeStructures(schoolId);
    if (svc is InMemoryFeeBillingService) return svc.listFeeStructures(schoolId);
    return const [];
  }

  Future<int> _createInvoices({
    required String studentId,
    required List<Map<String, dynamic>> feeCharges,
  }) async {
    final svc = _feeBilling;
    if (svc is FeeBillingService) {
      return svc.createInvoicesForStudentCharges(studentId: studentId, feeCharges: feeCharges);
    }
    if (svc is InMemoryFeeBillingService) {
      return svc.createInvoicesForStudentCharges(studentId: studentId, feeCharges: feeCharges);
    }
    return 0;
  }

  Future<String> _provisionStudentPortalAccount({
    required String schoolId,
    required String studentId,
    required String? email,
    required String fullName,
  }) async {
    final cleanEmail = (email ?? '').trim().toLowerCase();
    if (cleanEmail.isEmpty || !cleanEmail.contains('@') || _userProvisioning == null) {
      return 'skipped_no_email';
    }
    try {
      final existing = await _users?.findByEmail(cleanEmail);
      if (existing != null) {
        if (!existing.roleCodes.contains('student')) {
          await _users?.assignRole(existing.id, 'student');
        }
        return 'linked';
      }
      await _userProvisioning!.provision(
        schoolId: schoolId,
        email: cleanEmail,
        fullName: fullName,
        roleCode: 'student',
      );
      return 'created';
    } catch (_) {
      return 'skipped_error';
    }
  }

  List<Map<String, dynamic>> _resolveFeeCharges(
    Map<String, String> data,
    List<Map<String, dynamic>> schoolFeeStructures,
  ) {
    final dueDate = (data['feeDueDate'] ?? '').trim().isNotEmpty
        ? data['feeDueDate']!.trim()
        : DateTime.now().toUtc().add(const Duration(days: 30)).toIso8601String().substring(0, 10);
    final rawAmount = (data['feeAmountTzs'] ?? '').trim().replaceAll(',', '');
    final explicitAmount = double.tryParse(rawAmount) ?? 0;

    if (explicitAmount > 0) {
      final label = (data['feeLabel'] ?? '').trim().isNotEmpty
          ? data['feeLabel']!.trim()
          : 'Tuition Fee';
      final termLabel = (data['feeTermLabel'] ?? '').trim().isNotEmpty
          ? data['feeTermLabel']!.trim()
          : 'Term I';
      return [
        {
          'label': label,
          'chargeType': 'TERM',
          'termLabel': termLabel,
          'totalAmount': explicitAmount,
          'installments': [
            {'label': '$label ($termLabel)', 'amount': explicitAmount, 'dueDate': dueDate},
          ],
        },
      ];
    }

    final cls = (data['className'] ?? '').trim().toLowerCase();
    final stType = _normalizeStudentType(data['studentType'] ?? '').toLowerCase();
    final matched = <Map<String, dynamic>>[];

    for (final s in schoolFeeStructures) {
      final status = '${s['status'] ?? 'ACTIVE'}'.toUpperCase();
      if (status != 'ACTIVE') continue;
      final sCls = '${s['class_name'] ?? s['className'] ?? ''}'.trim().toLowerCase();
      final sType = '${s['student_type'] ?? s['studentType'] ?? ''}'.trim().toLowerCase();
      if (sCls.isNotEmpty && sCls != cls) continue;
      if (sType.isNotEmpty && sType != stType) continue;
      final amt = double.tryParse('${s['amount_tzs'] ?? s['amountTzs'] ?? 0}') ?? 0;
      if (amt <= 0) continue;
      final label = '${s['name'] ?? 'School Fee'}';
      final term = '${s['term_label'] ?? s['termLabel'] ?? 'Term I'}';
      matched.add({
        'feeStructureId': s['id'],
        'label': label,
        'chargeType': 'TERM',
        'termLabel': term,
        'totalAmount': amt,
        'installments': [
          {'label': '$label ($term)', 'amount': amt, 'dueDate': dueDate},
        ],
      });
    }
    return matched;
  }

  Map<String, String> _rowToMap(List<Data?> row, Map<String, int> headerIndex) {
    final data = <String, String>{};
    for (final entry in headerIndex.entries) {
      final columnKey = _canonicalField(entry.key);
      if (columnKey == null) continue;
      final cell = entry.value < row.length ? row[entry.value] : null;
      data[columnKey] = _cellText(cell).trim();
    }
    return data;
  }

  Map<String, dynamic> _buildRegistrationPayload(Map<String, String> data, int rowNumber) {
    final admissionNo = data['admissionNo']?.trim() ?? '';
    final transportRequired = _parseYesNo(data['transportRequired'] ?? '');
    final primaryContact = _resolvePrimaryContact(data);
    final studentType = _normalizeStudentType(data['studentType'] ?? '');

    return {
      'admissionNo': admissionNo.isNotEmpty ? admissionNo : _generatedAdmissionNo(rowNumber),
      'firstName': data['firstName'] ?? '',
      if ((data['middleName'] ?? '').isNotEmpty) 'middleName': data['middleName'],
      'lastName': data['lastName'] ?? '',
      'gender': _normalizeGender(data['gender'] ?? ''),
      'dateOfBirth': data['dateOfBirth'] ?? '',
      'nationality': (data['nationality'] ?? '').isNotEmpty ? data['nationality'] : 'Tanzanian',
      if ((data['religion'] ?? '').isNotEmpty) 'religion': data['religion'],
      if ((data['nidaNumber'] ?? '').isNotEmpty) 'nidaNumber': data['nidaNumber'],
      if ((data['birthCertificateNo'] ?? '').isNotEmpty) 'birthCertificateNo': data['birthCertificateNo'],
      if ((data['bloodGroup'] ?? '').isNotEmpty) 'bloodGroup': data['bloodGroup'],
      if ((data['studentPhone'] ?? '').isNotEmpty) 'phone': data['studentPhone'],
      if ((data['studentEmail'] ?? '').isNotEmpty) 'email': data['studentEmail'],
      if ((data['academicUnit'] ?? '').isNotEmpty) 'academicUnit': data['academicUnit'],
      if ((data['division'] ?? '').isNotEmpty) 'division': data['division'],
      if ((data['admissionDate'] ?? '').isNotEmpty) 'admissionDate': data['admissionDate'],
      if ((data['address'] ?? '').isNotEmpty) 'address': data['address'],
      if ((data['region'] ?? '').isNotEmpty) 'region': data['region'],
      if ((data['district'] ?? '').isNotEmpty) 'district': data['district'],
      if ((data['ward'] ?? '').isNotEmpty) 'ward': data['ward'],
      'className': data['className'] ?? '',
      'streamName': data['streamName'] ?? '',
      'academicYear': data['academicYear'] ?? '',
      'studentType': studentType,
      'transferStatus': _normalizeTransferStatus(data['transferStatus'] ?? ''),
      if ((data['previousSchool'] ?? '').isNotEmpty) 'previousSchool': data['previousSchool'],
      if ((data['previousSchoolHeadmasterPhone'] ?? '').isNotEmpty)
        'previousSchoolHeadmasterPhone': data['previousSchoolHeadmasterPhone'],
      'primaryContact': primaryContact,
      if ((data['fatherFirstName'] ?? '').isNotEmpty) 'fatherFirstName': data['fatherFirstName'],
      if ((data['fatherMiddleName'] ?? '').isNotEmpty) 'fatherMiddleName': data['fatherMiddleName'],
      if ((data['fatherLastName'] ?? '').isNotEmpty) 'fatherLastName': data['fatherLastName'],
      if ((data['fatherOccupation'] ?? '').isNotEmpty) 'fatherOccupation': data['fatherOccupation'],
      if ((data['fatherLivingStatus'] ?? '').isNotEmpty) 'fatherLivingStatus': data['fatherLivingStatus'],
      if ((data['fatherPhone'] ?? '').isNotEmpty) 'fatherPhone': data['fatherPhone'],
      if ((data['fatherEmail'] ?? '').isNotEmpty) 'fatherEmail': data['fatherEmail'],
      if ((data['fatherNida'] ?? '').isNotEmpty) 'fatherNida': data['fatherNida'],
      if ((data['motherFirstName'] ?? '').isNotEmpty) 'motherFirstName': data['motherFirstName'],
      if ((data['motherMiddleName'] ?? '').isNotEmpty) 'motherMiddleName': data['motherMiddleName'],
      if ((data['motherLastName'] ?? '').isNotEmpty) 'motherLastName': data['motherLastName'],
      if ((data['motherOccupation'] ?? '').isNotEmpty) 'motherOccupation': data['motherOccupation'],
      if ((data['motherLivingStatus'] ?? '').isNotEmpty) 'motherLivingStatus': data['motherLivingStatus'],
      if ((data['motherPhone'] ?? '').isNotEmpty) 'motherPhone': data['motherPhone'],
      if ((data['motherEmail'] ?? '').isNotEmpty) 'motherEmail': data['motherEmail'],
      if ((data['motherNida'] ?? '').isNotEmpty) 'motherNida': data['motherNida'],
      if ((data['guardianFirstName'] ?? '').isNotEmpty) 'guardianFirstName': data['guardianFirstName'],
      if ((data['guardianMiddleName'] ?? '').isNotEmpty) 'guardianMiddleName': data['guardianMiddleName'],
      if ((data['guardianLastName'] ?? '').isNotEmpty) 'guardianLastName': data['guardianLastName'],
      if ((data['guardianPhone'] ?? '').isNotEmpty) 'guardianPhone': data['guardianPhone'],
      if ((data['guardianEmail'] ?? '').isNotEmpty) 'guardianEmail': data['guardianEmail'],
      if ((data['guardianNida'] ?? '').isNotEmpty) 'guardianNida': data['guardianNida'],
      if ((data['guardianRelation'] ?? '').isNotEmpty) 'guardianRelation': data['guardianRelation'],
      if ((data['healthNotes'] ?? '').isNotEmpty) 'healthNotes': data['healthNotes'],
      if ((data['emergencyContactName'] ?? '').isNotEmpty) 'emergencyContactName': data['emergencyContactName'],
      if ((data['emergencyContactPhone'] ?? '').isNotEmpty) 'emergencyContactPhone': data['emergencyContactPhone'],
      if ((data['emergencyContactRelation'] ?? '').isNotEmpty)
        'emergencyContactRelation': data['emergencyContactRelation'],
      'transportRequired': transportRequired,
      if (transportRequired && (data['route'] ?? '').isNotEmpty) ...{
        'route': data['route'],
        'assignedTransportRoute': data['route'],
      },
      if (transportRequired && (data['pickupPoint'] ?? '').isNotEmpty) ...{
        'pickupPoint': data['pickupPoint'],
        'assignedTransportPickupPoint': data['pickupPoint'],
      },
      if (transportRequired && (data['vehicle'] ?? '').isNotEmpty) 'assignedTransportVehicle': data['vehicle'],
      if (transportRequired && (data['driver'] ?? '').isNotEmpty) 'assignedTransportDriver': data['driver'],
      if (studentType == 'BOARDING' && (data['dormitory'] ?? '').isNotEmpty) 'assignedDormitory': data['dormitory'],
      if (studentType == 'BOARDING' && (data['room'] ?? '').isNotEmpty) 'assignedRoom': data['room'],
      if (studentType == 'BOARDING' && (data['bed'] ?? '').isNotEmpty) 'assignedBed': data['bed'],
    };
  }

  static String _normalizeTransferStatus(String raw) {
    final normalized = raw.trim().toUpperCase();
    if (normalized.isEmpty ||
        normalized == 'NO' ||
        normalized == 'NONE' ||
        normalized == 'N' ||
        normalized == 'FALSE' ||
        normalized == 'NOT_APPLICABLE') {
      return 'NOT_APPLICABLE';
    }
    if (normalized == 'YES' || normalized == 'Y' || normalized == 'TRUE') {
      return 'PENDING';
    }
    return normalized;
  }

  static String _columnLetter(int zeroBasedIndex) {
    var index = zeroBasedIndex;
    final chars = <String>[];
    while (index >= 0) {
      chars.add(String.fromCharCode(65 + (index % 26)));
      index = (index ~/ 26) - 1;
    }
    return chars.reversed.join();
  }

  static List<int> _injectStudentsSheetEnhancements(List<int> xlsxBytes) {
    final archive = ZipDecoder().decodeBytes(xlsxBytes);
    final updated = Archive();

    final optionColByKey = <String, int>{};
    var optIndex = 0;
    for (final key in _dropdownOptions.keys) {
      optionColByKey[key] = optIndex++;
    }

    final validations = StringBuffer();
    var validationCount = 0;
    for (var colIdx = 0; colIdx < _schema.length; colIdx++) {
      final key = _schema[colIdx].key;
      final options = _dropdownOptions[key];
      final optColIdx = optionColByKey[key];
      if (options == null || options.isEmpty || optColIdx == null) continue;

      final studentCol = _columnLetter(colIdx);
      final optCol = _columnLetter(optColIdx);
      final endOptRow = options.length + 1;
      validations.write(
        '<dataValidation type="list" allowBlank="1" showInputMessage="1" showErrorMessage="1" errorStyle="warning" '
        'promptTitle="Choose $key" prompt="Select a value from the dropdown list." '
        'sqref="${studentCol}2:${studentCol}$_templateValidationLastRow">'
        '<formula1>$optionsSheetName!\$$optCol\$2:\$$optCol\$$endOptRow</formula1>'
        '</dataValidation>',
      );
      validationCount++;
    }

    for (final file in archive) {
      if (file.name == 'xl/worksheets/sheet1.xml') {
        var xml = utf8.decode(file.content as List<int>);
        xml = xml.replaceFirst(
          RegExp(r'<sheetViews>.*?</sheetViews>'),
          '<sheetViews><sheetView tabSelected="1" workbookViewId="0">'
          '<pane ySplit="1" topLeftCell="A2" activePane="bottomLeft" state="frozen"/>'
          '<selection pane="bottomLeft" activeCell="A2" sqref="A2"/>'
          '</sheetView></sheetViews>',
        );
        if (validationCount > 0) {
          xml = xml.replaceFirst(
            '</sheetData>',
            '</sheetData><dataValidations count="$validationCount">$validations</dataValidations>',
          );
        }
        final outBytes = utf8.encode(xml);
        updated.addFile(ArchiveFile(file.name, outBytes.length, outBytes));
      } else {
        updated.addFile(file);
      }
    }

    return ZipEncoder().encode(updated) ?? xlsxBytes;
  }

  static String _resolvePrimaryContact(Map<String, String> data) {
    final explicit = (data['primaryContact'] ?? '').trim().toUpperCase();
    if (explicit == 'FATHER' || explicit == 'MOTHER' || explicit == 'GUARDIAN') return explicit;
    if ((data['fatherPhone'] ?? '').trim().isNotEmpty || (data['fatherEmail'] ?? '').trim().isNotEmpty) {
      return 'FATHER';
    }
    if ((data['motherPhone'] ?? '').trim().isNotEmpty || (data['motherEmail'] ?? '').trim().isNotEmpty) {
      return 'MOTHER';
    }
    return 'GUARDIAN';
  }

  static String _generatedAdmissionNo(int rowNumber) {
    final now = DateTime.now().toUtc();
    return 'ADM-${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}-$rowNumber-${now.millisecondsSinceEpoch % 100000}';
  }

  static bool _isEmptyRow(Map<String, String> data) {
    final keys = ['firstName', 'lastName', 'className', 'admissionNo'];
    return keys.every((k) => (data[k] ?? '').trim().isEmpty);
  }

  static bool _isExampleRow(Map<String, String> data) {
    return data['firstName'] == 'Example' &&
        data['lastName'] == 'Student' &&
        data['middleName'] == 'Middle' &&
        data['className'] == 'Form 1';
  }

  static String _normalizeHeader(String value) =>
      value.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '');

  static String? _canonicalField(String normalizedHeader) {
    for (final column in _schema) {
      if (_normalizeHeader(column.key) == normalizedHeader) return column.key;
    }
    return null;
  }

  static String _cellText(Data? cell) {
    if (cell == null || cell.value == null) return '';
    final cellValue = cell.value!;
    if (cellValue is TextCellValue) return cellValue.value.toString();
    if (cellValue is IntCellValue) return cellValue.value.toString();
    if (cellValue is DoubleCellValue) return cellValue.value.toString();
    if (cellValue is DateCellValue) {
      final year = cellValue.year;
      final month = cellValue.month;
      final day = cellValue.day;
      return '${year.toString().padLeft(4, '0')}-${month.toString().padLeft(2, '0')}-${day.toString().padLeft(2, '0')}';
    }
    if (cellValue is BoolCellValue) return cellValue.value ? 'YES' : 'NO';
    return cellValue.toString();
  }

  static bool _parseYesNo(String raw) {
    final value = raw.trim().toUpperCase();
    return value == 'YES' || value == 'Y' || value == 'TRUE' || value == '1';
  }

  static String _normalizeGender(String raw) {
    final value = raw.trim().toUpperCase();
    if (value.startsWith('F')) return 'FEMALE';
    return 'MALE';
  }

  static String _normalizeStudentType(String raw) {
    final value = raw.trim().toUpperCase().replaceAll(' ', '_');
    if (value.contains('BOARD')) return 'BOARDING';
    return 'DAY_SCHOLAR';
  }

  static String _cleanError(Object error) {
    final text = error.toString();
    if (text.startsWith('ArgumentError: ')) return text.substring('ArgumentError: '.length);
    if (text.startsWith('StateError: ')) return text.substring('StateError: '.length);
    return text;
  }
}

extension<T> on Iterable<T> {
  T? get firstOrNull {
    final iterator = this.iterator;
    if (!iterator.moveNext()) return null;
    return iterator.current;
  }
}
