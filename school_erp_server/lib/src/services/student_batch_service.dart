import 'dart:convert';

import 'package:excel/excel.dart';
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

/// Generates and parses the system Excel template for batch student admission.
class StudentBatchService {
  StudentBatchService(this._studentService);

  final StudentService _studentService;

  static const templateFileName = 'student_batch_registration_template.xlsx';
  static const dataSheetName = 'Students';

  static const _columns = <String>[
    'admissionNo',
    'firstName',
    'middleName',
    'lastName',
    'gender',
    'dateOfBirth',
    'nationality',
    'className',
    'streamName',
    'academicYear',
    'studentType',
    'religion',
    'previousSchool',
    'fatherFirstName',
    'fatherLastName',
    'fatherPhone',
    'motherFirstName',
    'motherLastName',
    'motherPhone',
    'guardianFirstName',
    'guardianLastName',
    'guardianPhone',
    'guardianRelation',
    'primaryContact',
    'transferStatus',
    'region',
    'district',
    'ward',
    'address',
    'nidaNumber',
    'fatherNida',
    'motherNida',
    'healthNotes',
    'transportRequired',
    'route',
    'pickupPoint',
  ];

  static const _requiredFields = {
    'firstName',
    'lastName',
    'dateOfBirth',
    'className',
    'streamName',
    'academicYear',
    'studentType',
  };

  List<int> generateTemplateBytes() {
    final excel = Excel.createExcel();
    excel.delete('Sheet1');
    final sheet = excel[dataSheetName];
    sheet.appendRow(_columns.map(TextCellValue.new).toList());
    sheet.appendRow([
      TextCellValue(''),
      TextCellValue('Example'),
      TextCellValue('Middle'),
      TextCellValue('Student'),
      TextCellValue('FEMALE'),
      TextCellValue('2010-05-15'),
      TextCellValue('Tanzanian'),
      TextCellValue('Form 1'),
      TextCellValue('A'),
      TextCellValue('2025–2026'),
      TextCellValue('DAY_SCHOLAR'),
      TextCellValue('Islam'),
      TextCellValue(''),
      TextCellValue('Hassan'),
      TextCellValue('Juma'),
      TextCellValue('+255712345678'),
      TextCellValue('Fatuma'),
      TextCellValue('Juma'),
      TextCellValue('+255712345679'),
      TextCellValue(''),
      TextCellValue(''),
      TextCellValue(''),
      TextCellValue(''),
      TextCellValue(''),
      TextCellValue('NO'),
      TextCellValue(''),
      TextCellValue(''),
    ]);

    final instructions = excel['Instructions'];
    instructions.appendRow([TextCellValue('Field'), TextCellValue('Required'), TextCellValue('Notes')]);
    for (final line in _instructionLines) {
      instructions.appendRow(line.map(TextCellValue.new).toList());
    }

    final encoded = excel.encode();
    if (encoded == null) {
      throw StateError('Failed to generate Excel template');
    }
    return encoded;
  }

  Future<StudentBatchRegistrationResult> registerFromExcelBytes(List<int> bytes) async {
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

    var created = 0;
    var failed = 0;
    var skipped = 0;
    final errors = <StudentBatchRowError>[];
    final items = <Map<String, dynamic>>[];

    for (var rowIndex = 1; rowIndex < sheet.rows.length; rowIndex++) {
      final row = sheet.rows[rowIndex];
      final excelRowNumber = rowIndex + 1;
      final data = _rowToMap(row, headerIndex);

      if (_isExampleRow(data)) {
        skipped++;
        continue;
      }
      if (_isEmptyRow(data)) {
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
        final student = await _studentService.createStudent(payload);
        created++;
        items.add(student.toSummary().toJson());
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

  Future<StudentBatchRegistrationResult> registerFromBase64(String fileBase64) async {
    final trimmed = fileBase64.trim();
    if (trimmed.isEmpty) throw ArgumentError('fileBase64 is required');
    final bytes = base64Decode(trimmed);
    return registerFromExcelBytes(bytes);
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

    return {
      if (admissionNo.isNotEmpty) 'admissionNo': admissionNo,
      if (admissionNo.isEmpty) 'admissionNo': _generatedAdmissionNo(rowNumber),
      'firstName': data['firstName'] ?? '',
      if ((data['middleName'] ?? '').isNotEmpty) 'middleName': data['middleName'],
      'lastName': data['lastName'] ?? '',
      'gender': _normalizeGender(data['gender'] ?? ''),
      'dateOfBirth': data['dateOfBirth'] ?? '',
      'nationality': (data['nationality'] ?? '').isNotEmpty ? data['nationality'] : 'Tanzanian',
      if ((data['nidaNumber'] ?? '').isNotEmpty) 'nidaNumber': data['nidaNumber'],
      if ((data['address'] ?? '').isNotEmpty) 'address': data['address'],
      if ((data['region'] ?? '').isNotEmpty) 'region': data['region'],
      if ((data['district'] ?? '').isNotEmpty) 'district': data['district'],
      if ((data['ward'] ?? '').isNotEmpty) 'ward': data['ward'],
      'className': data['className'] ?? '',
      'streamName': data['streamName'] ?? '',
      'academicYear': data['academicYear'] ?? '',
      'studentType': _normalizeStudentType(data['studentType'] ?? ''),
      'transferStatus': (data['transferStatus'] ?? '').isNotEmpty ? data['transferStatus'] : 'NOT_APPLICABLE',
      'primaryContact': primaryContact,
      if ((data['religion'] ?? '').isNotEmpty) 'religion': data['religion'],
      if ((data['previousSchool'] ?? '').isNotEmpty) 'previousSchool': data['previousSchool'],
      if ((data['fatherFirstName'] ?? '').isNotEmpty) 'fatherFirstName': data['fatherFirstName'],
      if ((data['fatherLastName'] ?? '').isNotEmpty) 'fatherLastName': data['fatherLastName'],
      if ((data['fatherPhone'] ?? '').isNotEmpty) 'fatherPhone': data['fatherPhone'],
      if ((data['fatherNida'] ?? '').isNotEmpty) 'fatherNida': data['fatherNida'],
      if ((data['motherFirstName'] ?? '').isNotEmpty) 'motherFirstName': data['motherFirstName'],
      if ((data['motherLastName'] ?? '').isNotEmpty) 'motherLastName': data['motherLastName'],
      if ((data['motherPhone'] ?? '').isNotEmpty) 'motherPhone': data['motherPhone'],
      if ((data['motherNida'] ?? '').isNotEmpty) 'motherNida': data['motherNida'],
      if ((data['guardianFirstName'] ?? '').isNotEmpty) 'guardianFirstName': data['guardianFirstName'],
      if ((data['guardianLastName'] ?? '').isNotEmpty) 'guardianLastName': data['guardianLastName'],
      if ((data['guardianPhone'] ?? '').isNotEmpty) 'guardianPhone': data['guardianPhone'],
      if ((data['guardianRelation'] ?? '').isNotEmpty) 'guardianRelation': data['guardianRelation'],
      if ((data['healthNotes'] ?? '').isNotEmpty) 'healthNotes': data['healthNotes'],
      'transportRequired': transportRequired,
      if (transportRequired && (data['route'] ?? '').isNotEmpty) 'route': data['route'],
      if (transportRequired && (data['pickupPoint'] ?? '').isNotEmpty) 'pickupPoint': data['pickupPoint'],
    };
  }

  static String _resolvePrimaryContact(Map<String, String> data) {
    final explicit = (data['primaryContact'] ?? '').trim().toUpperCase();
    if (explicit == 'FATHER' || explicit == 'MOTHER' || explicit == 'GUARDIAN') return explicit;
    if ((data['fatherPhone'] ?? '').trim().isNotEmpty) return 'FATHER';
    if ((data['motherPhone'] ?? '').trim().isNotEmpty) return 'MOTHER';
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
    for (final column in _columns) {
      if (_normalizeHeader(column) == normalizedHeader) return column;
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

  static final _instructionLines = <List<String>>[
    ['admissionNo', 'No', 'Leave blank to auto-generate (ADM-YYYYMMDD-row-seq)'],
    ['firstName', 'Yes', 'Student given name'],
    ['middleName', 'No', 'Optional middle name'],
    ['lastName', 'Yes', 'Student surname'],
    ['gender', 'Yes', 'MALE or FEMALE'],
    ['dateOfBirth', 'No', 'YYYY-MM-DD'],
    ['nationality', 'No', 'Defaults to Tanzanian if blank'],
    ['className', 'Yes', 'Form 1, Form 2, Form 3, Form 4, Form 5, Form 6'],
    ['streamName', 'Yes', 'A, B, C, or D'],
    ['academicYear', 'Yes', 'e.g. 2025–2026'],
    ['studentType', 'Yes', 'DAY_SCHOLAR or BOARDING'],
    ['religion', 'No', 'Christianity, Islam, Hinduism, Traditional, Other'],
    ['previousSchool', 'No', 'Previous school name if transfer'],
    ['fatherFirstName / fatherLastName / fatherPhone', 'No', 'Parent contact details'],
    ['motherFirstName / motherLastName / motherPhone', 'No', 'Parent contact details'],
    ['guardianFirstName / guardianLastName / guardianPhone / guardianRelation', 'No', 'Guardian if applicable'],
    ['healthNotes', 'No', 'Medical notes for clinic'],
    ['transportRequired', 'No', 'YES or NO'],
    ['route / pickupPoint', 'No', 'Required when transportRequired is YES'],
    ['', '', 'Delete the sample row (row 2) before uploading your data'],
  ];
}

extension<T> on Iterable<T> {
  T? get firstOrNull {
    final iterator = this.iterator;
    if (!iterator.moveNext()) return null;
    return iterator.current;
  }
}
