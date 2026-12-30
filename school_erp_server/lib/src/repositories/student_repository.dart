import 'dart:convert';

import 'package:school_erp_server/src/database/mysql_database.dart';
import 'package:school_erp_server/src/models/student_document.dart';
import 'package:school_erp_server/src/models/student_registration.dart';
import 'package:school_erp_server/src/models/student_summary.dart';
import 'package:uuid/uuid.dart';

abstract class StudentRepository {
  Future<List<StudentSummary>> listStudents({String? schoolId});
  Future<List<StudentSummary>> searchStudents({
    required String schoolId,
    required String query,
    int limit = 20,
  });
  Future<List<StudentSummary>> listStudentsForParent(String parentUserId);
  Future<String?> findParentUserIdByAdmissionNo(String admissionNo);
  Future<String?> findSchoolIdByAdmissionNo(String admissionNo);
  Future<StudentRegistration?> findStudentByControlNumber(String schoolId, String controlNumber);
  Future<StudentRegistration> createStudent(StudentRegistration registration);
  Future<StudentRegistration?> getStudent(String id);
  Future<StudentRegistration> saveStudent(StudentRegistration registration);
  Future<List<StudentRegistration>> listAllRegistrations({String? schoolId});
  Future<List<StudentRegistration>> listPendingAcademicAssignments({String? schoolId});
  Future<List<StudentRegistration>> listPendingTransportAssignments({String? schoolId});
  Future<List<StudentRegistration>> listPendingBoardingAssignments({String? schoolId});
  Future<List<StudentRegistration>> listPendingBoardingDormitoryAssignments({String? schoolId});
  Future<List<StudentRegistration>> listPendingBoardingBedAssignments({String? schoolId});
  Future<List<StudentRegistration>> listPendingFinanceAssignments({String? schoolId});

  Future<List<StudentDocument>> listDocuments(String studentId);
  Future<StudentDocument?> getDocument(String id);
  Future<StudentDocument> saveDocument(StudentDocument doc);
  Future<Map<String, String>> mapPassportPhotoDocumentIds(String schoolId);
  Future<void> recordMovement({
    required String studentId,
    required String fromClass,
    required String fromStream,
    required String toClass,
    required String toStream,
    required String reason,
    required String transferredBy,
    String? fromDivision,
    String? toDivision,
    String? fromAcademicUnit,
    String? toAcademicUnit,
  });
  Future<List<Map<String, dynamic>>> listMovementHistory(String studentId);
  Future<void> linkParentToStudent({
    required String parentUserId,
    required String studentId,
    required String relationship,
    String? phone,
  });
}

bool studentReadyForAcademicAssignment(StudentRegistration s) {
  const terminal = {'GRADUATED', 'SUSPENDED', 'TRANSFERRED', 'DECEASED'};
  if (terminal.contains(s.studentStatus)) return false;
  return s.academicApprovalStatus == 'PENDING';
}

bool studentReadyForBoardingDormitory(StudentRegistration s) =>
    s.studentType == 'BOARDING' &&
    s.academicApprovalStatus == 'ACCEPTED' &&
    s.boardingApprovalStatus == 'PENDING';

bool studentReadyForTransportAssignment(StudentRegistration s) =>
    s.studentType == 'DAY_SCHOLAR' &&
    s.transportRequired &&
    s.academicApprovalStatus == 'ACCEPTED' &&
    s.transportApprovalStatus == 'PENDING';

bool studentReadyForBoardingBedAssignment(StudentRegistration s) =>
    s.studentType == 'BOARDING' &&
    s.academicApprovalStatus == 'ACCEPTED' &&
    s.boardingApprovalStatus == 'DORMITORY_ASSIGNED';

bool studentReadyForFinanceAssignment(StudentRegistration s) =>
    s.departmentsReadyForFinance && s.financeApprovalStatus == 'PENDING';

class InMemoryStudentRepository implements StudentRepository {
  InMemoryStudentRepository._();
  static final shared = InMemoryStudentRepository._();
  factory InMemoryStudentRepository() => shared;

  final _registrations = <String, StudentRegistration>{};
  final _documents = <String, StudentDocument>{};

  @override
  Future<List<StudentSummary>> listStudents({String? schoolId}) async {
    var values = _registrations.values;
    if (schoolId != null && schoolId.isNotEmpty) {
      values = values.where((s) => s.schoolId == schoolId);
    }
    return values.map((e) => e.toSummary()).toList();
  }

  @override
  Future<List<StudentSummary>> searchStudents({
    required String schoolId,
    required String query,
    int limit = 20,
  }) async {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return [];
    return _registrations.values
        .where((s) => s.schoolId == schoolId)
        .where((s) {
          final haystack =
              '${s.fullName} ${s.admissionNo} ${s.bankControlNumber ?? ''} ${s.className} ${s.streamName}'
                  .toLowerCase();
          return haystack.contains(q);
        })
        .take(limit)
        .map((e) => e.toSummary())
        .toList();
  }

  @override
  Future<StudentRegistration?> findStudentByControlNumber(String schoolId, String controlNumber) async {
    final needle = controlNumber.trim().toUpperCase();
    if (needle.isEmpty) return null;
    for (final entry in _registrations.values) {
      if (entry.schoolId != schoolId) continue;
      if ((entry.bankControlNumber ?? '').trim().toUpperCase() == needle) return entry;
    }
    return null;
  }

  static final _parentLinks = <String, List<String>>{};
  static final _parentLinkMeta = <String, Map<String, String>>{};
  static final _studentParentUser = <String, String>{};

  static void linkParentStudent(String parentUserId, String studentId) {
    final links = _parentLinks.putIfAbsent(parentUserId, () => []);
    if (!links.contains(studentId)) links.add(studentId);
  }

  @override
  Future<void> linkParentToStudent({
    required String parentUserId,
    required String studentId,
    required String relationship,
    String? phone,
  }) async {
    linkParentStudent(parentUserId, studentId);
    _studentParentUser[studentId] = parentUserId;
    _parentLinkMeta['$parentUserId:$studentId'] = {
      'relationship': relationship,
      if (phone != null && phone.isNotEmpty) 'phone': phone,
    };
  }

  @override
  Future<String?> findParentUserIdByAdmissionNo(String admissionNo) async {
    final needle = admissionNo.trim().toLowerCase();
    if (needle.isEmpty) return null;
    for (final entry in _registrations.entries) {
      if (entry.value.admissionNo.trim().toLowerCase() != needle) continue;
      return _studentParentUser[entry.key];
    }
    return null;
  }

  @override
  Future<String?> findSchoolIdByAdmissionNo(String admissionNo) async {
    final needle = admissionNo.trim().toLowerCase();
    if (needle.isEmpty) return null;
    for (final entry in _registrations.entries) {
      if (entry.value.admissionNo.trim().toLowerCase() != needle) continue;
      return entry.value.schoolId;
    }
    return null;
  }

  static List<String> linkedStudentIds(String parentUserId) =>
      List<String>.from(_parentLinks[parentUserId] ?? const []);

  @override
  Future<List<StudentSummary>> listStudentsForParent(String parentUserId) async {
    final ids = _parentLinks[parentUserId] ?? [];
    return ids
        .map((id) => _registrations[id]?.toSummary())
        .whereType<StudentSummary>()
        .toList();
  }

  @override
  Future<StudentRegistration> createStudent(StudentRegistration registration) async {
    if (_registrations.values.any((s) => s.admissionNo == registration.admissionNo)) {
      throw StateError('Admission number already exists');
    }
    final ctrl = (registration.bankControlNumber ?? '').trim().toUpperCase();
    if (ctrl.isNotEmpty &&
        _registrations.values.any(
          (s) => s.schoolId == registration.schoolId && (s.bankControlNumber ?? '').trim().toUpperCase() == ctrl,
        )) {
      throw StateError('Bank control number already assigned to another student');
    }
    _registrations[registration.id] = registration;
    return registration;
  }

  @override
  Future<StudentRegistration?> getStudent(String id) async => _registrations[id];

  @override
  Future<StudentRegistration> saveStudent(StudentRegistration registration) async {
    final ctrl = (registration.bankControlNumber ?? '').trim().toUpperCase();
    if (ctrl.isNotEmpty &&
        _registrations.values.any(
          (s) =>
              s.id != registration.id &&
              s.schoolId == registration.schoolId &&
              (s.bankControlNumber ?? '').trim().toUpperCase() == ctrl,
        )) {
      throw StateError('Bank control number already assigned to another student');
    }
    _registrations[registration.id] = registration;
    return registration;
  }

  @override
  Future<List<StudentRegistration>> listAllRegistrations({String? schoolId}) async =>
      _registrations.values
          .where((s) => schoolId == null || schoolId.isEmpty || s.schoolId == schoolId)
          .toList();

  @override
  Future<List<StudentRegistration>> listPendingAcademicAssignments({String? schoolId}) async =>
      _registrations.values
          .where(studentReadyForAcademicAssignment)
          .where((s) => schoolId == null || schoolId.isEmpty || s.schoolId == schoolId)
          .toList();

  @override
  Future<List<StudentRegistration>> listPendingTransportAssignments({String? schoolId}) async =>
      _registrations.values
          .where(studentReadyForTransportAssignment)
          .where((s) => schoolId == null || schoolId.isEmpty || s.schoolId == schoolId)
          .toList();

  @override
  Future<List<StudentRegistration>> listPendingBoardingAssignments({String? schoolId}) async =>
      _registrations.values
          .where(
            (s) =>
                studentReadyForBoardingDormitory(s) || studentReadyForBoardingBedAssignment(s),
          )
          .where((s) => schoolId == null || schoolId.isEmpty || s.schoolId == schoolId)
          .toList();

  @override
  Future<List<StudentRegistration>> listPendingBoardingDormitoryAssignments({String? schoolId}) async =>
      _registrations.values
          .where(studentReadyForBoardingDormitory)
          .where((s) => schoolId == null || schoolId.isEmpty || s.schoolId == schoolId)
          .toList();

  @override
  Future<List<StudentRegistration>> listPendingBoardingBedAssignments({String? schoolId}) async =>
      _registrations.values
          .where(studentReadyForBoardingBedAssignment)
          .where((s) => schoolId == null || schoolId.isEmpty || s.schoolId == schoolId)
          .toList();

  @override
  Future<List<StudentRegistration>> listPendingFinanceAssignments({String? schoolId}) async =>
      _registrations.values
          .where(studentReadyForFinanceAssignment)
          .where((s) => schoolId == null || schoolId.isEmpty || s.schoolId == schoolId)
          .toList();

  @override
  Future<List<StudentDocument>> listDocuments(String studentId) async => _documents.values
      .where((d) => d.studentId == studentId)
      .map(
        (d) => StudentDocument(
          id: d.id,
          schoolId: d.schoolId,
          studentId: d.studentId,
          documentType: d.documentType,
          fileName: d.fileName,
          fileUrl: d.fileUrl,
          version: d.version,
          uploadedAt: d.uploadedAt,
          mimeType: d.mimeType,
        ),
      )
      .toList();

  @override
  Future<Map<String, String>> mapPassportPhotoDocumentIds(String schoolId) async {
    final map = <String, String>{};
    for (final doc in _documents.values) {
      if (doc.schoolId != schoolId || doc.documentType != 'PASSPORT_PHOTO') continue;
      map[doc.studentId] = doc.id;
    }
    return map;
  }

  @override
  Future<StudentDocument?> getDocument(String id) async => _documents[id];

  @override
  Future<StudentDocument> saveDocument(StudentDocument doc) async {
    _documents[doc.id] = doc;
    return doc;
  }

  @override
  Future<void> recordMovement({
    required String studentId,
    required String fromClass,
    required String fromStream,
    required String toClass,
    required String toStream,
    required String reason,
    required String transferredBy,
    String? fromDivision,
    String? toDivision,
    String? fromAcademicUnit,
    String? toAcademicUnit,
  }) async {
    StudentMovementStore.record(
      studentId: studentId,
      fromClass: fromClass,
      fromStream: fromStream,
      toClass: toClass,
      toStream: toStream,
      reason: reason,
      transferredBy: transferredBy,
      fromDivision: fromDivision,
      toDivision: toDivision,
      fromAcademicUnit: fromAcademicUnit,
      toAcademicUnit: toAcademicUnit,
    );
  }

  @override
  Future<List<Map<String, dynamic>>> listMovementHistory(String studentId) async =>
      StudentMovementStore.list(studentId);
}

/// Cross-repository student class/stream movement log (until dedicated MySQL table).
class StudentMovementStore {
  static final _items = <String, List<Map<String, dynamic>>>{};

  static void record({
    required String studentId,
    required String fromClass,
    required String fromStream,
    required String toClass,
    required String toStream,
    required String reason,
    required String transferredBy,
    String? fromDivision,
    String? toDivision,
    String? fromAcademicUnit,
    String? toAcademicUnit,
  }) {
    final entry = {
      'id': 'mv-${DateTime.now().millisecondsSinceEpoch}',
      'studentId': studentId,
      'fromClass': fromClass,
      'fromStream': fromStream,
      'toClass': toClass,
      'toStream': toStream,
      'fromDivision': fromDivision,
      'toDivision': toDivision,
      'fromAcademicUnit': fromAcademicUnit,
      'toAcademicUnit': toAcademicUnit,
      'reason': reason,
      'transferredBy': transferredBy,
      'transferredAt': DateTime.now().toUtc().toIso8601String(),
    };
    final list = _items.putIfAbsent(studentId, () => []);
    list.insert(0, entry);
  }

  static List<Map<String, dynamic>> list(String studentId) =>
      List<Map<String, dynamic>>.from(_items[studentId] ?? const []);
}

class MysqlStudentRepository implements StudentRepository {
  MysqlStudentRepository(this._db);

  static const _uuid = Uuid();

  final MysqlDatabase _db;

  @override
  Future<List<StudentSummary>> listStudents({String? schoolId}) async {
    final registrations = await _allRegistrations(schoolId: schoolId);
    return registrations.map((e) => e.toSummary()).toList();
  }

  @override
  Future<List<StudentSummary>> searchStudents({
    required String schoolId,
    required String query,
    int limit = 20,
  }) async {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return [];
    final pattern = '%$q%';
    final conn = await _db.connection();
    final result = await conn.execute(
      '''
      SELECT id, school_id, admission_no, bank_control_number, first_name, last_name,
             student_type, class_name, stream_name, registration_json
      FROM students
      WHERE school_id = :schoolId
        AND (
          LOWER(CONCAT(first_name, ' ', last_name)) LIKE :pattern
          OR LOWER(admission_no) LIKE :pattern
          OR LOWER(COALESCE(bank_control_number, '')) LIKE :pattern
          OR LOWER(class_name) LIKE :pattern
          OR LOWER(stream_name) LIKE :pattern
        )
      ORDER BY last_name, first_name
      LIMIT :lim
      ''',
      {'schoolId': schoolId, 'pattern': pattern, 'lim': limit},
    );
    return result.rows
        .map((row) => _registrationFromRow(row.assoc()))
        .whereType<StudentRegistration>()
        .map((e) => e.toSummary())
        .toList();
  }

  @override
  Future<List<StudentSummary>> listStudentsForParent(String parentUserId) async {
    final conn = await _db.connection();
    final result = await conn.execute(
      '''
      SELECT s.id, s.school_id, s.admission_no, s.first_name, s.last_name,
             s.student_type, s.class_name, s.stream_name, s.registration_json
      FROM students s
      JOIN student_parents sp ON sp.student_id = s.id
      JOIN parents p ON p.id = sp.parent_id
      WHERE p.user_id = :userId
      ''',
      {'userId': parentUserId},
    );
    return result.rows
        .map((row) => _registrationFromRow(row.assoc()))
        .whereType<StudentRegistration>()
        .map((e) => e.toSummary())
        .toList();
  }

  @override
  Future<StudentRegistration?> findStudentByControlNumber(String schoolId, String controlNumber) async {
    final needle = controlNumber.trim();
    if (needle.isEmpty) return null;
    final conn = await _db.connection();
    try {
      final result = await conn.execute(
        '''
        SELECT id, school_id, admission_no, bank_control_number, first_name, last_name,
               student_type, class_name, stream_name, registration_json
        FROM students
        WHERE school_id = :schoolId AND UPPER(TRIM(COALESCE(bank_control_number, ''))) = UPPER(TRIM(:ctrl))
        LIMIT 1
        ''',
        {'schoolId': schoolId, 'ctrl': needle},
      );
      if (result.rows.isNotEmpty) {
        return _registrationFromRow(result.rows.first.assoc());
      }
    } on Object {
      // Fall back to scanning registrations below if column not yet migrated.
    }
    final all = await _allRegistrations(schoolId: schoolId);
    for (final s in all) {
      if ((s.bankControlNumber ?? '').trim().toUpperCase() == needle.toUpperCase()) {
        return s;
      }
    }
    return null;
  }

  @override
  Future<String?> findParentUserIdByAdmissionNo(String admissionNo) async {
    final needle = admissionNo.trim();
    if (needle.isEmpty) return null;
    final conn = await _db.connection();
    final result = await conn.execute(
      '''
      SELECT p.user_id
      FROM students s
      INNER JOIN student_parents sp ON sp.student_id = s.id
      INNER JOIN parents p ON p.id = sp.parent_id
      WHERE LOWER(TRIM(s.admission_no)) = LOWER(TRIM(:admissionNo))
      LIMIT 1
      ''',
      {'admissionNo': needle},
    );
    if (result.rows.isEmpty) return null;
    final userId = result.rows.first.assoc()['user_id']?.toString() ?? '';
    return userId.isEmpty ? null : userId;
  }

  @override
  Future<String?> findSchoolIdByAdmissionNo(String admissionNo) async {
    final needle = admissionNo.trim();
    if (needle.isEmpty) return null;
    final conn = await _db.connection();
    final result = await conn.execute(
      '''
      SELECT s.school_id
      FROM students s
      WHERE LOWER(TRIM(s.admission_no)) = LOWER(TRIM(:admissionNo))
      LIMIT 1
      ''',
      {'admissionNo': needle},
    );
    if (result.rows.isEmpty) return null;
    final schoolId = result.rows.first.assoc()['school_id']?.toString() ?? '';
    return schoolId.isEmpty ? null : schoolId;
  }

  @override
  Future<void> linkParentToStudent({
    required String parentUserId,
    required String studentId,
    required String relationship,
    String? phone,
  }) async {
    final conn = await _db.connection();
    final now = DateTime.now().toUtc().toIso8601String().substring(0, 19);
    final parentPhone = (phone ?? '').trim().isNotEmpty ? phone!.trim() : 'UNKNOWN';

    final existingParent = await conn.execute(
      'SELECT id FROM parents WHERE user_id = :userId LIMIT 1',
      {'userId': parentUserId},
    );

    String parentId;
    if (existingParent.rows.isEmpty) {
      final candidate = 'par-$parentUserId';
      parentId = candidate.length <= 36 ? candidate : _uuid.v4();
      await conn.execute(
        '''
        INSERT INTO parents (id, user_id, phone, address, created_at)
        VALUES (:id, :userId, :phone, NULL, :createdAt)
        ''',
        {'id': parentId, 'userId': parentUserId, 'phone': parentPhone, 'createdAt': now},
      );
    } else {
      parentId = existingParent.rows.first.assoc()['id'] ?? '';
    }

    final compositeLinkId = 'sp-$studentId-$parentId';
    final linkId = compositeLinkId.length <= 36 ? compositeLinkId : _uuid.v4();
    await conn.execute(
      '''
      INSERT INTO student_parents (id, student_id, parent_id, relationship, created_at)
      VALUES (:id, :studentId, :parentId, :relationship, :createdAt)
      ON DUPLICATE KEY UPDATE relationship = VALUES(relationship)
      ''',
      {
        'id': linkId,
        'studentId': studentId,
        'parentId': parentId,
        'relationship': relationship,
        'createdAt': now,
      },
    );
  }

  @override
  Future<StudentRegistration> createStudent(StudentRegistration registration) async {
    final conn = await _db.connection();
    final createdAt = DateTime.now().toUtc().toIso8601String().substring(0, 19);
    final registrationJson = jsonEncode(registration.toJson());
    final ctrl = (registration.bankControlNumber ?? '').trim();
    try {
      await conn.execute(
        '''
        INSERT INTO students (
          id, school_id, admission_no, bank_control_number, first_name, last_name,
          student_type, class_name, stream_name, created_at, registration_json
        )
        VALUES (
          :id, :schoolId, :admissionNo, :bankControlNumber, :firstName, :lastName,
          :studentType, :className, :streamName, :createdAt, :registrationJson
        )
        ''',
        {
          'id': registration.id,
          'schoolId': registration.schoolId,
          'admissionNo': registration.admissionNo,
          'bankControlNumber': ctrl.isEmpty ? null : ctrl,
          'firstName': registration.firstName,
          'lastName': registration.lastName,
          'studentType': registration.studentType,
          'className': registration.className,
          'streamName': registration.streamName,
          'createdAt': createdAt,
          'registrationJson': registrationJson,
        },
      );
    } on Object {
      await conn.execute(
        '''
        INSERT INTO students (
          id, school_id, admission_no, first_name, last_name,
          student_type, class_name, stream_name, created_at
        )
        VALUES (
          :id, :schoolId, :admissionNo, :firstName, :lastName,
          :studentType, :className, :streamName, :createdAt
        )
        ''',
        {
          'id': registration.id,
          'schoolId': registration.schoolId,
          'admissionNo': registration.admissionNo,
          'firstName': registration.firstName,
          'lastName': registration.lastName,
          'studentType': registration.studentType,
          'className': registration.className,
          'streamName': registration.streamName,
          'createdAt': createdAt,
        },
      );
    }
    return registration;
  }

  @override
  Future<StudentRegistration?> getStudent(String id) async {
    final conn = await _db.connection();
    final result = await conn.execute(
      '''
      SELECT id, school_id, admission_no, first_name, last_name,
             student_type, class_name, stream_name, registration_json
      FROM students WHERE id = :id
      ''',
      {'id': id},
    );
    if (result.rows.isEmpty) return null;
    return _registrationFromRow(result.rows.first.assoc());
  }

  @override
  Future<StudentRegistration> saveStudent(StudentRegistration registration) async {
    final conn = await _db.connection();
    final registrationJson = jsonEncode(registration.toJson());
    final ctrl = (registration.bankControlNumber ?? '').trim();
    try {
      await conn.execute(
        '''
        UPDATE students
        SET admission_no = :admissionNo,
            bank_control_number = :bankControlNumber,
            first_name = :firstName, last_name = :lastName,
            student_type = :studentType, class_name = :className, stream_name = :streamName,
            registration_json = :registrationJson
        WHERE id = :id
        ''',
        {
          'id': registration.id,
          'admissionNo': registration.admissionNo,
          'bankControlNumber': ctrl.isEmpty ? null : ctrl,
          'firstName': registration.firstName,
          'lastName': registration.lastName,
          'studentType': registration.studentType,
          'className': registration.className,
          'streamName': registration.streamName,
          'registrationJson': registrationJson,
        },
      );
    } on Object {
      await conn.execute(
        '''
        UPDATE students
        SET admission_no = :admissionNo, first_name = :firstName, last_name = :lastName,
            student_type = :studentType, class_name = :className, stream_name = :streamName
        WHERE id = :id
        ''',
        {
          'id': registration.id,
          'admissionNo': registration.admissionNo,
          'firstName': registration.firstName,
          'lastName': registration.lastName,
          'studentType': registration.studentType,
          'className': registration.className,
          'streamName': registration.streamName,
        },
      );
    }
    return registration;
  }

  @override
  Future<List<StudentRegistration>> listAllRegistrations({String? schoolId}) async {
    final merged = await _allRegistrations(schoolId: schoolId);
    return merged;
  }

  @override
  Future<List<StudentRegistration>> listPendingAcademicAssignments({String? schoolId}) async =>
      _filterPending(await _allRegistrations(schoolId: schoolId), studentReadyForAcademicAssignment);

  @override
  Future<List<StudentRegistration>> listPendingTransportAssignments({String? schoolId}) async =>
      _filterPending(await _allRegistrations(schoolId: schoolId), studentReadyForTransportAssignment);

  @override
  Future<List<StudentRegistration>> listPendingBoardingAssignments({String? schoolId}) async =>
      _filterPending(
        await _allRegistrations(schoolId: schoolId),
        (s) => studentReadyForBoardingDormitory(s) || studentReadyForBoardingBedAssignment(s),
      );

  @override
  Future<List<StudentRegistration>> listPendingBoardingDormitoryAssignments({String? schoolId}) async =>
      _filterPending(await _allRegistrations(schoolId: schoolId), studentReadyForBoardingDormitory);

  @override
  Future<List<StudentRegistration>> listPendingBoardingBedAssignments({String? schoolId}) async =>
      _filterPending(await _allRegistrations(schoolId: schoolId), studentReadyForBoardingBedAssignment);

  @override
  Future<List<StudentRegistration>> listPendingFinanceAssignments({String? schoolId}) async =>
      _filterPending(await _allRegistrations(schoolId: schoolId), studentReadyForFinanceAssignment);

  List<StudentRegistration> _filterPending(
    List<StudentRegistration> items,
    bool Function(StudentRegistration s) test,
  ) =>
      items.where(test).toList();

  Future<List<StudentRegistration>> _allRegistrations({String? schoolId}) async {
    final conn = await _db.connection();
    final result = await _queryStudentRegistrations(conn, schoolId: schoolId);
    return result.rows
        .map((row) => _registrationFromRow(row.assoc()))
        .whereType<StudentRegistration>()
        .toList();
  }

  Future<dynamic> _queryStudentRegistrations(dynamic conn, {String? schoolId}) async {
    const withJson = '''
            SELECT id, school_id, admission_no, bank_control_number, first_name, last_name,
                   student_type, class_name, stream_name, registration_json
            FROM students''';
    const withoutControl = '''
            SELECT id, school_id, admission_no, first_name, last_name,
                   student_type, class_name, stream_name, registration_json
            FROM students''';
    const withoutJson = '''
            SELECT id, school_id, admission_no, first_name, last_name,
                   student_type, class_name, stream_name
            FROM students''';
    final where = schoolId != null && schoolId.isNotEmpty ? ' WHERE school_id = :schoolId' : '';
    final params = schoolId != null && schoolId.isNotEmpty ? {'schoolId': schoolId} : null;
    try {
      return await conn.execute('$withJson$where', params);
    } on Object {
      try {
        return await conn.execute('$withoutControl$where', params);
      } on Object {
        return conn.execute('$withoutJson$where', params);
      }
    }
  }

  StudentRegistration? _registrationFromRow(Map<String, dynamic> data) {
    final id = data['id']?.toString() ?? '';
    if (id.isEmpty) return null;

    final colCtrl = data['bank_control_number']?.toString().trim();
    final rawJson = data['registration_json'];
    if (rawJson != null && rawJson.toString().isNotEmpty) {
      try {
        final decoded = Map<String, dynamic>.from((rawJson is String ? jsonDecode(rawJson) : rawJson) as Map);
        if (colCtrl != null && colCtrl.isNotEmpty && (decoded['bankControlNumber']?.toString().trim().isEmpty ?? true)) {
          decoded['bankControlNumber'] = colCtrl;
        }
        return StudentRegistration.fromJson(decoded);
      } catch (_) {
        // Fall through to column-based reconstruction.
      }
    }

    final studentType = data['student_type']?.toString() ?? 'DAY_SCHOLAR';
    return StudentRegistration(
      id: id,
      schoolId: data['school_id']?.toString() ?? '',
      admissionNo: data['admission_no']?.toString() ?? '',
      bankControlNumber: (colCtrl != null && colCtrl.isNotEmpty) ? colCtrl : null,
      firstName: data['first_name']?.toString() ?? '',
      lastName: data['last_name']?.toString() ?? '',
      gender: 'MALE',
      className: data['class_name']?.toString() ?? '',
      streamName: data['stream_name']?.toString() ?? '',
      academicYear: '',
      studentType: studentType,
      studentStatus: 'PENDING_APPROVAL',
      academicApprovalStatus: 'PENDING',
      transportApprovalStatus: 'NOT_APPLICABLE',
      boardingApprovalStatus: studentType == 'BOARDING' ? 'PENDING' : 'NOT_APPLICABLE',
      financeApprovalStatus: 'PENDING',
    );
  }

  @override
  Future<Map<String, String>> mapPassportPhotoDocumentIds(String schoolId) async {
    final conn = await _db.connection();
    try {
      final result = await conn.execute(
        '''
        SELECT d.student_id, d.id
        FROM student_documents d
        INNER JOIN (
          SELECT student_id, MAX(uploaded_at) AS max_uploaded
          FROM student_documents
          WHERE school_id = :schoolId AND document_type = 'PASSPORT_PHOTO'
          GROUP BY student_id
        ) latest ON d.student_id = latest.student_id AND d.uploaded_at = latest.max_uploaded
        WHERE d.school_id = :schoolId AND d.document_type = 'PASSPORT_PHOTO'
        ''',
        {'schoolId': schoolId},
      );
      final map = <String, String>{};
      for (final row in result.rows) {
        final d = row.assoc();
        final studentId = d['student_id']?.toString() ?? '';
        final documentId = d['id']?.toString() ?? '';
        if (studentId.isNotEmpty && documentId.isNotEmpty) {
          map[studentId] = documentId;
        }
      }
      return map;
    } on Object {
      return {};
    }
  }

  @override
  Future<List<StudentDocument>> listDocuments(String studentId) async {
    final conn = await _db.connection();
    try {
      final result = await conn.execute(
        '''
        SELECT id, school_id, student_id, document_type, file_name, mime_type, file_url, version, uploaded_at
        FROM student_documents WHERE student_id = :studentId ORDER BY uploaded_at DESC
        ''',
        {'studentId': studentId},
      );
      return result.rows.map((r) {
        final d = r.assoc();
        return StudentDocument(
          id: d['id'] ?? '',
          schoolId: d['school_id'] ?? '',
          studentId: d['student_id'] ?? '',
          documentType: d['document_type'] ?? '',
          fileName: d['file_name'] ?? '',
          fileUrl: d['file_url'] ?? '',
          version: int.tryParse('${d['version']}') ?? 1,
          uploadedAt: d['uploaded_at']?.toString() ?? '',
          mimeType: d['mime_type']?.toString(),
        );
      }).toList();
    } on Object {
      return [];
    }
  }

  @override
  Future<StudentDocument?> getDocument(String id) async {
    final conn = await _db.connection();
    try {
      final result = await conn.execute(
        'SELECT * FROM student_documents WHERE id = :id LIMIT 1',
        {'id': id},
      );
      if (result.rows.isEmpty) return null;
      final d = result.rows.first.assoc();
      return StudentDocument(
        id: d['id'] ?? '',
        schoolId: d['school_id'] ?? '',
        studentId: d['student_id'] ?? '',
        documentType: d['document_type'] ?? '',
        fileName: d['file_name'] ?? '',
        fileUrl: d['file_url'] ?? '',
        version: int.tryParse('${d['version']}') ?? 1,
        uploadedAt: d['uploaded_at']?.toString() ?? '',
        mimeType: d['mime_type']?.toString(),
        fileContent: d['file_content']?.toString(),
      );
    } on Object {
      return null;
    }
  }

  @override
  Future<StudentDocument> saveDocument(StudentDocument doc) async {
    final conn = await _db.connection();
    await conn.execute(
      '''
      INSERT INTO student_documents (id, school_id, student_id, document_type, file_name, mime_type, file_url, file_content, version, uploaded_at)
      VALUES (:id, :schoolId, :studentId, :type, :name, :mime, :url, :content, :ver, NOW())
      ON DUPLICATE KEY UPDATE
        file_name = VALUES(file_name),
        mime_type = VALUES(mime_type),
        file_url = VALUES(file_url),
        file_content = VALUES(file_content),
        version = VALUES(version),
        uploaded_at = NOW()
      ''',
      {
        'id': doc.id,
        'schoolId': doc.schoolId,
        'studentId': doc.studentId,
        'type': doc.documentType,
        'name': doc.fileName,
        'mime': doc.mimeType,
        'url': doc.fileUrl,
        'content': doc.fileContent,
        'ver': doc.version,
      },
    );
    return doc;
  }

  @override
  Future<void> recordMovement({
    required String studentId,
    required String fromClass,
    required String fromStream,
    required String toClass,
    required String toStream,
    required String reason,
    required String transferredBy,
    String? fromDivision,
    String? toDivision,
    String? fromAcademicUnit,
    String? toAcademicUnit,
  }) async {
    StudentMovementStore.record(
      studentId: studentId,
      fromClass: fromClass,
      fromStream: fromStream,
      toClass: toClass,
      toStream: toStream,
      reason: reason,
      transferredBy: transferredBy,
      fromDivision: fromDivision,
      toDivision: toDivision,
      fromAcademicUnit: fromAcademicUnit,
      toAcademicUnit: toAcademicUnit,
    );
  }

  @override
  Future<List<Map<String, dynamic>>> listMovementHistory(String studentId) async =>
      StudentMovementStore.list(studentId);
}
