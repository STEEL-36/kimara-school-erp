import 'dart:io';

import 'package:dotenv/dotenv.dart';
import 'package:school_erp_server/src/database/mysql_database.dart';
import 'package:school_erp_server/src/models/academic_year.dart';
import 'package:school_erp_server/src/models/grading_scheme.dart';
import 'package:school_erp_server/src/models/mark_sheet.dart';
import 'package:school_erp_server/src/models/student_registration.dart';
import 'package:school_erp_server/src/models/institution.dart';
import 'package:school_erp_server/src/repositories/mysql/mysql_staff_assignment_repository.dart';
import 'package:school_erp_server/src/repositories/mysql/mysql_academic_structure_repository.dart';
import 'package:school_erp_server/src/repositories/student_repository.dart';
import 'package:school_erp_server/src/repositories/user_repository.dart';
import 'package:school_erp_server/src/repositories/user_school_membership_repository.dart';
import 'package:school_erp_server/src/services/academic_structure_service.dart';
import 'package:school_erp_server/src/services/demo_parent_family_seed.dart';
import 'package:school_erp_server/src/services/parent_provisioning_service.dart';
import 'package:school_erp_server/src/services/school_user_provisioning_service.dart';

/// Seeds Form II students, approved marks, results, and draft report cards for export testing.
/// Usage: dart run tool/seed_report_card_demo.dart
Future<void> main(List<String> args) async {
  final env = DotEnv(includePlatformEnvironment: true)..load();
  if ((env['USE_MYSQL_REPOSITORIES'] ?? 'false').toLowerCase() != 'true') {
    stderr.writeln('Set USE_MYSQL_REPOSITORIES=true in school_erp_server/.env');
    exit(1);
  }

  const schoolId = Institution.secondarySchoolId;
  const className = 'Form II';
  const streamName = 'A';
  const term = 'Term I';
  const academicYearName = '2026';
  const examName = 'Midterm Examination';

  final db = MysqlDatabase.shared(env);
  final students = MysqlStudentRepository(db);
  final academics = MysqlAcademicStructureRepository(db, schoolId);
  final service = AcademicStructureService(academics);

  stdout.writeln('==> Cleaning prior report-card demo rows...');
  await _cleanup(db, schoolId);

  stdout.writeln('==> Ensuring class level Form II exists...');
  final conn = await db.connection();
  await conn.execute(
    '''
    INSERT INTO school_class_levels (id, school_id, academic_band, class_name, sort_order, is_active, created_at)
    SELECT 'cls-rc-form2', :schoolId, 'SECONDARY_O_LEVEL', 'Form II', 10, 1, NOW()
    FROM DUAL
    WHERE NOT EXISTS (
      SELECT 1 FROM school_class_levels WHERE school_id = :schoolId AND class_name = 'Form II'
    )
    ''',
    {'schoolId': schoolId},
  );

  stdout.writeln('==> Creating demo students in $className $streamName...');
  final demoStudents = _demoStudents(className: className, streamName: streamName, academicYear: academicYearName);
  for (final s in demoStudents) {
    await students.createStudent(s);
  }

  stdout.writeln('==> Seeding academic year, grading scheme, approved mark sheets...');
  await academics.saveYear(
    AcademicYear(
      id: 'year-rc-demo-2026',
      name: academicYearName,
      startDate: '2026-01-01',
      endDate: '2026-12-15',
      status: 'ACTIVE',
      terms: [
        AcademicTerm(
          id: 'term-rc-demo-t1',
          academicYearId: 'year-rc-demo-2026',
          name: term,
          startDate: '2026-01-15',
          endDate: '2026-04-30',
          status: 'OPEN',
        ),
        AcademicTerm(
          id: 'term-rc-demo-t2',
          academicYearId: 'year-rc-demo-2026',
          name: 'Term II',
          startDate: '2026-05-01',
          endDate: '2026-08-31',
          status: 'PLANNED',
        ),
      ],
    ),
  );

  await academics.saveGradingScheme(
    const GradingScheme(
      id: 'grade-default',
      name: 'Tanzania O-Level Default',
      schemeType: 'PERCENTAGE',
      bands: [
        GradingBand(minScore: 75, maxScore: 100, grade: 'A', remark: 'Excellent'),
        GradingBand(minScore: 65, maxScore: 74, grade: 'B', remark: 'Very good'),
        GradingBand(minScore: 50, maxScore: 64, grade: 'C', remark: 'Good'),
        GradingBand(minScore: 40, maxScore: 49, grade: 'D', remark: 'Satisfactory'),
        GradingBand(minScore: 0, maxScore: 39, grade: 'F', remark: 'Fail'),
      ],
    ),
  );

  final subjectScores = {
    'Mathematics': [88, 72, 65, 58, 91, 77, 63, 49],
    'English': [76, 81, 69, 55, 84, 73, 60, 52],
    'Kiswahili': [82, 74, 71, 61, 79, 68, 57, 44],
    'Biology': [79, 67, 62, 53, 86, 75, 58, 47],
    'History': [74, 70, 66, 59, 80, 72, 64, 51],
  };

  var sheetIndex = 0;
  for (final entry in subjectScores.entries) {
    sheetIndex++;
    final entries = <MarkEntry>[];
    for (var i = 0; i < demoStudents.length; i++) {
      final student = demoStudents[i];
      entries.add(
        MarkEntry(
          studentId: student.id,
          studentName: '${student.firstName} ${student.lastName}',
          score: entry.value[i].toDouble(),
          maxScore: 100,
        ),
      );
    }
    await academics.saveMarkSheet(
      MarkSheet(
        id: 'ms-rc-demo-$sheetIndex',
        examName: examName,
        academicYear: academicYearName,
        term: term,
        className: className,
        streamName: streamName,
        subject: entry.key,
        teacherName: 'Demo Subject Teacher (Secondary)',
        status: MarkSheetStatus.approved,
        entries: entries,
        approvedBy: 'academicMasterSecondary@demo.school.tz',
        approvedAt: DateTime.now().toUtc().toIso8601String(),
      ),
    );
  }

  stdout.writeln('==> Generating result bundle and draft report cards...');
  final bundle = await service.generateResults(
    examName: examName,
    className: className,
    term: term,
    streamName: streamName,
  );
  final cards = await service.generateReportCards(
    className: className,
    term: term,
    streamName: streamName,
    academicYear: academicYearName,
  );

  stdout.writeln('');
  stdout.writeln('Report card demo seed complete.');
  stdout.writeln('  Class: $className ($streamName)');
  stdout.writeln('  Term: $term / $academicYearName');
  stdout.writeln('  Students: ${demoStudents.length}');
  stdout.writeln('  Result bundle: ${bundle.id}');
  stdout.writeln('  Draft report cards: ${cards.length}');
  stdout.writeln('');
  stdout.writeln('==> Ensuring SECONDARY teacher assignments...');
  final lookup = MysqlStaffAssignmentLookup(db);
  await lookup.upsertClassAssignment(
    userId: 'demo-classTeacherSec',
    schoolId: schoolId,
    teacherName: 'Demo Class Teacher (Secondary)',
    className: className,
    streamName: streamName,
  );
  await lookup.upsertSubjectAssignment(
    userId: 'demo-subjectTeacherSec',
    schoolId: schoolId,
    teacherName: 'Demo Subject Teacher (Secondary)',
    className: className,
    streamName: streamName,
    subject: 'Mathematics',
  );

  stdout.writeln('==> Linking Form II students to parent portal (shared guardian emails)...');
  final users = MysqlUserRepository(db);
  final memberships = MysqlUserSchoolMembershipRepository(db);
  await DemoParentFamilySeed.ensureDemoParentUsers(users: users, memberships: memberships);
  final parentProvisioning = ParentProvisioningService(
    users: users,
    provisioning: SchoolUserProvisioningService(users: users, memberships: memberships),
    students: students,
  );
  for (final s in demoStudents) {
    final withContact = DemoParentFamilySeed.applyGuardian(s);
    if (withContact == null) continue;
    await students.saveStudent(withContact);
    await parentProvisioning.ensureParentForStudent(withContact);
  }

  stdout.writeln('');
  stdout.writeln('Parent demo (2 children per family):');
  stdout.writeln('  hassan.family@demo.school.tz / ${DemoParentFamilySeed.demoPassword}');
  stdout.writeln('  Or admission number: LOWER/2026/001');
  stdout.writeln('Test export:');
  stdout.writeln('  Login: academicMasterSecondary@demo.school.tz / DemoPass1!');
  stdout.writeln('  Class teacher: classTeacherSecondary@demo.school.tz');
  stdout.writeln('  Go to Report cards → Export class PDF (Form II, Term I)');
  exit(0);
}

List<StudentRegistration> _demoStudents({
  required String className,
  required String streamName,
  required String academicYear,
}) {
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

  return [
    for (var i = 0; i < names.length; i++)
      StudentRegistration(
        id: 'std-rc-${(i + 1).toString().padLeft(3, '0')}',
        schoolId: Institution.secondarySchoolId,
        academicUnit: 'SECONDARY',
        division: 'SECONDARY',
        admissionNo: 'RC/2026/${(i + 1).toString().padLeft(3, '0')}',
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
  ];
}

Future<void> _cleanup(MysqlDatabase db, String schoolId) async {
  final conn = await db.connection();
  await conn.execute(
    "DELETE sp FROM student_parents sp INNER JOIN students s ON s.id = sp.student_id WHERE s.id LIKE 'std-rc-%'",
  );
  await conn.execute(
    "DELETE FROM invoices WHERE student_id LIKE 'std-rc-%'",
  );
  await conn.execute("DELETE FROM students WHERE id LIKE 'std-rc-%'");
  await conn.execute(
    "DELETE FROM academic_records WHERE school_id = :schoolId AND id LIKE 'ms-rc-demo-%'",
    {'schoolId': schoolId},
  );
  await conn.execute(
    "DELETE FROM academic_records WHERE school_id = :schoolId AND id = 'year-rc-demo-2026'",
    {'schoolId': schoolId},
  );
  await conn.execute(
    '''
    DELETE FROM academic_records
    WHERE school_id = :schoolId
      AND record_type = 'REPORT_CARD'
      AND JSON_UNQUOTE(JSON_EXTRACT(payload_json, '\$.studentId')) LIKE 'std-rc-%'
    ''',
    {'schoolId': schoolId},
  );
  await conn.execute(
    '''
    DELETE FROM academic_records
    WHERE school_id = :schoolId
      AND record_type = 'RESULT_BUNDLE'
      AND JSON_UNQUOTE(JSON_EXTRACT(payload_json, '\$.className')) = 'Form II'
    ''',
    {'schoolId': schoolId},
  );
  await conn.execute(
    '''
    DELETE FROM academic_records
    WHERE school_id = :schoolId
      AND record_type = 'ACADEMIC_HISTORY'
      AND ref_id LIKE 'std-rc-%'
    ''',
    {'schoolId': schoolId},
  );
}
