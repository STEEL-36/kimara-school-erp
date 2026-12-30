import 'dart:convert';

import 'package:excel/excel.dart';
import 'package:school_erp_server/src/models/school_structure.dart';
import 'package:school_erp_server/src/repositories/school_config_repository.dart';
import 'package:school_erp_server/src/services/hr_service.dart';
import 'package:school_erp_server/src/services/school_structure_catalog.dart';
import 'package:school_erp_server/src/services/student_batch_template_data.dart';

class HrStaffBatchRowError {
  HrStaffBatchRowError({required this.row, required this.message});

  final int row;
  final String message;

  Map<String, dynamic> toJson() => {'row': row, 'message': message};
}

class HrStaffBatchRegistrationResult {
  HrStaffBatchRegistrationResult({
    required this.created,
    required this.failed,
    required this.skipped,
    required this.errors,
    required this.items,
  });

  final int created;
  final int failed;
  final int skipped;
  final List<HrStaffBatchRowError> errors;
  final List<Map<String, dynamic>> items;

  Map<String, dynamic> toJson() => {
        'created': created,
        'failed': failed,
        'skipped': skipped,
        'errors': errors.map((e) => e.toJson()).toList(),
        'items': items,
      };
}

class _StaffColumnSpec {
  const _StaffColumnSpec(this.key, this.sample, this.required, this.note);
  final String key;
  final String sample;
  final bool required;
  final String note;
}

/// Generates and imports the HR staff Excel onboarding workbook with cascading dropdowns.
/// Uploaded staff create pending account requests for the School Administrator automatically.
class HrStaffBatchService {
  HrStaffBatchService(
    this._hrService, {
    SchoolConfigRepository? schoolConfig,
  }) : _schoolConfig = schoolConfig;

  final HrService _hrService;
  SchoolConfigRepository? _schoolConfig;

  void bindSchoolConfig(SchoolConfigRepository? schoolConfig) => _schoolConfig = schoolConfig;

  static const templateFileName = 'staff_batch_registration_template.xlsx';
  static const dataSheetName = 'Staff';
  static const optionsSheetName = 'Options';
  static const int _validationLastRow = 500;

  static const Map<String, ({String roleId, String deptCode})> _designationMeta = {
    'Headmaster': (roleId: 'headmaster', deptCode: 'dept-admin'),
    'School Director': (roleId: 'schoolDirector', deptCode: 'dept-admin'),
    'Academic Master': (roleId: 'academicMaster', deptCode: 'dept-acad'),
    'Academic Staff': (roleId: 'academicStaff', deptCode: 'dept-acad'),
    'Class Teacher': (roleId: 'classTeacher', deptCode: 'dept-acad'),
    'Subject Teacher': (roleId: 'subjectTeacher', deptCode: 'dept-acad'),
    'Accountant': (roleId: 'accountsStaff', deptCode: 'dept-fin'),
    'Cashier': (roleId: 'cashier', deptCode: 'dept-fin'),
    'Procurement Accountant': (roleId: 'procurementAccountant', deptCode: 'dept-fin'),
    'Chief Accountant': (roleId: 'chiefAccountant', deptCode: 'dept-fin'),
    'HR Officer': (roleId: 'hrStaff', deptCode: 'dept-admin'),
    'School Doctor': (roleId: 'schoolDoctor', deptCode: 'dept-health'),
    'School Nurse': (roleId: 'schoolNurse', deptCode: 'dept-health'),
    'Health Officer': (roleId: 'healthOfficer', deptCode: 'dept-health'),
    'Secretary': (roleId: 'schoolSecretary', deptCode: 'dept-admin'),
    'Printing Officer': (roleId: 'printingOfficer', deptCode: 'dept-admin'),
    'Head Matron': (roleId: 'headBoarding', deptCode: 'dept-hostel'),
    'Head Patron': (roleId: 'headBoarding', deptCode: 'dept-hostel'),
    'Matron': (roleId: 'boardingGuardian', deptCode: 'dept-hostel'),
    'Patron': (roleId: 'boardingGuardian', deptCode: 'dept-hostel'),
    'Head Driver': (roleId: 'headDriver', deptCode: 'dept-transport'),
    'Driver': (roleId: 'driver', deptCode: 'dept-transport'),
    'Head of Security': (roleId: 'headSecurity', deptCode: 'dept-sec'),
    'Security Officer': (roleId: 'securityOfficer', deptCode: 'dept-sec'),
    'Security Guard': (roleId: 'securityGuard', deptCode: 'dept-sec'),
    'Discipline Officer': (roleId: 'disciplineOfficer', deptCode: 'dept-admin'),
    'Head Chef': (roleId: 'headChef', deptCode: 'dept-kitchen'),
    'Kitchen Staff': (roleId: 'kitchenStaff', deptCode: 'dept-kitchen'),
    'ICT Officer': (roleId: 'academicStaff', deptCode: 'dept-ict'),
    'Librarian': (roleId: 'academicStaff', deptCode: 'dept-acad'),
  };

  static const List<String> _teachingDesignations = [
    'Subject Teacher',
    'Class Teacher',
    'Academic Master',
    'Academic Staff',
    'Headmaster',
    'Librarian',
    'ICT Officer',
  ];

  static const List<String> _nonTeachingDesignations = [
    'School Director',
    'Chief Accountant',
    'Procurement Accountant',
    'Cashier',
    'Accountant',
    'HR Officer',
    'Secretary',
    'Printing Officer',
    'School Doctor',
    'School Nurse',
    'Health Officer',
    'Head Matron',
    'Head Patron',
    'Matron',
    'Patron',
    'Head Driver',
    'Driver',
    'Head of Security',
    'Security Officer',
    'Security Guard',
    'Discipline Officer',
    'Head Chef',
    'Kitchen Staff',
    'ICT Officer',
    'Librarian',
  ];

  static const List<String> _departmentNames = [
    'Administration',
    'Academics',
    'Finance',
    'Security',
    'Boarding',
    'Health',
    'Transport',
    'Kitchen',
    'ICT',
  ];

  static const Map<String, String> _deptAliasToIdSuffix = {
    'administration': 'dept-admin',
    'admin': 'dept-admin',
    'academics': 'dept-acad',
    'acad': 'dept-acad',
    'finance': 'dept-fin',
    'fin': 'dept-fin',
    'security': 'dept-sec',
    'sec': 'dept-sec',
    'boarding': 'dept-hostel',
    'hostel': 'dept-hostel',
    'board': 'dept-hostel',
    'health': 'dept-health',
    'transport': 'dept-transport',
    'trans': 'dept-transport',
    'kitchen': 'dept-kitchen',
    'kit': 'dept-kitchen',
    'ict': 'dept-ict',
  };

  static const List<_StaffColumnSpec> _schema = [
    _StaffColumnSpec('employeeNumber', '', false, 'Leave blank to auto-generate (EMP-YYYY-XXXX)'),
    _StaffColumnSpec('firstName', 'Example', true, 'Staff given name'),
    _StaffColumnSpec('middleName', 'Juma', false, 'Optional middle name'),
    _StaffColumnSpec('lastName', 'Teacher', true, 'Staff surname'),
    _StaffColumnSpec('gender', 'FEMALE', true, 'Dropdown: MALE or FEMALE'),
    _StaffColumnSpec('dateOfBirth', '1992-05-15', false, 'YYYY-MM-DD'),
    _StaffColumnSpec('nationality', 'Tanzanian', false, 'Dropdown: Tanzanian, Kenyan, Ugandan, etc.'),
    _StaffColumnSpec('maritalStatus', 'SINGLE', false, 'Dropdown: SINGLE, MARRIED, DIVORCED, WIDOWED'),
    _StaffColumnSpec('phone', '+255712345678', true, 'Primary staff phone number'),
    _StaffColumnSpec('altPhone', '', false, 'Optional alternative phone'),
    _StaffColumnSpec('email', 'example.staff@school.tz', false, 'Work email (used by School Administrator to issue login account)'),
    _StaffColumnSpec('nationalId', '', false, 'Optional 20-digit Tanzania NIDA number'),
    _StaffColumnSpec('tinNumber', '', false, 'Optional TRA TIN number'),
    _StaffColumnSpec('nssfNumber', '', false, 'Optional NSSF / PSSSF number'),
    _StaffColumnSpec('pensionNumber', '', false, 'Optional pension fund number'),
    _StaffColumnSpec('drivingLicenseNumber', '', false, 'Optional; format DL/TZ/12345678 (8 or 9 digits)'),
    _StaffColumnSpec('staffType', 'TEACHING', true, 'Dropdown: TEACHING or NON_TEACHING (filters Designation dropdown)'),
    _StaffColumnSpec('designation', 'Subject Teacher', true, 'Dropdown filtered by staffType (maps automatically to system role)'),
    _StaffColumnSpec('department', 'Academics', false, 'Dropdown: school department (auto-inferred from designation if blank)'),
    _StaffColumnSpec('employmentType', 'PERMANENT', true, 'Dropdown: PERMANENT, CONTRACT, PART_TIME, INTERN'),
    _StaffColumnSpec('hireDate', '', false, 'YYYY-MM-DD (defaults to today if blank)'),
    _StaffColumnSpec('status', 'ACTIVE', false, 'Dropdown: ACTIVE, ON_LEAVE, SUSPENDED'),
    _StaffColumnSpec('basicSalaryTzs', '', false, 'Monthly basic salary in TZS'),
    _StaffColumnSpec('bankName', '', false, 'Dropdown: CRDB Bank, NMB Bank, NBC Bank, etc.'),
    _StaffColumnSpec('bankAccountName', '', false, 'Bank account holder name'),
    _StaffColumnSpec('bankAccountNumber', '', false, 'Bank account number'),
    _StaffColumnSpec('bankBranch', '', false, 'Bank branch'),
    _StaffColumnSpec('mobileMoneyNumber', '', false, 'M-Pesa / Tigo Pesa / Airtel Money phone'),
    _StaffColumnSpec('region', 'Pwani', false, 'Dropdown: Tanzania region (filters District dropdown)'),
    _StaffColumnSpec('district', 'Chalinze', false, 'Dropdown filtered by selected region'),
    _StaffColumnSpec('ward', 'Bwilingu', false, 'Dropdown filtered by selected district'),
    _StaffColumnSpec('villageStreet', 'Chalinze Junction', false, 'Dropdown filtered by selected ward or custom street'),
    _StaffColumnSpec('address', '', false, 'Physical residential address'),
    _StaffColumnSpec('emergencyContactName', '', false, 'Emergency contact full name'),
    _StaffColumnSpec('emergencyContactPhone', '', false, 'Emergency contact phone'),
    _StaffColumnSpec('emergencyContactRelationship', '', false, 'Dropdown: Spouse, Parent, Sibling, etc.'),
    _StaffColumnSpec('teachingLevel', 'SECONDARY_O_LEVEL', false, 'Dropdown when TEACHING: PRE_PRIMARY, PRIMARY, SECONDARY_O_LEVEL, A_LEVEL, ALL'),
    _StaffColumnSpec('subjectsAssigned', '', false, 'Subjects taught (comma-separated, e.g. Mathematics, Physics)'),
    _StaffColumnSpec('classesAssigned', '', false, 'Dropdown of school classes / comma-separated classes'),
    _StaffColumnSpec('teachingExperienceYears', '', false, 'Years of teaching experience'),
    _StaffColumnSpec('professionalRegistrationNumber', '', false, 'TSC / professional registration number'),
    _StaffColumnSpec('teachingLicenseNumber', '', false, 'Teaching license number'),
    _StaffColumnSpec('bloodGroup', '', false, 'Dropdown: A+, A-, B+, B-, AB+, AB-, O+, O-, UNKNOWN'),
    _StaffColumnSpec('checkInMethod', 'MANUAL', false, 'Dropdown: MANUAL, BIOMETRIC, RFID, PIN'),
    _StaffColumnSpec('rfidCardNumber', '', false, 'Optional smartcard/RFID badge number'),
    _StaffColumnSpec('fingerprintId', '', false, 'Optional biometric device ID'),
  ];

  static final Set<String> _requiredFields = {
    for (final col in _schema)
      if (col.required) col.key,
  };

  Future<List<int>> generateTemplateBytesForSchool({required String schoolId}) async {
    final classSet = <String>{};
    SchoolStructure? structure;
    if (_schoolConfig != null && schoolId.isNotEmpty) {
      try {
        structure = await _schoolConfig!.getSchoolStructure(schoolId);
        if (structure == null) {
          final school = await _schoolConfig!.getSchool(schoolId);
          if (school != null) {
            structure = SchoolStructure.fromType(
              id: 'cfg-$schoolId',
              schoolId: schoolId,
              type: school.structureType,
              boardingEnabled: true,
              transportEnabled: true,
              createdAt: DateTime.now().toUtc().toIso8601String(),
            );
          }
        }
        for (final c in await _schoolConfig!.listClasses(schoolId)) {
          if (c.isActive && c.className.trim().isNotEmpty) {
            classSet.add(c.className.trim());
          }
        }
      } catch (_) {}
    }
    if (classSet.isEmpty && structure != null) {
      classSet.addAll(SchoolStructureCatalog.enabledLevelNames(structure));
    }
    if (classSet.isEmpty) {
      classSet.addAll(BatchTemplateLookupContext.defaultClasses);
    }

    List<String>? teachingFilter;
    List<String>? nonTeachingFilter;
    if (structure != null) {
      final vis = SchoolStructureCatalog.roleVisibilityFor(
        type: structure.structureType,
        structure: structure,
        enabledModules: SchoolStructureCatalog.modulesForStructure(structure).toSet(),
      );
      bool keepDesignation(String label) {
        final meta = _designationMeta[label];
        if (meta == null) return true;
        return vis[meta.roleId] ?? true;
      }

      final t = _teachingDesignations.where(keepDesignation).toList();
      final nt = _nonTeachingDesignations.where(keepDesignation).toList();
      if (t.isNotEmpty) teachingFilter = t;
      if (nt.isNotEmpty) nonTeachingFilter = nt;
    }

    final deptNames = <String>{};
    if (schoolId.isNotEmpty) {
      try {
        for (final d in await _hrService.listDepartments(schoolId)) {
          final name = '${d['name'] ?? ''}'.trim();
          if (name.isNotEmpty) deptNames.add(name);
        }
      } catch (_) {}
    }
    if (deptNames.isEmpty) deptNames.addAll(_departmentNames);

    return generateTemplateBytes(
      classes: classSet.toList(),
      departments: deptNames.toList(),
      teachingDesignations: teachingFilter,
      nonTeachingDesignations: nonTeachingFilter,
    );
  }

  List<int> generateTemplateBytes({
    List<String>? classes,
    List<String>? departments,
    List<String>? teachingDesignations,
    List<String>? nonTeachingDesignations,
  }) {
    final classOptions = classes ?? BatchTemplateLookupContext.defaultClasses;
    final departmentOptions = departments ?? _departmentNames;
    final teachingOptions = teachingDesignations ?? _teachingDesignations;
    final nonTeachingOptions = nonTeachingDesignations ?? _nonTeachingDesignations;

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
    final sampleClass = classOptions.isNotEmpty ? classOptions.first : 'Standard I';
    final sampleTeaching = teachingOptions.isNotEmpty ? teachingOptions.first : 'Subject Teacher';
    sheet.appendRow(
      _schema.map((c) {
        final v = switch (c.key) {
          'classesAssigned' => sampleClass,
          'designation' => sampleTeaching,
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
      TextCellValue('HR-FIRST FLOW'),
      TextCellValue('Info'),
      TextCellValue(
        'Uploaded staff are saved in HR and queued as Pending Account Requests for the School Administrator to create login credentials. Delete row 2 (Example) before uploading.',
      ),
    ]);

    final optionColumns = _buildOptionColumns(
      classOptions: classOptions,
      departmentOptions: departmentOptions,
      teachingOptions: teachingOptions,
      nonTeachingOptions: nonTeachingOptions,
    );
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
      throw StateError('Failed to generate HR staff Excel template');
    }

    return ExcelTemplateEnhancer.inject(
      xlsxBytes: encoded,
      optionsSheetName: optionsSheetName,
      optionColumns: optionColumns,
      totalSchemaColumns: _schema.length,
      fieldKeyAt: (i) => _schema[i].key,
      validationFormulaFor: _validationFormulaForField,
      lastValidationRow: _validationLastRow,
    );
  }

  Future<HrStaffBatchRegistrationResult> registerFromExcelBytes(
    List<int> bytes, {
    required String schoolId,
    required String actorUserId,
    required String actorRole,
  }) async {
    final excel = Excel.decodeBytes(bytes);
    final sheet = excel.tables[dataSheetName] ?? excel.tables.values.firstOrNull;
    if (sheet == null || sheet.maxRows == 0) {
      throw ArgumentError('Excel file has no Staff sheet');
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

    final departments = await _hrService.listDepartments(schoolId);

    var created = 0;
    var failed = 0;
    var skipped = 0;
    final errors = <HrStaffBatchRowError>[];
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
        errors.add(HrStaffBatchRowError(
          row: excelRowNumber,
          message: 'Missing required fields: ${missing.join(', ')}',
        ));
        continue;
      }

      try {
        final payload = _buildEmployeePayload(
          data,
          schoolId: schoolId,
          departments: departments,
          actorUserId: actorUserId,
          actorRole: actorRole,
        );
        final saved = await _hrService.createEmployee(schoolId, payload);
        created++;
        items.add({
          'id': saved['id'],
          'employeeNumber': saved['employeeNumber'],
          'fullName': saved['fullName'],
          'roleId': saved['roleId'],
          'designation': (saved['profile'] as Map?)?['designation'] ?? data['designation'],
          'departmentName': saved['departmentName'] ?? '',
          'email': saved['email'] ?? '',
          'accountStatus': (saved['profile'] as Map?)?['accountStatus'] ?? 'PENDING',
        });
      } catch (e) {
        failed++;
        errors.add(HrStaffBatchRowError(
          row: excelRowNumber,
          message: _cleanError(e),
        ));
      }
    }

    return HrStaffBatchRegistrationResult(
      created: created,
      failed: failed,
      skipped: skipped,
      errors: errors,
      items: items,
    );
  }

  Future<HrStaffBatchRegistrationResult> registerFromBase64(
    String fileBase64, {
    required String schoolId,
    required String actorUserId,
    required String actorRole,
  }) async {
    final trimmed = fileBase64.trim();
    if (trimmed.isEmpty) throw ArgumentError('fileBase64 is required');
    return registerFromExcelBytes(
      base64Decode(trimmed),
      schoolId: schoolId,
      actorUserId: actorUserId,
      actorRole: actorRole,
    );
  }

  List<TemplateOptionColumn> _buildOptionColumns({
    required List<String> classOptions,
    required List<String> departmentOptions,
    required List<String> teachingOptions,
    required List<String> nonTeachingOptions,
  }) {
    final allDesignations = {...teachingOptions, ...nonTeachingOptions}.toList();
    final allDistricts = <String>[
      for (final d in BatchTemplateLookupContext.regionDistricts.values) ...d,
    ];
    final districtsWithWards = BatchTemplateLookupContext.districtWards.keys.toList();
    final allWards = <String>{
      for (final w in BatchTemplateLookupContext.districtWards.values) ...w,
    }.toList();
    final wardsWithStreets = BatchTemplateLookupContext.chalinzeWardVillages.keys.toList();
    final allStreets = <String>{
      for (final s in BatchTemplateLookupContext.chalinzeWardVillages.values) ...s,
    }.toList();

    final cols = <TemplateOptionColumn>[
      const TemplateOptionColumn(header: 'gender', values: ['MALE', 'FEMALE'], definedName: 'S_GEN'),
      const TemplateOptionColumn(
        header: 'nationality',
        values: BatchTemplateLookupContext.nationalities,
        definedName: 'S_NAT',
      ),
      const TemplateOptionColumn(
        header: 'maritalStatus',
        values: ['SINGLE', 'MARRIED', 'DIVORCED', 'WIDOWED'],
        definedName: 'S_MAR',
      ),
      const TemplateOptionColumn(header: 'staffType', values: ['TEACHING', 'NON_TEACHING'], definedName: 'S_TYP'),
      TemplateOptionColumn(header: 'allDesignations', values: allDesignations, definedName: 'S_DES'),
      TemplateOptionColumn(header: 'teachingDesignations', values: teachingOptions, definedName: 'S_DES_T'),
      TemplateOptionColumn(
        header: 'nonTeachingDesignations',
        values: nonTeachingOptions,
        definedName: 'S_DES_NT',
      ),
      TemplateOptionColumn(header: 'department', values: departmentOptions, definedName: 'S_DEP'),
      const TemplateOptionColumn(
        header: 'employmentType',
        values: ['PERMANENT', 'CONTRACT', 'PART_TIME', 'INTERN'],
        definedName: 'S_EMP',
      ),
      const TemplateOptionColumn(header: 'status', values: ['ACTIVE', 'ON_LEAVE', 'SUSPENDED'], definedName: 'S_STS'),
      const TemplateOptionColumn(
        header: 'bankName',
        values: [
          'CRDB Bank',
          'NMB Bank',
          'NBC Bank',
          'Stanbic Bank',
          'Absa Bank',
          'DTB Tanzania',
          'Exim Bank',
          'Azania Bank',
          'PBZ',
          'Tanzania Commercial Bank',
          'Mobile Money',
          'Other',
        ],
        definedName: 'S_BNK',
      ),
      TemplateOptionColumn(
        header: 'region',
        values: BatchTemplateLookupContext.regionDistricts.keys.toList(),
        definedName: 'S_REG',
      ),
      TemplateOptionColumn(header: 'allDistricts', values: allDistricts, definedName: 'S_DST'),
      TemplateOptionColumn(header: 'districtsWithWards', values: districtsWithWards, definedName: 'S_WD'),
      TemplateOptionColumn(header: 'allWards', values: allWards, definedName: 'S_WRD'),
      TemplateOptionColumn(header: 'wardsWithStreets', values: wardsWithStreets, definedName: 'S_SW'),
      TemplateOptionColumn(header: 'allStreets', values: allStreets, definedName: 'S_STR'),
      const TemplateOptionColumn(
        header: 'emergencyRelationship',
        values: ['Spouse', 'Parent', 'Sibling', 'Child', 'Relative', 'Friend', 'Other'],
        definedName: 'S_REL',
      ),
      const TemplateOptionColumn(
        header: 'teachingLevel',
        values: ['PRE_PRIMARY', 'PRIMARY', 'SECONDARY_O_LEVEL', 'A_LEVEL', 'ALL'],
        definedName: 'S_TLV',
      ),
      TemplateOptionColumn(header: 'classesAssigned', values: classOptions, definedName: 'S_CLS'),
      const TemplateOptionColumn(
        header: 'bloodGroup',
        values: ['A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-', 'UNKNOWN'],
        definedName: 'S_BLD',
      ),
      const TemplateOptionColumn(
        header: 'checkInMethod',
        values: ['MANUAL', 'BIOMETRIC', 'RFID', 'PIN'],
        definedName: 'S_CHK',
      ),
    ];

    void addDependent(String prefix, Map<String, List<String>> mapping) {
      final seen = <String>{for (final c in cols) if (c.definedName != null) c.definedName!};
      for (final entry in mapping.entries) {
        if (entry.value.isEmpty) continue;
        final name = BatchTemplateLookupContext.sanitizeDefinedKey(prefix, entry.key);
        if (seen.contains(name)) continue;
        seen.add(name);
        cols.add(TemplateOptionColumn(header: '$prefix${entry.key}', values: entry.value, definedName: name));
      }
    }

    addDependent('SRG_', BatchTemplateLookupContext.regionDistricts);
    addDependent('SDW_', BatchTemplateLookupContext.districtWards);
    addDependent('SWS_', BatchTemplateLookupContext.chalinzeWardVillages);
    return cols;
  }

  static String _colRef(String fieldKey) {
    final idx = _schema.indexWhere((c) => c.key == fieldKey);
    return '${ExcelTemplateEnhancer.columnLetter(idx)}2';
  }

  static String? _validationFormulaForField(String key) {
    switch (key) {
      case 'gender':
        return '=S_GEN';
      case 'nationality':
        return '=S_NAT';
      case 'maritalStatus':
        return '=S_MAR';
      case 'staffType':
        return '=S_TYP';
      case 'designation':
        final st = _colRef('staffType');
        return '=IF(UPPER(TRIM($st))="TEACHING",S_DES_T,IF(UPPER(TRIM($st))="NON_TEACHING",S_DES_NT,S_DES))';
      case 'department':
        return '=S_DEP';
      case 'employmentType':
        return '=S_EMP';
      case 'status':
        return '=S_STS';
      case 'bankName':
        return '=S_BNK';
      case 'region':
        return '=S_REG';
      case 'district':
        final reg = _colRef('region');
        return '=IF(COUNTIF(S_REG,$reg)>0,INDIRECT("SRG_"&${ExcelTemplateEnhancer.excelSanitizeFormula(reg)}),S_DST)';
      case 'ward':
        final dist = _colRef('district');
        return '=IF(COUNTIF(S_WD,$dist)>0,INDIRECT("SDW_"&${ExcelTemplateEnhancer.excelSanitizeFormula(dist)}),S_WRD)';
      case 'villageStreet':
        final ward = _colRef('ward');
        return '=IF(COUNTIF(S_SW,$ward)>0,INDIRECT("SWS_"&${ExcelTemplateEnhancer.excelSanitizeFormula(ward)}),S_STR)';
      case 'emergencyContactRelationship':
        return '=S_REL';
      case 'teachingLevel':
        return '=S_TLV';
      case 'classesAssigned':
        return '=S_CLS';
      case 'bloodGroup':
        return '=S_BLD';
      case 'checkInMethod':
        return '=S_CHK';
      default:
        return null;
    }
  }

  Map<String, dynamic> _buildEmployeePayload(
    Map<String, String> data, {
    required String schoolId,
    required List<Map<String, dynamic>> departments,
    required String actorUserId,
    required String actorRole,
  }) {
    final designationText = (data['designation'] ?? '').trim();
    final meta = _resolveDesignationMeta(designationText, staffType: data['staffType'] ?? '');
    final roleId = meta.roleId;
    final departmentId = _resolveDepartmentId(
      schoolId: schoolId,
      rawDepartment: data['department'] ?? '',
      fallbackDeptCode: meta.deptCode,
      departments: departments,
    );
    final staffType = _normalizeStaffType(data['staffType'] ?? '');
    final nationalId = (data['nationalId'] ?? '').trim();
    final drivingLicense = (data['drivingLicenseNumber'] ?? '').trim();
    final address = (data['address'] ?? '').trim().isNotEmpty
        ? data['address']!.trim()
        : (data['villageStreet'] ?? '').trim();
    final today = DateTime.now().toUtc().toIso8601String().substring(0, 10);
    final salary = double.tryParse((data['basicSalaryTzs'] ?? '').replaceAll(',', '').trim());

    return {
      if ((data['employeeNumber'] ?? '').trim().isNotEmpty) 'employeeNumber': data['employeeNumber']!.trim(),
      'firstName': data['firstName']!.trim(),
      if ((data['middleName'] ?? '').trim().isNotEmpty) 'middleName': data['middleName']!.trim(),
      'lastName': data['lastName']!.trim(),
      'gender': _normalizeGender(data['gender'] ?? ''),
      'dateOfBirth': (data['dateOfBirth'] ?? '').trim(),
      'phone': data['phone']!.trim(),
      'email': (data['email'] ?? '').trim().toLowerCase(),
      'address': address,
      if (nationalId.isNotEmpty) 'nationalId': nationalId,
      if ((data['tinNumber'] ?? '').trim().isNotEmpty) 'tinNumber': data['tinNumber']!.trim(),
      if ((data['nssfNumber'] ?? '').trim().isNotEmpty) 'nssfNumber': data['nssfNumber']!.trim(),
      if ((data['pensionNumber'] ?? '').trim().isNotEmpty) 'pensionNumber': data['pensionNumber']!.trim(),
      'departmentId': departmentId,
      'roleId': roleId,
      'employmentType': (data['employmentType'] ?? 'PERMANENT').trim().toUpperCase(),
      'hireDate': (data['hireDate'] ?? '').trim().isNotEmpty ? data['hireDate']!.trim() : today,
      'status': (data['status'] ?? 'ACTIVE').trim().isNotEmpty
          ? data['status']!.trim().toUpperCase()
          : 'ACTIVE',
      if (salary != null && salary > 0) 'basicSalary': salary,
      'actorUserId': actorUserId,
      'actorRole': actorRole,
      'profile': {
        'nationality': (data['nationality'] ?? '').trim().isNotEmpty ? data['nationality']!.trim() : 'Tanzanian',
        if ((data['maritalStatus'] ?? '').trim().isNotEmpty)
          'maritalStatus': data['maritalStatus']!.trim().toUpperCase(),
        if (drivingLicense.isNotEmpty) 'drivingLicenseNumber': drivingLicense,
        if ((data['altPhone'] ?? '').trim().isNotEmpty) 'altPhone': data['altPhone']!.trim(),
        if ((data['region'] ?? '').trim().isNotEmpty) 'region': data['region']!.trim(),
        if ((data['district'] ?? '').trim().isNotEmpty) 'district': data['district']!.trim(),
        if ((data['ward'] ?? '').trim().isNotEmpty) 'ward': data['ward']!.trim(),
        if ((data['emergencyContactName'] ?? '').trim().isNotEmpty)
          'emergencyContactName': data['emergencyContactName']!.trim(),
        if ((data['emergencyContactPhone'] ?? '').trim().isNotEmpty)
          'emergencyContactPhone': data['emergencyContactPhone']!.trim(),
        if ((data['emergencyContactRelationship'] ?? '').trim().isNotEmpty)
          'emergencyContactRelationship': data['emergencyContactRelationship']!.trim(),
        'staffType': staffType,
        'designation': designationText.isNotEmpty ? designationText : roleId,
        'systemRole': roleId,
        'accountStatus': 'PENDING',
        'payrollInfo': {
          if ((data['bankName'] ?? '').trim().isNotEmpty) 'bankName': data['bankName']!.trim(),
          if ((data['bankAccountName'] ?? '').trim().isNotEmpty) 'accountName': data['bankAccountName']!.trim(),
          if ((data['bankAccountNumber'] ?? '').trim().isNotEmpty) 'accountNumber': data['bankAccountNumber']!.trim(),
          if ((data['bankBranch'] ?? '').trim().isNotEmpty) 'branch': data['bankBranch']!.trim(),
          if ((data['mobileMoneyNumber'] ?? '').trim().isNotEmpty)
            'mobileMoneyNumber': data['mobileMoneyNumber']!.trim(),
        },
        if (staffType == 'TEACHING')
          'academicInfo': {
            if ((data['teachingLevel'] ?? '').trim().isNotEmpty)
              'teachingLevel': data['teachingLevel']!.trim().toUpperCase(),
            if ((data['subjectsAssigned'] ?? '').trim().isNotEmpty)
              'subjectsAssigned': data['subjectsAssigned']!.trim(),
            if ((data['classesAssigned'] ?? '').trim().isNotEmpty)
              'classesAssigned': data['classesAssigned']!.trim(),
            if (int.tryParse((data['teachingExperienceYears'] ?? '').trim()) != null)
              'teachingExperienceYears': int.parse(data['teachingExperienceYears']!.trim()),
            if ((data['professionalRegistrationNumber'] ?? '').trim().isNotEmpty)
              'professionalRegistrationNumber': data['professionalRegistrationNumber']!.trim(),
            if ((data['teachingLicenseNumber'] ?? '').trim().isNotEmpty)
              'teachingLicenseNumber': data['teachingLicenseNumber']!.trim(),
          },
        if ((data['bloodGroup'] ?? '').trim().isNotEmpty)
          'medicalInfo': {
            'bloodGroup': data['bloodGroup']!.trim().toUpperCase(),
          },
        'attendanceInfo': {
          'checkInMethod': (data['checkInMethod'] ?? '').trim().isNotEmpty
              ? data['checkInMethod']!.trim().toUpperCase()
              : 'MANUAL',
          if ((data['rfidCardNumber'] ?? '').trim().isNotEmpty) 'rfidCardNumber': data['rfidCardNumber']!.trim(),
          if ((data['fingerprintId'] ?? '').trim().isNotEmpty) 'fingerprintId': data['fingerprintId']!.trim(),
        },
      },
    };
  }

  static ({String roleId, String deptCode}) _resolveDesignationMeta(
    String rawDesignation, {
    required String staffType,
  }) {
    final lower = rawDesignation.trim().toLowerCase();
    for (final entry in _designationMeta.entries) {
      if (entry.key.toLowerCase() == lower || entry.value.roleId.toLowerCase() == lower) {
        return entry.value;
      }
    }
    if (lower.contains('matron') || lower.contains('patron')) {
      return (roleId: lower.contains('head') ? 'headBoarding' : 'boardingGuardian', deptCode: 'dept-hostel');
    }
    if (lower.contains('driver')) {
      return (roleId: lower.contains('head') ? 'headDriver' : 'driver', deptCode: 'dept-transport');
    }
    if (lower.contains('chief account')) {
      return (roleId: 'chiefAccountant', deptCode: 'dept-fin');
    }
    if (lower.contains('procurement')) {
      return (roleId: 'procurementAccountant', deptCode: 'dept-fin');
    }
    if (lower.contains('cashier') || lower.contains('bursar')) {
      return (roleId: 'cashier', deptCode: 'dept-fin');
    }
    if (lower.contains('account')) return (roleId: 'accountsStaff', deptCode: 'dept-fin');
    if (lower.contains('nurse')) return (roleId: 'schoolNurse', deptCode: 'dept-health');
    if (lower.contains('doctor')) return (roleId: 'schoolDoctor', deptCode: 'dept-health');
    if (lower.contains('chef') || lower.contains('kitchen')) {
      return (roleId: lower.contains('head') ? 'headChef' : 'kitchenStaff', deptCode: 'dept-kitchen');
    }
    if (lower.contains('security') || lower.contains('guard')) {
      return (roleId: lower.contains('guard') ? 'securityGuard' : 'securityOfficer', deptCode: 'dept-sec');
    }
    if (_normalizeStaffType(staffType) == 'TEACHING') {
      return (roleId: 'subjectTeacher', deptCode: 'dept-acad');
    }
    return (roleId: 'schoolSecretary', deptCode: 'dept-admin');
  }

  static String _resolveDepartmentId({
    required String schoolId,
    required String rawDepartment,
    required String fallbackDeptCode,
    required List<Map<String, dynamic>> departments,
  }) {
    final clean = rawDepartment.trim().toLowerCase();
    if (clean.isNotEmpty) {
      for (final d in departments) {
        final id = '${d['id'] ?? ''}'.trim();
        final name = '${d['name'] ?? ''}'.trim().toLowerCase();
        final code = '${d['code'] ?? ''}'.trim().toLowerCase();
        if (id.toLowerCase() == clean || name == clean || code == clean) {
          return id;
        }
      }
      final suffix = _deptAliasToIdSuffix[clean];
      if (suffix != null) return '$schoolId-$suffix';
    }
    return '$schoolId-$fallbackDeptCode';
  }

  Map<String, String> _rowToMap(List<Data?> row, Map<String, int> headerIndex) {
    final map = <String, String>{};
    for (final entry in headerIndex.entries) {
      final canonical = _canonicalField(entry.key);
      if (canonical == null) continue;
      final index = entry.value;
      map[canonical] = index < row.length ? _cellText(row[index]).trim() : '';
    }
    return map;
  }

  static bool _isEmptyRow(Map<String, String> data) {
    final keys = ['firstName', 'lastName', 'phone', 'email', 'employeeNumber'];
    return keys.every((k) => (data[k] ?? '').trim().isEmpty);
  }

  static bool _isExampleRow(Map<String, String> data) {
    return data['firstName'] == 'Example' &&
        data['lastName'] == 'Teacher' &&
        data['middleName'] == 'Juma';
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

  static String _normalizeGender(String raw) {
    final value = raw.trim().toUpperCase();
    if (value.startsWith('F')) return 'FEMALE';
    return 'MALE';
  }

  static String _normalizeStaffType(String raw) {
    final value = raw.trim().toUpperCase().replaceAll(' ', '_');
    if (value.contains('NON')) return 'NON_TEACHING';
    return 'TEACHING';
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
