import 'dart:convert';
import 'dart:io';

import 'package:dotenv/dotenv.dart';
import 'package:school_erp_server/src/database/mysql_database.dart';
import 'package:school_erp_server/src/models/institution.dart';
import 'package:school_erp_server/src/models/student_registration.dart';
import 'package:school_erp_server/src/repositories/mysql/mysql_staff_assignment_repository.dart';
import 'package:school_erp_server/src/repositories/student_repository.dart';

/// Seeds Pre + Primary (LOWER) demo students and teacher assignments.
/// Usage: dart run tool/seed_lower_school_demo.dart
Future<void> main() async {
  final env = DotEnv(includePlatformEnvironment: true)..load(['.env']);
  if ((env['USE_MYSQL_REPOSITORIES'] ?? Platform.environment['USE_MYSQL_REPOSITORIES'] ?? 'false').toLowerCase() != 'true') {
    stderr.writeln('Set USE_MYSQL_REPOSITORIES=true');
    exit(1);
  }

  final db = MysqlDatabase.shared(env);
  final conn = await db.connection();
  final existing = await conn.execute("SELECT COUNT(*) AS cnt FROM students WHERE id LIKE 'std-lower-%'");
  final count = int.tryParse('${existing.rows.first.assoc()['cnt']}') ?? 0;

  const className = 'Standard III';
  const streamName = 'A';
  final students = MysqlStudentRepository(db);
  final lookup = MysqlStaffAssignmentLookup(db);

  if (count == 0) {
    stdout.writeln('==> Creating LOWER school demo students ($className $streamName)...');
    await conn.execute(
      '''
      INSERT INTO school_class_levels (id, school_id, academic_band, class_name, sort_order, is_active, created_at)
      SELECT 'cls-lower-std3', :schoolId, 'PRIMARY', 'Standard III', 3, 1, NOW()
      FROM DUAL
      WHERE NOT EXISTS (
        SELECT 1 FROM school_class_levels WHERE school_id = :schoolId AND class_name = 'Standard III'
      )
      ''',
      {'schoolId': Institution.id},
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
          schoolId: Institution.id,
          academicUnit: 'LOWER',
          division: 'PRIMARY',
          admissionNo: 'LOWER/2026/${(i + 1).toString().padLeft(3, '0')}',
          firstName: names[i].$1,
          lastName: names[i].$2,
          gender: i.isEven ? 'FEMALE' : 'MALE',
          className: className,
          streamName: streamName,
          academicYear: '2026',
          studentType: 'DAY_SCHOLAR',
          studentStatus: 'ACTIVE',
          academicApprovalStatus: 'APPROVED',
        ),
      );
    }
  } else {
    stdout.writeln('==> LOWER demo students already exist ($count)');
  }

  stdout.writeln('==> Ensuring demo teacher assignments...');
  await lookup.upsertClassAssignment(
    userId: 'demo-classTeacher',
    schoolId: Institution.id,
    teacherName: 'Demo Class Teacher',
    className: className,
    streamName: streamName,
  );
  await lookup.upsertSubjectAssignment(
    userId: 'demo-subjectTeacher',
    schoolId: Institution.id,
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
    {'schoolId': Institution.id, 'payload': assessmentPayload},
  );

  stdout.writeln('Done. Lower: classTeacher@ / subjectTeacher@demo.school.tz | Secondary: classTeacherSecondary@ / subjectTeacherSecondary@');
}
