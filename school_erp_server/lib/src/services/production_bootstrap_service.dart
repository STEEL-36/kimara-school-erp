import 'dart:convert';

import 'package:dotenv/dotenv.dart';
import 'package:school_erp_server/src/database/mysql_database.dart';
import 'package:school_erp_server/src/models/employee_profile.dart';
import 'package:school_erp_server/src/models/institution.dart';
import 'package:school_erp_server/src/models/student_registration.dart';
import 'package:school_erp_server/src/repositories/academic_unit_assignment_repository.dart';
import 'package:school_erp_server/src/repositories/finance_repository.dart';
import 'package:school_erp_server/src/repositories/mysql/mysql_academic_unit_assignment_repository.dart';
import 'package:school_erp_server/src/repositories/mysql/mysql_staff_assignment_repository.dart';
import 'package:school_erp_server/src/repositories/student_repository.dart';
import 'package:school_erp_server/src/services/staff_assignment_sync.dart';
import 'package:school_erp_server/src/services/demo_data_seed_service.dart';
import 'package:school_erp_server/src/services/multi_school_bootstrap_service.dart';

/// Idempotent startup tasks for MySQL production deployments.
class ProductionBootstrapService {
  ProductionBootstrapService({
    required DotEnv env,
    required FinanceRepository finance,
    required AcademicUnitAssignmentRepository unitAssignments,
  })  : _env = env,
        _finance = finance,
        _unitAssignments = unitAssignments;

  final DotEnv _env;
  final FinanceRepository _finance;
  final AcademicUnitAssignmentRepository _unitAssignments;

  Future<void> run() async {
    if ((_env['USE_MYSQL_REPOSITORIES'] ?? 'false').toLowerCase() != 'true') return;
    if (_seedDemoDataEnabled) {
      await MultiSchoolBootstrapService(env: _env).run();
      await _finance.listAccounts(Institution.lowerSchoolId);
      await _finance.listAccounts(Institution.secondarySchoolId);
      await _seedLowerSchoolDemoData();
      await DemoDataSeedService(env: _env).run();
    }
    await _syncAcademicUnitAssignmentsFromRoles();
    await _syncClassTeacherAssignments();
  }

  bool get _seedDemoDataEnabled =>
      (_env['SEED_DEMO_DATA'] ?? 'false').toLowerCase() == 'true';

  Future<void> _syncAcademicUnitAssignmentsFromRoles() async {
    if (_unitAssignments is! MysqlAcademicUnitAssignmentRepository) return;
    final db = MysqlDatabase.shared(_env);
    final conn = await db.connection();
    final existing = await conn.execute('SELECT COUNT(*) AS cnt FROM user_academic_unit_assignments');
    final count = int.tryParse('${existing.rows.first.assoc()['cnt']}') ?? 0;
    if (count > 0) return;

    await conn.execute('''
      INSERT IGNORE INTO user_academic_unit_assignments (user_id, academic_unit, status)
      SELECT DISTINCT m.user_id,
        CASE
          WHEN EXISTS (
            SELECT 1 FROM user_roles ur
            INNER JOIN roles r ON r.id = ur.role_id
            WHERE ur.user_id = m.user_id
              AND (
                r.code LIKE '%Secondary%'
                OR r.code IN ('headmasterSecondary', 'academicMasterSecondary', 'teacherSecondary')
              )
          ) THEN 'SECONDARY'
          ELSE 'LOWER'
        END,
        'ACTIVE'
      FROM user_school_memberships m
      WHERE m.status = 'ACTIVE'
        AND EXISTS (
          SELECT 1 FROM user_roles ur
          INNER JOIN roles r ON r.id = ur.role_id
          WHERE ur.user_id = m.user_id
            AND (
              r.code LIKE '%headmaster%'
              OR r.code LIKE '%academicMaster%'
              OR r.code LIKE '%teacher%'
              OR r.code IN ('classTeacher', 'subjectTeacher', 'academicStaff')
            )
        )
    ''');
  }

  /// Backfill `staff_class_assignments` for class teachers from HR profiles and academic allocations.
  Future<void> _syncClassTeacherAssignments() async {
    final db = MysqlDatabase.shared(_env);
    final lookup = MysqlStaffAssignmentLookup(db);
    final conn = await db.connection();

    final classNames = await _schoolClassNames(conn, Institution.lowerSchoolId);
    final hrRows = await conn.execute('''
      SELECT e.user_id, e.school_id, e.first_name, e.last_name, e.middle_name, e.profile_json
      FROM hr_employees e
      WHERE e.status = 'ACTIVE'
        AND e.user_id IS NOT NULL
        AND TRIM(e.user_id) <> ''
        AND (
          e.role_id = 'classTeacher'
          OR EXISTS (
            SELECT 1 FROM user_roles ur
            INNER JOIN roles r ON r.id = ur.role_id
            WHERE ur.user_id = e.user_id AND r.code = 'classTeacher'
          )
        )
        AND NOT EXISTS (
          SELECT 1 FROM staff_class_assignments sca WHERE sca.user_id = e.user_id
        )
    ''');

    for (final row in hrRows.rows) {
      final d = row.assoc();
      final userId = '${d['user_id']}'.trim();
      if (userId.isEmpty) continue;
      final schoolId = '${d['school_id'] ?? Institution.lowerSchoolId}';
      final teacherName = _employeeName(d);
      final profileRaw = d['profile_json'];
      Map<String, dynamic> profileMap = {};
      if (profileRaw != null && '$profileRaw'.trim().isNotEmpty) {
        try {
          final decoded = jsonDecode('$profileRaw');
          if (decoded is Map) profileMap = Map<String, dynamic>.from(decoded);
        } catch (_) {}
      }
      final profile = EmployeeProfile.fromJson(profileMap);
      final raw = profile.academicInfo['classesAssigned']?.toString().trim() ?? '';
      final parsed = parseClassesAssigned(raw, schoolClassNames: classNames);
      if (parsed == null) continue;
      await lookup.upsertClassAssignment(
        userId: userId,
        schoolId: schoolId,
        teacherName: teacherName,
        className: parsed.className,
        streamName: parsed.streamName,
      );
    }

    final allocRows = await conn.execute(r'''
      SELECT ar.payload_json
      FROM academic_records ar
      INNER JOIN user_roles ur ON ur.user_id = JSON_UNQUOTE(JSON_EXTRACT(ar.payload_json, '$.teacherId'))
      INNER JOIN roles r ON r.id = ur.role_id AND r.code = 'classTeacher'
      WHERE ar.school_id = :schoolId
        AND ar.record_type = 'TEACHER_ALLOCATION'
        AND ar.status = 'ACTIVE'
        AND JSON_EXTRACT(ar.payload_json, '$.teacherId') IS NOT NULL
        AND NOT EXISTS (
          SELECT 1 FROM staff_class_assignments sca
          WHERE sca.user_id = JSON_UNQUOTE(JSON_EXTRACT(ar.payload_json, '$.teacherId'))
        )
      ORDER BY ar.updated_at DESC
    ''', {'schoolId': Institution.lowerSchoolId});

    for (final row in allocRows.rows) {
      final payloadRaw = row.assoc()['payload_json'];
      if (payloadRaw == null) continue;
      Map<String, dynamic> payload;
      try {
        final decoded = jsonDecode('$payloadRaw');
        if (decoded is! Map) continue;
        payload = Map<String, dynamic>.from(decoded);
      } catch (_) {
        continue;
      }
      final userId = '${payload['teacherId'] ?? ''}'.trim();
      final className = '${payload['className'] ?? ''}'.trim();
      final streamName = '${payload['streamName'] ?? 'A'}'.trim();
      final teacherName = '${payload['teacherName'] ?? 'Class teacher'}'.trim();
      if (userId.isEmpty || className.isEmpty) continue;
      await lookup.upsertClassAssignment(
        userId: userId,
        schoolId: Institution.lowerSchoolId,
        teacherName: teacherName,
        className: className,
        streamName: streamName.isEmpty ? 'A' : streamName,
      );
    }
  }

  Future<List<String>> _schoolClassNames(dynamic conn, String schoolId) async {
    try {
      final result = await conn.execute(
        'SELECT class_name FROM school_class_levels WHERE school_id = :schoolId AND is_active = 1 ORDER BY sort_order',
        {'schoolId': schoolId},
      );
      return result.rows.map((r) => r.assoc()['class_name'] ?? '').where((n) => '$n'.isNotEmpty).cast<String>().toList();
    } catch (_) {
      return const [];
    }
  }

  String _employeeName(Map<String, dynamic> row) {
    final parts = [
      row['first_name'] ?? '',
      row['middle_name'] ?? '',
      row['last_name'] ?? '',
    ].map((p) => p.trim()).where((p) => p.isNotEmpty);
    final name = parts.join(' ').trim();
    return name.isEmpty ? 'Class teacher' : name;
  }

  /// Idempotent Pre + Primary demo roster for class/subject teacher attendance & marks.
  Future<void> _seedLowerSchoolDemoData() async {
    final db = MysqlDatabase.shared(_env);
    final conn = await db.connection();
    final existing = await conn.execute(
      "SELECT COUNT(*) AS cnt FROM students WHERE id LIKE 'std-lower-%'",
    );
    final count = int.tryParse('${existing.rows.first.assoc()['cnt']}') ?? 0;
    if (count > 0) {
      await _ensureLowerTeacherAssignments();
      return;
    }

    const className = 'Standard III';
    const streamName = 'A';
    const academicYear = '2026';
    final students = MysqlStudentRepository(db);
    final lookup = MysqlStaffAssignmentLookup(db);

    await conn.execute(
      '''
      INSERT INTO school_class_levels (id, school_id, academic_band, class_name, sort_order, is_active, created_at)
      SELECT 'cls-lower-std3', :schoolId, 'PRIMARY', 'Standard III', 3, 1, NOW()
      FROM DUAL
      WHERE NOT EXISTS (
        SELECT 1 FROM school_class_levels WHERE school_id = :schoolId AND class_name = 'Standard III'
      )
      ''',
      {'schoolId': Institution.lowerSchoolId},
    );

    const names = [
      ('Amina', 'Hassan'),
      ('Baraka', 'Mwangi'),
      ('Christina', 'Joseph'),
      ('Daniel', 'Kimaro'),
      ('Esther', 'Mollel'),
      ('Faraji', 'Nyoni'),
      ('Grace', 'Mushi'),
      ('Hassan', 'Omary'),
    ];

    for (var i = 0; i < names.length; i++) {
      await students.createStudent(
        StudentRegistration(
          id: 'std-lower-${(i + 1).toString().padLeft(3, '0')}',
          schoolId: Institution.lowerSchoolId,
          academicUnit: 'LOWER',
          division: 'PRIMARY',
          admissionNo: 'LOWER/2026/${(i + 1).toString().padLeft(3, '0')}',
          firstName: names[i].$1,
          lastName: names[i].$2,
          gender: i.isEven ? 'FEMALE' : 'MALE',
          className: className,
          streamName: streamName,
          academicYear: academicYear,
          studentType: 'DAY_SCHOLAR',
          studentStatus: 'ACTIVE',
          academicApprovalStatus: 'APPROVED',
        ),
      );
    }

    await lookup.upsertClassAssignment(
      userId: 'demo-classTeacher',
      schoolId: Institution.lowerSchoolId,
      teacherName: 'Demo Class Teacher',
      className: className,
      streamName: streamName,
    );
    await lookup.upsertSubjectAssignment(
      userId: 'demo-subjectTeacher',
      schoolId: Institution.lowerSchoolId,
      teacherName: 'Demo Subject Teacher',
      className: className,
      streamName: streamName,
      subject: 'Mathematics',
    );

    final assessmentPayload = jsonEncode({
      'id': 'assess-lower-demo-1',
      'name': 'Midterm Test',
      'className': className,
      'streamName': streamName,
      'type': 'CA',
      'maxMarks': 100,
      'weightPercent': 30,
      'status': 'OPEN',
      'subject': 'Mathematics',
    });
    await conn.execute(
      '''
      INSERT INTO subject_teacher_records (id, school_id, user_id, record_type, status, ref_id, payload_json, created_at, updated_at)
      VALUES ('assess-lower-demo-1', :schoolId, 'demo-subjectTeacher', 'ASSESSMENT', 'OPEN', NULL, :payload, NOW(), NOW())
      ON DUPLICATE KEY UPDATE payload_json = VALUES(payload_json), status = VALUES(status), updated_at = NOW()
      ''',
      {'schoolId': Institution.lowerSchoolId, 'payload': assessmentPayload},
    );
  }

  Future<void> _ensureLowerTeacherAssignments() async {
    final lookup = MysqlStaffAssignmentLookup(MysqlDatabase.shared(_env));
    await lookup.upsertClassAssignment(
      userId: 'demo-classTeacher',
      schoolId: Institution.lowerSchoolId,
      teacherName: 'Demo Class Teacher',
      className: 'Standard III',
      streamName: 'A',
    );
    await lookup.upsertSubjectAssignment(
      userId: 'demo-subjectTeacher',
      schoolId: Institution.lowerSchoolId,
      teacherName: 'Demo Subject Teacher',
      className: 'Standard III',
      streamName: 'A',
      subject: 'Mathematics',
    );
  }
}
