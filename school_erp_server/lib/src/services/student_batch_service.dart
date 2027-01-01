import 'dart:convert';

import 'package:archive/archive.dart';
import 'package:excel/excel.dart';
import 'package:school_erp_server/src/repositories/catalog_store.dart';
import 'package:school_erp_server/src/repositories/school_config_repository.dart';
import 'package:school_erp_server/src/repositories/user_repository.dart';
import 'package:school_erp_server/src/services/fee_billing_service.dart';
import 'package:school_erp_server/src/services/head_boarding_service.dart';
import 'package:school_erp_server/src/services/head_driver_service.dart';
import 'package:school_erp_server/src/services/hr_service.dart';
import 'package:school_erp_server/src/services/in_memory_fee_billing_service.dart';
import 'package:school_erp_server/src/services/school_user_provisioning_service.dart';
import 'package:school_erp_server/src/services/student_batch_template_data.dart';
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
    HeadDriverService? headDriver,
    HeadBoardingService? headBoarding,
    HrService? hr,
    CatalogStore? catalog,
    SchoolConfigRepository? schoolConfig,
  })  : _userProvisioning = userProvisioning,
        _users = users,
        _feeBilling = feeBilling,
        _headDriver = headDriver,
        _headBoarding = headBoarding,
        _hr = hr,
        _catalog = catalog,
        _schoolConfig = schoolConfig;

  final StudentService _studentService;
  SchoolUserProvisioningService? _userProvisioning;
  UserRepository? _users;
  Object? _feeBilling;
  HeadDriverService? _headDriver;
  HeadBoardingService? _headBoarding;
  HrService? _hr;
  CatalogStore? _catalog;
  SchoolConfigRepository? _schoolConfig;

  void bindUserProvisioning(SchoolUserProvisioningService? service, {UserRepository? users}) {
    _userProvisioning = service;
    if (users != null) _users = users;
  }

  void bindFeeBilling(Object? feeBillingService) => _feeBilling = feeBillingService;

  void bindTemplateDataSources({
    HeadDriverService? headDriver,
    HeadBoardingService? headBoarding,
    HrService? hr,
    CatalogStore? catalog,
    SchoolConfigRepository? schoolConfig,
  }) {
    if (headDriver != null) _headDriver = headDriver;
    if (headBoarding != null) _headBoarding = headBoarding;
    if (hr != null) _hr = hr;
    if (catalog != null) _catalog = catalog;
    if (schoolConfig != null) _schoolConfig = schoolConfig;
  }

  static const templateFileName = 'student_batch_registration_template.xlsx';
  static const dataSheetName = 'Students';
  static const optionsSheetName = 'Options';
  static const int _templateValidationLastRow = 500;

  static const List<_BatchColumnSpec> _schema = [
    _BatchColumnSpec('admissionNo', '', false, 'Leave blank to auto-generate (ADM-YYYYMMDD-row-seq)'),
    _BatchColumnSpec('bankControlNumber', '', false, 'Permanent bank control number assigned to this student for installment fee payments'),
    _BatchColumnSpec('firstName', 'Example', true, 'Student given name'),
    _BatchColumnSpec('middleName', 'Middle', false, 'Optional middle name'),
    _BatchColumnSpec('lastName', 'Student', true, 'Student surname'),
    _BatchColumnSpec('gender', 'FEMALE', true, 'Choose from dropdown: MALE or FEMALE'),
    _BatchColumnSpec('dateOfBirth', '2010-05-15', true, 'YYYY-MM-DD'),
    _BatchColumnSpec('nationality', 'Tanzanian', false, 'Choose from nationality dropdown (defaults to Tanzanian if blank)'),
    _BatchColumnSpec('religion', 'Islam', false, 'Choose from dropdown: Christianity, Islam, Hinduism, Traditional, Other'),
    _BatchColumnSpec('nidaNumber', '', false, 'Optional student NIDA (20 digits)'),
    _BatchColumnSpec('birthCertificateNo', '', false, 'Optional birth certificate number'),
    _BatchColumnSpec('bloodGroup', '', false, 'Choose blood group from dropdown (e.g. O+, A+)'),
    _BatchColumnSpec('studentPhone', '', false, 'Optional student phone number'),
    _BatchColumnSpec('studentEmail', 'example.student@school.tz', false, 'Optional student login email (creates Student Portal login automatically)'),
    _BatchColumnSpec('academicUnit', '', false, 'Dropdown: LOWER or SECONDARY (auto-inferred from className if blank)'),
    _BatchColumnSpec('division', '', false, 'Dropdown: PRE_PRIMARY, PRIMARY, SECONDARY, or A_LEVEL (auto-inferred if blank)'),
    _BatchColumnSpec('className', 'Form 1', true, 'Choose class from dropdown (e.g. Pre-Primary, Standard I-VII, Form 1-6)'),
    _BatchColumnSpec('streamName', 'A', true, 'Choose stream from dropdown (e.g. A, B, C, D)'),
    _BatchColumnSpec('academicYear', '2026', true, 'e.g. 2026 or 2025-2026'),
    _BatchColumnSpec('admissionDate', '', false, 'YYYY-MM-DD (defaults to today if blank)'),
    _BatchColumnSpec('studentType', 'DAY_SCHOLAR', true, 'Choose from dropdown: DAY_SCHOLAR or BOARDING'),
    _BatchColumnSpec('transferStatus', 'NO', false, 'Choose from dropdown: NO or YES'),
    _BatchColumnSpec('previousSchool', '', false, 'Required if transferStatus is YES / PENDING / APPROVED'),
    _BatchColumnSpec('previousSchoolHeadmasterPhone', '', false, 'Optional previous headmaster contact'),
    _BatchColumnSpec('region', 'Pwani', false, 'Day students (DAY_SCHOLAR) are Pwani only; Boarding students may choose any Tanzania region (filters District dropdown)'),
    _BatchColumnSpec('district', 'Chalinze', false, 'Choose district for the selected region (e.g. Chalinze in Pwani)'),
    _BatchColumnSpec('ward', 'Bwilingu', false, 'Choose ward for the selected district (e.g. Bwilingu, Msoga, Lugoba, or other districts across Tanzania)'),
    _BatchColumnSpec('villageStreet', 'Chalinze Junction', false, 'Choose village / street for the selected ward or type custom'),
    _BatchColumnSpec('address', '', false, 'Optional physical house/plot details'),
    _BatchColumnSpec('healthNotes', '', false, 'Allergies / medical notes for clinic'),
    _BatchColumnSpec('emergencyContactName', '', false, 'Emergency contact full name'),
    _BatchColumnSpec('emergencyContactPhone', '', false, 'Emergency contact phone'),
    _BatchColumnSpec('emergencyContactRelation', '', false, 'Emergency contact relationship'),
    _BatchColumnSpec('fatherFirstName', 'Hassan', false, 'Father given name'),
    _BatchColumnSpec('fatherMiddleName', '', false, 'Father middle name'),
    _BatchColumnSpec('fatherLastName', 'Juma', false, 'Father surname'),
    _BatchColumnSpec('fatherOccupation', '', false, 'Father occupation'),
    _BatchColumnSpec('fatherLivingStatus', 'ALIVE', false, 'Dropdown: ALIVE or DECEASED (if DECEASED, primaryContact cannot be FATHER)'),
    _BatchColumnSpec('fatherPhone', '+255712345678', false, 'Required if FATHER is primary living contact'),
    _BatchColumnSpec('fatherEmail', 'hassan.family@example.tz', false, 'Parent email (auto-creates & links Parent Portal account when alive)'),
    _BatchColumnSpec('fatherNida', '', false, 'Optional father NIDA'),
    _BatchColumnSpec('motherFirstName', 'Fatuma', false, 'Mother given name'),
    _BatchColumnSpec('motherMiddleName', '', false, 'Mother middle name'),
    _BatchColumnSpec('motherLastName', 'Juma', false, 'Mother surname'),
    _BatchColumnSpec('motherOccupation', '', false, 'Mother occupation'),
    _BatchColumnSpec('motherLivingStatus', 'ALIVE', false, 'Dropdown: ALIVE or DECEASED (if DECEASED, primaryContact cannot be MOTHER)'),
    _BatchColumnSpec('motherPhone', '+255712345679', false, 'Mother phone'),
    _BatchColumnSpec('motherEmail', '', false, 'Mother email (creates Parent Portal account if primary and alive)'),
    _BatchColumnSpec('motherNida', '', false, 'Optional mother NIDA'),
    _BatchColumnSpec('guardianFirstName', '', false, 'Guardian given name (required if both parents are DECEASED)'),
    _BatchColumnSpec('guardianMiddleName', '', false, 'Guardian middle name'),
    _BatchColumnSpec('guardianLastName', '', false, 'Guardian surname'),
    _BatchColumnSpec('guardianPhone', '', false, 'Guardian phone (required if both parents are DECEASED)'),
    _BatchColumnSpec('guardianEmail', '', false, 'Guardian email (creates Parent Portal account for guardian)'),
    _BatchColumnSpec('guardianNida', '', false, 'Optional guardian NIDA'),
    _BatchColumnSpec('guardianRelation', '', false, 'Guardian relationship'),
    _BatchColumnSpec('primaryContact', 'FATHER', false, 'Dropdown: FATHER, MOTHER, or GUARDIAN (must be ALIVE or GUARDIAN; auto-picked from living contacts if blank)'),
    _BatchColumnSpec('transportRequired', 'NO', false, 'Dropdown: YES or NO (DAY_SCHOLAR only)'),
    _BatchColumnSpec('vehicle', '', false, 'School bus dropdown (filters assigned driver & Chalinze routes; or pick driver first to filter bus)'),
    _BatchColumnSpec('driver', '', false, 'Driver dropdown (auto-filters to chosen bus driver, or choose driver first to filter bus & routes)'),
    _BatchColumnSpec('route', '', false, 'Route dropdown (filters by chosen school bus/driver; Chalinze, Pwani base routes included)'),
    _BatchColumnSpec('pickupPoint', '', false, 'Pickup stop dropdown (filters stops along chosen route)'),
    _BatchColumnSpec('dormitory', '', false, 'Dormitory/hostel dropdown when BOARDING (filters matron, room & bed)'),
    _BatchColumnSpec('matron', '', false, 'Matron/Patron dropdown (filters staff assigned to chosen dormitory)'),
    _BatchColumnSpec('room', '', false, 'Room dropdown (filters rooms in chosen dormitory)'),
    _BatchColumnSpec('bed', '', false, 'Bed dropdown (filters beds in chosen dormitory)'),
    _BatchColumnSpec('feeLabel', 'Term I Tuition', false, 'Optional fee label (auto-matches active school Fee Structure if amount blank)'),
    _BatchColumnSpec('feeAmountTzs', '', false, 'Optional tuition/fee amount in TZS to invoice immediately on upload'),
    _BatchColumnSpec('feeTermLabel', 'Term I', false, 'Optional fee term label'),
    _BatchColumnSpec('feeDueDate', '', false, 'Optional YYYY-MM-DD invoice due date'),
  ];

  static final Set<String> _requiredFields = {
    for (final col in _schema)
      if (col.required) col.key,
  };

  Future<List<int>> generateTemplateBytesForSchool({required String schoolId}) async {
    final lookup = await BatchTemplateLookupContext.load(
      schoolId: schoolId,
      headDriver: _headDriver,
      headBoarding: _headBoarding,
      hr: _hr,
      catalog: _catalog,
      schoolConfig: _schoolConfig,
    );
    return generateTemplateBytes(lookupContext: lookup);
  }

  List<int> generateTemplateBytes({BatchTemplateLookupContext? lookupContext}) {
    final context = lookupContext ??
        BatchTemplateLookupContext(
          classes: BatchTemplateLookupContext.defaultClasses,
          streams: const ['A', 'B', 'C', 'D', 'E'],
          buses: BatchTemplateLookupContext.defaultChalinzeBuses,
          drivers: BatchTemplateLookupContext.defaultChalinzeDrivers,
          routes: BatchTemplateLookupContext.chalinzeBaseRoutes.keys.toList(),
          stops: [
            for (final stops in BatchTemplateLookupContext.chalinzeBaseRoutes.values) ...stops,
          ],
          busToDrivers: {
            for (final bus in BatchTemplateLookupContext.defaultChalinzeBuses)
              bus: BatchTemplateLookupContext.defaultChalinzeDrivers,
          },
          busToRoutes: {
            for (final bus in BatchTemplateLookupContext.defaultChalinzeBuses)
              bus: BatchTemplateLookupContext.chalinzeBaseRoutes.keys.toList(),
          },
          driverToBuses: {
            for (final drv in BatchTemplateLookupContext.defaultChalinzeDrivers)
              drv: BatchTemplateLookupContext.defaultChalinzeBuses,
          },
          driverToRoutes: {
            for (final drv in BatchTemplateLookupContext.defaultChalinzeDrivers)
              drv: BatchTemplateLookupContext.chalinzeBaseRoutes.keys.toList(),
          },
          routeToStops: BatchTemplateLookupContext.chalinzeBaseRoutes,
          dormitories: BatchTemplateLookupContext.defaultDormitories,
          matrons: BatchTemplateLookupContext.defaultMatrons,
          rooms: BatchTemplateLookupContext.defaultRooms,
          beds: BatchTemplateLookupContext.defaultBeds,
          dormToMatrons: {
            for (final d in BatchTemplateLookupContext.defaultDormitories)
              d: BatchTemplateLookupContext.defaultMatrons,
          },
          dormToRooms: {
            for (final d in BatchTemplateLookupContext.defaultDormitories)
              d: BatchTemplateLookupContext.defaultRooms,
          },
          dormToBeds: {
            for (final d in BatchTemplateLookupContext.defaultDormitories)
              d: BatchTemplateLookupContext.defaultBeds,
          },
        );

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
    final sampleClass = context.classes.isNotEmpty ? context.classes.first : 'Standard I';
    final sampleUnit = context.academicUnits.isNotEmpty ? context.academicUnits.first : 'LOWER';
    final sampleDivision = context.divisions.isNotEmpty ? context.divisions.first : 'PRIMARY';
    final sampleType = context.studentTypes.isNotEmpty ? context.studentTypes.first : 'DAY_SCHOLAR';
    sheet.appendRow(
      _schema.map((c) {
        final v = switch (c.key) {
          'className' => sampleClass,
          'academicUnit' => sampleUnit,
          'division' => sampleDivision,
          'studentType' => sampleType,
          _ => c.sample,
        };
        return TextCellValue(v);
      }).toList(),
    );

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
    instructions.setColumnWidth(2, 76);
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

    final optionColumns = context.buildOptionColumns();
    final optionsSheet = excel[optionsSheetName];
    for (var c = 0; c < optionColumns.length; c++) {
      final col = optionColumns[c];
      final headerCell = optionsSheet.cell(CellIndex.indexByColumnRow(columnIndex: c, rowIndex: 0));
      headerCell.value = TextCellValue(col.header);
      headerCell.cellStyle = headerStyle;
      optionsSheet.setColumnWidth(c, 26);
      for (var r = 0; r < col.values.length; r++) {
        optionsSheet
            .cell(CellIndex.indexByColumnRow(columnIndex: c, rowIndex: r + 1))
            .value = TextCellValue(col.values[r]);
      }
    }

    final encoded = excel.encode();
    if (encoded == null) {
      throw StateError('Failed to generate Excel template');
    }
    return _injectStudentsSheetEnhancements(encoded, optionColumns);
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
    final lookup = (_schoolConfig != null || _headDriver != null || _headBoarding != null || _hr != null || _catalog != null)
        ? await BatchTemplateLookupContext.load(
            schoolId: schoolId,
            headDriver: _headDriver,
            headBoarding: _headBoarding,
            hr: _hr,
            catalog: _catalog,
            schoolConfig: _schoolConfig,
          )
        : null;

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

      if (lookup != null) {
        _enrichLinkedSelections(data, lookup);
        final rawType = _normalizeStudentType(data['studentType'] ?? '');
        if (!lookup.boardingEnabled && rawType == 'BOARDING') {
          failed++;
          errors.add(StudentBatchRowError(
            row: excelRowNumber,
            message: 'Boarding admission is not enabled for this school',
          ));
          continue;
        }
        if (!lookup.transportEnabled && _parseYesNo(data['transportRequired'] ?? '')) {
          failed++;
          errors.add(StudentBatchRowError(
            row: excelRowNumber,
            message: 'School transport is not enabled for this school',
          ));
          continue;
        }
        final resolvedClass = _matchAllowedClassName(data['className'] ?? '', lookup.classes);
        if (resolvedClass == null) {
          failed++;
          errors.add(StudentBatchRowError(
            row: excelRowNumber,
            message:
                'Class "${data['className'] ?? ''}" does not match this school level (${lookup.classes.join(', ')})',
          ));
          continue;
        }
        data['className'] = resolvedClass;
      }

      if (_normalizeStudentType(data['studentType'] ?? '') == 'DAY_SCHOLAR') {
        final rawRegion = (data['region'] ?? '').trim();
        if (rawRegion.isEmpty) {
          data['region'] = 'Pwani';
        } else if (rawRegion.toLowerCase() != 'pwani') {
          failed++;
          errors.add(StudentBatchRowError(
            row: excelRowNumber,
            message: 'Day students (DAY_SCHOLAR) are only eligible within Pwani region (select BOARDING for $rawRegion)',
          ));
          continue;
        }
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

      final fatherLiving = _normalizeLivingStatus(data['fatherLivingStatus'] ?? '');
      final motherLiving = _normalizeLivingStatus(data['motherLivingStatus'] ?? '');
      data['fatherLivingStatus'] = fatherLiving;
      data['motherLivingStatus'] = motherLiving;
      final fatherAlive = fatherLiving == 'ALIVE';
      final motherAlive = motherLiving == 'ALIVE';

      final explicitPrimary = (data['primaryContact'] ?? '').trim().toUpperCase();
      if (explicitPrimary == 'FATHER' && !fatherAlive) {
        failed++;
        errors.add(StudentBatchRowError(
          row: excelRowNumber,
          message: 'primaryContact cannot be FATHER when fatherLivingStatus is DECEASED (choose MOTHER or GUARDIAN)',
        ));
        continue;
      }
      if (explicitPrimary == 'MOTHER' && !motherAlive) {
        failed++;
        errors.add(StudentBatchRowError(
          row: excelRowNumber,
          message: 'primaryContact cannot be MOTHER when motherLivingStatus is DECEASED (choose FATHER or GUARDIAN)',
        ));
        continue;
      }

      if (!fatherAlive && !motherAlive) {
        final hasGuardianName = (data['guardianFirstName'] ?? '').trim().isNotEmpty ||
            (data['guardianLastName'] ?? '').trim().isNotEmpty;
        final hasGuardianPhone = (data['guardianPhone'] ?? '').trim().isNotEmpty;
        if (!hasGuardianName || !hasGuardianPhone) {
          failed++;
          errors.add(StudentBatchRowError(
            row: excelRowNumber,
            message: 'Guardian name and phone number are required when both parents are DECEASED',
          ));
          continue;
        }
      } else {
        final hasLivingPhone =
            (fatherAlive && (data['fatherPhone'] ?? '').trim().isNotEmpty) ||
            (motherAlive && (data['motherPhone'] ?? '').trim().isNotEmpty) ||
            (data['guardianPhone'] ?? '').trim().isNotEmpty;
        if (!hasLivingPhone) {
          failed++;
          errors.add(StudentBatchRowError(
            row: excelRowNumber,
            message: 'At least one living parent or guardian phone number is required',
          ));
          continue;
        }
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
      if ((data['bankControlNumber'] ?? '').isNotEmpty) 'bankControlNumber': data['bankControlNumber'],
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
      if ((data['address'] ?? '').isNotEmpty)
        'address': data['address']
      else if ((data['villageStreet'] ?? '').isNotEmpty)
        'address': data['villageStreet'],
      if ((data['region'] ?? '').isNotEmpty) 'region': data['region'],
      if ((data['district'] ?? '').isNotEmpty) 'district': data['district'],
      if ((data['ward'] ?? '').isNotEmpty) 'ward': data['ward'],
      if ((data['villageStreet'] ?? '').isNotEmpty) 'villageStreet': data['villageStreet'],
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
      if (transportRequired && !_isPlaceholder(data['vehicle']))
        'assignedTransportVehicle': data['vehicle'],
      if (transportRequired && !_isPlaceholder(data['driver']))
        'assignedTransportDriver': data['driver'],
      if (studentType == 'BOARDING' && (data['dormitory'] ?? '').isNotEmpty)
        'assignedDormitory': data['dormitory'],
      if (studentType == 'BOARDING' && !_isPlaceholder(data['matron']))
        'assignedMatron': data['matron'],
      if (studentType == 'BOARDING' && (data['room'] ?? '').isNotEmpty) 'assignedRoom': data['room'],
      if (studentType == 'BOARDING' && (data['bed'] ?? '').isNotEmpty) 'assignedBed': data['bed'],
    };
  }

  static bool _isPlaceholder(String? value) {
    final v = (value ?? '').trim();
    return v.isEmpty ||
        v == 'Add Bus in Transport Module' ||
        v == 'Add Driver in Transport/HR' ||
        v == 'Assign Matron/Patron in Boarding/HR';
  }

  static void _enrichLinkedSelections(Map<String, String> data, BatchTemplateLookupContext lookup) {
    if (_isPlaceholder(data['vehicle'])) data['vehicle'] = '';
    if (_isPlaceholder(data['driver'])) data['driver'] = '';
    if (_isPlaceholder(data['matron'])) data['matron'] = '';

    if (_parseYesNo(data['transportRequired'] ?? '')) {
      lookup.resolveTransport(
        vehicle: data['vehicle'] ?? '',
        driver: data['driver'] ?? '',
        route: data['route'] ?? '',
        apply: ({vehicle, driver, route}) {
          if ((data['vehicle'] ?? '').trim().isEmpty && vehicle != null) data['vehicle'] = vehicle;
          if ((data['driver'] ?? '').trim().isEmpty && driver != null) data['driver'] = driver;
          if ((data['route'] ?? '').trim().isEmpty && route != null) data['route'] = route;
        },
      );
    }

    if (_normalizeStudentType(data['studentType'] ?? '') == 'BOARDING' &&
        (data['matron'] ?? '').trim().isEmpty &&
        (data['dormitory'] ?? '').trim().isNotEmpty) {
      final matron = lookup.resolveMatronForDormitory(data['dormitory']!);
      if (matron != null && !_isPlaceholder(matron)) {
        data['matron'] = matron;
      }
    }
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

  static String _excelSanitizeFormula(String cellRef) =>
      'SUBSTITUTE(SUBSTITUTE(SUBSTITUTE(SUBSTITUTE(UPPER($cellRef)," ","_"),"/","_"),"-","_"),".","_")';

  static String _xmlEscapeText(String text) =>
      text.replaceAll('&', '&amp;').replaceAll('<', '&lt;').replaceAll('>', '&gt;');

  static String _xmlEscapeAttr(String text) =>
      _xmlEscapeText(text).replaceAll('"', '&quot;');

  static String _colRef(String fieldKey) {
    final idx = _schema.indexWhere((c) => c.key == fieldKey);
    return '${_columnLetter(idx)}2';
  }

  static String? _validationFormulaForField(String key) {
    switch (key) {
      case 'gender':
        return '=O_GEN';
      case 'nationality':
        return '=O_NAT';
      case 'religion':
        return '=O_REL';
      case 'bloodGroup':
        return '=O_BLD';
      case 'academicUnit':
        return '=O_UNI';
      case 'division':
        return '=O_DIV';
      case 'className':
        return '=O_CLS';
      case 'streamName':
        return '=O_STM';
      case 'studentType':
        return '=O_TYP';
      case 'transferStatus':
        return '=O_TRF';
      case 'region':
        final stType = _colRef('studentType');
        return '=IF(UPPER(TRIM($stType))="DAY_SCHOLAR",O_REG_PW,O_REG)';
      case 'district':
        final reg = _colRef('region');
        return '=IF(COUNTIF(O_REG,$reg)>0,INDIRECT("RG_"&${_excelSanitizeFormula(reg)}),O_DST)';
      case 'ward':
        final dist = _colRef('district');
        return '=IF(COUNTIF(O_W_D,$dist)>0,INDIRECT("DW_"&${_excelSanitizeFormula(dist)}),O_WRD)';
      case 'villageStreet':
        final ward = _colRef('ward');
        return '=IF(COUNTIF(O_S_W,$ward)>0,INDIRECT("WS_"&${_excelSanitizeFormula(ward)}),O_STR)';
      case 'fatherLivingStatus':
        return '=O_FLV';
      case 'motherLivingStatus':
        return '=O_MLV';
      case 'primaryContact':
        return '=O_PRM';
      case 'transportRequired':
        return '=O_YN';
      case 'vehicle':
        final drv = _colRef('driver');
        return '=IF(COUNTIF(O_D,$drv)>0,INDIRECT("DB_"&${_excelSanitizeFormula(drv)}),O_B)';
      case 'driver':
        final bus = _colRef('vehicle');
        return '=IF(COUNTIF(O_B,$bus)>0,INDIRECT("BD_"&${_excelSanitizeFormula(bus)}),O_D)';
      case 'route':
        final bus = _colRef('vehicle');
        final drv = _colRef('driver');
        return '=IF(COUNTIF(O_B,$bus),INDIRECT("BR_"&${_excelSanitizeFormula(bus)}),IF(COUNTIF(O_D,$drv),INDIRECT("DR_"&${_excelSanitizeFormula(drv)}),O_R))';
      case 'pickupPoint':
        final rte = _colRef('route');
        return '=IF(COUNTIF(O_R,$rte)>0,INDIRECT("RS_"&${_excelSanitizeFormula(rte)}),O_S)';
      case 'dormitory':
        return '=O_DRM';
      case 'matron':
        final dorm = _colRef('dormitory');
        return '=IF(COUNTIF(O_DRM,$dorm)>0,INDIRECT("HM_"&${_excelSanitizeFormula(dorm)}),O_MAT)';
      case 'room':
        final dorm = _colRef('dormitory');
        return '=IF(COUNTIF(O_DRM,$dorm)>0,INDIRECT("HR_"&${_excelSanitizeFormula(dorm)}),O_HRM)';
      case 'bed':
        final dorm = _colRef('dormitory');
        return '=IF(COUNTIF(O_DRM,$dorm)>0,INDIRECT("HB_"&${_excelSanitizeFormula(dorm)}),O_HBD)';
      default:
        return null;
    }
  }

  static List<int> _injectStudentsSheetEnhancements(
    List<int> xlsxBytes,
    List<TemplateOptionColumn> optionColumns,
  ) {
    final archive = ZipDecoder().decodeBytes(xlsxBytes);
    final updated = Archive();

    final definedNamesXml = StringBuffer();
    for (var colIdx = 0; colIdx < optionColumns.length; colIdx++) {
      final col = optionColumns[colIdx];
      final defName = col.definedName;
      if (defName == null || defName.isEmpty || col.values.isEmpty) continue;
      final optCol = _columnLetter(colIdx);
      final endRow = col.values.length + 1;
      definedNamesXml.write(
        '<definedName name="${_xmlEscapeAttr(defName)}">'
        '$optionsSheetName!\$$optCol\$2:\$$optCol\$$endRow'
        '</definedName>',
      );
    }

    final validations = StringBuffer();
    var validationCount = 0;
    for (var colIdx = 0; colIdx < _schema.length; colIdx++) {
      final key = _schema[colIdx].key;
      final formula = _validationFormulaForField(key);
      if (formula == null) continue;

      final studentCol = _columnLetter(colIdx);
      validations.write(
        '<dataValidation type="list" allowBlank="1" showInputMessage="1" showErrorMessage="1" errorStyle="warning" '
        'promptTitle="Choose ${_xmlEscapeAttr(key)}" prompt="Select an option from the dropdown list." '
        'sqref="${studentCol}2:${studentCol}$_templateValidationLastRow">'
        '<formula1>${_xmlEscapeText(formula)}</formula1>'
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
      } else if (file.name == 'xl/workbook.xml' && definedNamesXml.isNotEmpty) {
        var xml = utf8.decode(file.content as List<int>);
        final block = '<definedNames>$definedNamesXml</definedNames>';
        if (xml.contains('<definedNames/>')) {
          xml = xml.replaceFirst('<definedNames/>', block);
        } else if (xml.contains('</definedNames>')) {
          xml = xml.replaceFirst('</definedNames>', '$definedNamesXml</definedNames>');
        } else {
          xml = xml.replaceFirst('</sheets>', '</sheets>$block');
        }
        final outBytes = utf8.encode(xml);
        updated.addFile(ArchiveFile(file.name, outBytes.length, outBytes));
      } else {
        updated.addFile(file);
      }
    }

    return ZipEncoder().encode(updated) ?? xlsxBytes;
  }

  static String _normalizeLivingStatus(String raw) {
    return raw.trim().toUpperCase() == 'DECEASED' ? 'DECEASED' : 'ALIVE';
  }

  static String _resolvePrimaryContact(Map<String, String> data) {
    final fatherAlive = _normalizeLivingStatus(data['fatherLivingStatus'] ?? '') == 'ALIVE';
    final motherAlive = _normalizeLivingStatus(data['motherLivingStatus'] ?? '') == 'ALIVE';
    final explicit = (data['primaryContact'] ?? '').trim().toUpperCase();
    if (explicit == 'FATHER' && fatherAlive) return 'FATHER';
    if (explicit == 'MOTHER' && motherAlive) return 'MOTHER';
    if (explicit == 'GUARDIAN') return 'GUARDIAN';
    if (fatherAlive &&
        ((data['fatherPhone'] ?? '').trim().isNotEmpty ||
            (data['fatherEmail'] ?? '').trim().isNotEmpty)) {
      return 'FATHER';
    }
    if (motherAlive &&
        ((data['motherPhone'] ?? '').trim().isNotEmpty ||
            (data['motherEmail'] ?? '').trim().isNotEmpty)) {
      return 'MOTHER';
    }
    if ((data['guardianPhone'] ?? '').trim().isNotEmpty ||
        (data['guardianEmail'] ?? '').trim().isNotEmpty ||
        (data['guardianFirstName'] ?? '').trim().isNotEmpty) {
      return 'GUARDIAN';
    }
    if (fatherAlive) return 'FATHER';
    if (motherAlive) return 'MOTHER';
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

  static String? _matchAllowedClassName(String rawClass, List<String> allowed) {
    final trimmed = rawClass.trim();
    if (trimmed.isEmpty) return null;
    final normalized = _normalizeClassKey(trimmed);
    for (final c in allowed) {
      if (_normalizeClassKey(c) == normalized) return c;
    }
    return null;
  }

  static String _normalizeClassKey(String raw) {
    return raw
        .trim()
        .toLowerCase()
        .replaceAll('standard 1', 'standard i')
        .replaceAll('standard 2', 'standard ii')
        .replaceAll('standard 3', 'standard iii')
        .replaceAll('standard 4', 'standard iv')
        .replaceAll('standard 5', 'standard v')
        .replaceAll('standard 6', 'standard vi')
        .replaceAll('standard 7', 'standard vii')
        .replaceAll('form 1', 'form i')
        .replaceAll('form 2', 'form ii')
        .replaceAll('form 3', 'form iii')
        .replaceAll('form 4', 'form iv')
        .replaceAll('form 5', 'form v')
        .replaceAll('form 6', 'form vi')
        .replaceAll(RegExp(r'\s+'), ' ');
  }

  static bool _isExampleRow(Map<String, String> data) {
    return data['firstName'] == 'Example' &&
        data['lastName'] == 'Student' &&
        data['middleName'] == 'Middle';
  }

  static String _normalizeHeader(String value) =>
      value.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '');

  static String? _canonicalField(String normalizedHeader) {
    if (normalizedHeader == 'controlnumber' ||
        normalizedHeader == 'controlno' ||
        normalizedHeader == 'bankcontrolno') {
      return 'bankControlNumber';
    }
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
