import 'dart:convert';

import 'package:dotenv/dotenv.dart';
import 'package:school_erp_server/src/database/mysql_database.dart';
import 'package:school_erp_server/src/models/academic_year.dart';
import 'package:school_erp_server/src/models/grading_scheme.dart';
import 'package:school_erp_server/src/models/institution.dart';
import 'package:school_erp_server/src/models/mark_sheet.dart';
import 'package:school_erp_server/src/models/student_registration.dart';
import 'package:school_erp_server/src/repositories/mysql/mysql_academic_structure_repository.dart';
import 'package:school_erp_server/src/repositories/mysql/mysql_staff_assignment_repository.dart';
import 'package:school_erp_server/src/repositories/student_repository.dart';
import 'package:school_erp_server/src/repositories/user_repository.dart';
import 'package:school_erp_server/src/repositories/user_school_membership_repository.dart';
import 'package:school_erp_server/src/services/academic_structure_service.dart';
import 'package:school_erp_server/src/services/demo_parent_family_seed.dart';
import 'package:school_erp_server/src/services/parent_provisioning_service.dart';
import 'package:school_erp_server/src/services/school_user_provisioning_service.dart';

/// Idempotent mock data for all ERP roles (MySQL / Docker demo).
class DemoDataSeedService {
  DemoDataSeedService({required DotEnv env}) : _env = env;

  final DotEnv _env;
  static const lowerSchoolId = Institution.lowerSchoolId;
  static const secondarySchoolId = Institution.secondarySchoolId;
  static const _today = '2026-06-18';

  Future<void> run() async {
    if ((_env['USE_MYSQL_REPOSITORIES'] ?? 'false').toLowerCase() != 'true') return;

    final db = MysqlDatabase.shared(_env);
    final conn = await db.connection();
    final lowerExists = await _schoolExists(conn, lowerSchoolId);
    final secondaryExists = await _schoolExists(conn, secondarySchoolId);
    if (!lowerExists && !secondaryExists) return;

    if (lowerExists) await _seedLowerAcademics(db);
    if (secondaryExists) await _seedSecondaryAcademics(db);
    if (lowerExists || secondaryExists) await _seedCatalogOperational(conn);
    await _seedFinance(conn);
    if (lowerExists) await _seedHrForSchool(conn, lowerSchoolId);
    if (secondaryExists) await _seedHrForSchool(conn, secondarySchoolId);
    if (lowerExists || secondaryExists) await _seedParentLinks(db);
    if (lowerExists || secondaryExists) await _seedAttendance(conn);
    if (lowerExists || secondaryExists) await _seedNotifications(conn);
  }

  Future<bool> _schoolExists(dynamic conn, String schoolId) async {
    final result = await conn.execute(
      'SELECT id FROM schools WHERE id = :schoolId LIMIT 1',
      {'schoolId': schoolId},
    );
    return result.rows.isNotEmpty;
  }

  Future<void> _seedLowerAcademics(MysqlDatabase db) async {
    final conn = await db.connection();
    final existing = await conn.execute(
      "SELECT COUNT(*) AS cnt FROM students WHERE id LIKE 'std-lower-%'",
    );
    if ((int.tryParse('${existing.rows.first.assoc()['cnt']}') ?? 0) == 0) {
      const className = 'Standard III';
      const streamName = 'A';
      final students = MysqlStudentRepository(db);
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
            schoolId: lowerSchoolId,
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
    }

    final lookup = MysqlStaffAssignmentLookup(db);
    await lookup.upsertClassAssignment(
      userId: 'demo-classTeacher',
      schoolId: lowerSchoolId,
      teacherName: 'Demo Class Teacher',
      className: 'Standard III',
      streamName: 'A',
    );
    await lookup.upsertSubjectAssignment(
      userId: 'demo-subjectTeacher',
      schoolId: lowerSchoolId,
      teacherName: 'Demo Subject Teacher',
      className: 'Standard III',
      streamName: 'A',
      subject: 'Mathematics',
    );
    await lookup.upsertClassAssignment(
      userId: 'demo-classTeacherSec',
      schoolId: secondarySchoolId,
      teacherName: 'Demo Class Teacher (Secondary)',
      className: 'Form II',
      streamName: 'A',
    );
    await lookup.upsertSubjectAssignment(
      userId: 'demo-subjectTeacherSec',
      schoolId: secondarySchoolId,
      teacherName: 'Demo Subject Teacher (Secondary)',
      className: 'Form II',
      streamName: 'A',
      subject: 'Mathematics',
    );

    final marksExist = await conn.execute(
      "SELECT COUNT(*) AS cnt FROM academic_records WHERE id = 'ms-lower-demo-1'",
    );
    if ((int.tryParse('${marksExist.rows.first.assoc()['cnt']}') ?? 0) > 0) return;

    final academics = MysqlAcademicStructureRepository(db, lowerSchoolId);
    final service = AcademicStructureService(academics);
    await academics.saveYear(
      AcademicYear(
        id: 'year-lower-demo-2026',
        name: '2026',
        startDate: '2026-01-01',
        endDate: '2026-12-15',
        status: 'ACTIVE',
        terms: [
          AcademicTerm(
            id: 'term-lower-t1',
            academicYearId: 'year-lower-demo-2026',
            name: 'Term I',
            startDate: '2026-01-15',
            endDate: '2026-04-30',
            status: 'OPEN',
          ),
        ],
      ),
    );
    await academics.saveGradingScheme(
      const GradingScheme(
        id: 'grade-default',
        name: 'Tanzania Primary Default',
        schemeType: 'PERCENTAGE',
        bands: [
          GradingBand(minScore: 75, maxScore: 100, grade: 'A', remark: 'Excellent'),
          GradingBand(minScore: 50, maxScore: 74, grade: 'C', remark: 'Pass'),
          GradingBand(minScore: 0, maxScore: 49, grade: 'F', remark: 'Fail'),
        ],
      ),
    );

    final scores = [88.0, 72.0, 65.0, 58.0, 91.0, 77.0, 63.0, 49.0];
    final entries = <MarkEntry>[];
    for (var i = 0; i < scores.length; i++) {
      entries.add(
        MarkEntry(
          studentId: 'std-lower-${(i + 1).toString().padLeft(3, '0')}',
          studentName: 'Student ${i + 1}',
          score: scores[i],
          maxScore: 100,
        ),
      );
    }
    await academics.saveMarkSheet(
      MarkSheet(
        id: 'ms-lower-demo-1',
        examName: 'Midterm Test',
        academicYear: '2026',
        term: 'Term I',
        className: 'Standard III',
        streamName: 'A',
        subject: 'Mathematics',
        teacherName: 'Demo Subject Teacher',
        status: MarkSheetStatus.approved,
        entries: entries,
        approvedBy: 'academicMasterLower@demo.school.tz',
        approvedAt: DateTime.now().toUtc().toIso8601String(),
      ),
    );
    await service.generateResults(
      examName: 'Midterm Test',
      className: 'Standard III',
      term: 'Term I',
      streamName: 'A',
    );
    await service.generateReportCards(
      className: 'Standard III',
      term: 'Term I',
      streamName: 'A',
      academicYear: '2026',
    );
  }

  Future<void> _seedSecondaryAcademics(MysqlDatabase db) async {
    final conn = await db.connection();
    final existing = await conn.execute(
      "SELECT COUNT(*) AS cnt FROM students WHERE id LIKE 'std-rc-%'",
    );
    if ((int.tryParse('${existing.rows.first.assoc()['cnt']}') ?? 0) == 0) return;
    final marksExist = await conn.execute(
      "SELECT COUNT(*) AS cnt FROM academic_records WHERE id LIKE 'ms-rc-demo-%'",
    );
    if ((int.tryParse('${marksExist.rows.first.assoc()['cnt']}') ?? 0) > 0) return;
    // Secondary marks/report cards are created by tool/seed_report_card_demo.dart
  }

  Future<void> _seedCatalogOperational(dynamic conn) async {
    final seeds = <({String resource, String id, Map<String, dynamic> fields})>[
      (
        resource: 'discipline-cases',
        id: 'demo-disc-lower-1',
        fields: {
          'caseNumber': 'DISC-2026-001',
          'studentId': 'std-lower-002',
          'studentName': 'Baraka Mwangi',
          'classLabel': 'Standard III A',
          'incidentDate': _today,
          'incidentCategory': 'LATE',
          'incidentDescription': 'Arrived 25 minutes late without permission',
          'reportedBy': 'Demo Class Teacher',
          'status': 'OPEN',
          'academicUnit': 'LOWER',
        },
      ),
      (
        resource: 'discipline-cases',
        id: 'demo-disc-sec-1',
        fields: {
          'caseNumber': 'DISC-2026-002',
          'studentId': 'std-rc-003',
          'studentName': 'Christina Joseph',
          'classLabel': 'Form II A',
          'incidentDate': _today,
          'incidentCategory': 'UNIFORM',
          'incidentDescription': 'Incomplete school uniform during assembly',
          'reportedBy': 'Demo Discipline Officer (Secondary)',
          'status': 'INVESTIGATION',
          'academicUnit': 'SECONDARY',
        },
      ),
      (
        resource: 'discipline-warnings',
        id: 'demo-warn-lower-1',
        fields: {
          'studentId': 'std-lower-004',
          'studentName': 'Daniel Kimaro',
          'classLabel': 'Standard III A',
          'warningLevel': 'VERBAL',
          'reason': 'Disruptive behaviour in class',
          'issuedBy': 'demo-disciplineOfficer',
          'issuedDate': _today,
        },
      ),
      (
        resource: 'guardian-assignments',
        id: 'demo-guardian-assign',
        fields: {
          'userId': 'demo-boardingGuardian',
          'hostelId': 'hostel-girls-a',
          'hostelName': 'Girls Hostel A',
          'roleTitle': 'Matron',
          'assignedRooms': ['A-01'],
          'assignedBlocks': ['A'],
        },
      ),
      (
        resource: 'gate-passes',
        id: 'demo-gate-1',
        fields: {
          'holderName': 'Amina Hassan',
          'holderType': 'STUDENT',
          'studentId': 'std-lower-001',
          'purpose': 'Medical appointment',
          'validFrom': '$_today 10:00',
          'validTo': '$_today 14:00',
          'status': 'ACTIVE',
          'issuedBy': 'demo-headSecurity',
        },
      ),
      (
        resource: 'visitors',
        id: 'demo-visitor-1',
        fields: {
          'name': 'Joseph Mwangi',
          'purpose': 'Parent visit',
          'hostName': 'Demo Headmaster (Lower)',
          'checkIn': '$_today 09:15',
          'status': 'ON_SITE',
          'idDocument': 'NIDA-12345',
        },
      ),
      (
        resource: 'medical-records',
        id: 'demo-med-lower-1',
        fields: {
          'studentId': 'std-lower-005',
          'studentName': 'Esther Mollel',
          'className': 'Standard III',
          'bloodGroup': 'O+',
          'allergies': ['Peanuts'],
          'chronicConditions': [],
          'emergencyContact': '+255712000111',
        },
      ),
      (
        resource: 'clinic-visits',
        id: 'demo-visit-1',
        fields: {
          'studentId': 'std-rc-002',
          'studentName': 'Baraka Mwangi',
          'className': 'Form II',
          'visitDate': _today,
          'complaint': 'Headache and mild fever',
          'diagnosis': 'Viral infection',
          'treatment': 'Paracetamol, rest',
          'attendingStaff': 'Demo School Doctor',
          'status': 'TREATED',
        },
      ),
      (
        resource: 'vehicles',
        id: 'demo-bus-1',
        fields: {
          'plateNumber': 'T 123 ABC',
          'make': 'Toyota Coaster',
          'capacity': 32,
          'status': 'ACTIVE',
          'assignedRoute': 'Kinondoni — School',
        },
      ),
      (
        resource: 'routes',
        id: 'demo-route-1',
        fields: {
          'name': 'Kinondoni Morning',
          'stops': ['Mikocheni', 'Oysterbay', 'School Gate'],
          'departureTime': '06:30',
          'vehicleId': 'demo-bus-1',
          'status': 'ACTIVE',
        },
      ),
      (
        resource: 'meals',
        id: 'demo-meal-lunch',
        fields: {
          'name': 'Lunch — Rice & Beans',
          'mealType': 'LUNCH',
          'servingDate': _today,
          'portionsPlanned': 420,
          'portionsServed': 398,
          'status': 'SERVED',
        },
      ),
      (
        resource: 'inventory',
        id: 'demo-inv-rice',
        fields: {
          'itemName': 'Rice (kg)',
          'quantity': 120,
          'unit': 'kg',
          'reorderLevel': 40,
          'status': 'IN_STOCK',
        },
      ),
      (
        resource: 'kitchen-menus',
        id: 'demo-menu-week',
        fields: {
          'weekLabel': 'Week 25 — June 2026',
          'monday': 'Rice, beans, cabbage',
          'tuesday': 'Ugali, fish, greens',
          'status': 'PUBLISHED',
        },
      ),
      (
        resource: 'print-jobs',
        id: 'demo-print-job-1',
        fields: {
          'title': 'Form II Report Cards — Term I',
          'jobType': 'REPORT_CARD',
          'className': 'Form II',
          'copies': 8,
          'status': 'QUEUED',
          'requestedBy': 'academicMasterSecondary@demo.school.tz',
        },
      ),
      (
        resource: 'print-printers',
        id: 'demo-printer-1',
        fields: {
          'name': 'Admin Office Laser',
          'location': 'Secondary Academic Office',
          'status': 'ONLINE',
          'tonerLevel': 72,
        },
      ),
      (
        resource: 'secretary-correspondence',
        id: 'demo-letter-1',
        fields: {
          'subject': 'Invitation — Lower School Prize Giving',
          'reference': 'LS/PG/2026/01',
          'direction': 'OUTGOING',
          'counterparty': 'Parents Association',
          'date': _today,
          'status': 'SENT',
          'academicUnit': 'LOWER',
        },
      ),
      (
        resource: 'secretary-meetings',
        id: 'demo-meeting-1',
        fields: {
          'title': 'Secondary Academic Committee',
          'scheduledAt': '2026-06-20 14:00',
          'venue': 'Secondary Conference Room',
          'chair': 'Demo Headmaster (Secondary)',
          'status': 'SCHEDULED',
        },
      ),
      (
        resource: 'secretary-visitors',
        id: 'demo-sec-visitor-1',
        fields: {
          'visitorName': 'District Education Officer',
          'organization': 'TEMA',
          'purpose': 'Routine inspection',
          'visitDate': _today,
          'host': 'Demo School Secretary',
          'status': 'EXPECTED',
        },
      ),
      (
        resource: 'driver-user-links',
        id: 'demo-driver-link',
        fields: {
          'userId': 'demo-driver',
          'vehicleId': 'demo-bus-1',
          'plateNumber': 'T 123 ABC',
          'routeName': 'Kinondoni Morning',
        },
      ),
      (
        resource: 'driver-trips',
        id: 'demo-trip-1',
        fields: {
          'driverUserId': 'demo-driver',
          'routeName': 'Kinondoni Morning',
          'departureTime': '$_today 06:35',
          'arrivalTime': '$_today 07:20',
          'passengers': 28,
          'status': 'COMPLETED',
        },
      ),
      (
        resource: 'security-guard-user-links',
        id: 'demo-guard-link',
        fields: {
          'userId': 'demo-securityGuard',
          'post': 'Main Gate',
          'shift': 'DAY',
        },
      ),
      (
        resource: 'security-incidents',
        id: 'demo-sec-inc-1',
        fields: {
          'title': 'Unauthorized vehicle at service gate',
          'severity': 'LOW',
          'reportedAt': '$_today 08:40',
          'status': 'RESOLVED',
          'reportedBy': 'demo-securityGuard',
        },
      ),
      (
        resource: 'headmaster-admissions',
        id: 'demo-adm-pending-1',
        fields: {
          'applicantName': 'Neema Saidi',
          'classApplied': 'Standard I',
          'division': 'PRIMARY',
          'academicUnit': 'LOWER',
          'status': 'PENDING',
          'submittedAt': _today,
        },
      ),
      (
        resource: 'hostels',
        id: 'hostel-girls-a',
        fields: {
          'name': 'Girls Hostel A',
          'gender': 'FEMALE',
          'totalRooms': 20,
          'capacity': 80,
          'occupiedBeds': 12,
          'blocks': ['A', 'B'],
        },
      ),
      (
        resource: 'bed-allocations',
        id: 'demo-bed-lower-1',
        fields: {
          'studentId': 'std-lower-006',
          'studentName': 'Faraji Nyoni',
          'hostelId': 'hostel-girls-a',
          'hostelName': 'Girls Hostel A',
          'roomId': 'room-g-a-01',
          'roomName': 'A-01',
          'bedLabel': 'B1',
          'status': 'OCCUPIED',
        },
      ),
    ];

    for (final seed in seeds) {
      await _upsertCatalog(conn, seed.resource, seed.id, seed.fields, _catalogSchoolFor(seed.fields));
    }
  }

  String _catalogSchoolFor(Map<String, dynamic> fields) {
    final studentId = fields['studentId']?.toString() ?? '';
    if (studentId.startsWith('std-rc-')) return secondarySchoolId;
    if (studentId.startsWith('std-lower-')) return lowerSchoolId;
    final unit = fields['academicUnit']?.toString() ?? '';
    if (unit == 'SECONDARY') return secondarySchoolId;
    if (unit == 'LOWER') return lowerSchoolId;
    final className = fields['className']?.toString() ?? fields['classLabel']?.toString() ?? '';
    if (className.contains('Form')) return secondarySchoolId;
    return lowerSchoolId;
  }

  Future<void> _upsertCatalog(
    dynamic conn,
    String resource,
    String id,
    Map<String, dynamic> fields,
    String targetSchoolId,
  ) async {
    final payload = jsonEncode({...fields, 'schoolId': targetSchoolId, 'id': id});
    await conn.execute(
      '''
      INSERT INTO erp_catalog_records (id, resource_type, school_id, data_json, created_at, updated_at)
      VALUES (:id, :resource, :schoolId, :data, NOW(), NOW())
      ON DUPLICATE KEY UPDATE data_json = VALUES(data_json), school_id = VALUES(school_id), updated_at = NOW()
      ''',
      {'id': id, 'resource': resource, 'schoolId': targetSchoolId, 'data': payload},
    );
  }

  Future<void> _seedFinance(dynamic conn) async {
    final invoices = [
      ('inv-lower-001', 'std-lower-001', 'INV-LOWER-2026-001', 650000, 400000, 'PARTIAL'),
      ('inv-lower-002', 'std-lower-003', 'INV-LOWER-2026-002', 650000, 650000, 'PAID'),
      ('inv-rc-001', 'std-rc-001', 'INV-SEC-2026-001', 850000, 200000, 'PARTIAL'),
      ('inv-rc-004', 'std-rc-004', 'INV-SEC-2026-002', 850000, 850000, 'PAID'),
    ];
    for (final inv in invoices) {
      final student = await conn.execute(
        'SELECT id FROM students WHERE id = :studentId LIMIT 1',
        {'studentId': inv.$2},
      );
      if (student.rows.isEmpty) continue;
      await conn.execute(
        '''
        INSERT INTO invoices (id, student_id, invoice_no, amount_due, amount_paid, due_date, status, created_at)
        VALUES (:id, :studentId, :invoiceNo, :due, :paid, :dueDate, :status, NOW())
        ON DUPLICATE KEY UPDATE amount_due = VALUES(amount_due), amount_paid = VALUES(amount_paid), status = VALUES(status)
        ''',
        {
          'id': inv.$1,
          'studentId': inv.$2,
          'invoiceNo': inv.$3,
          'due': inv.$4,
          'paid': inv.$5,
          'dueDate': '2026-07-15',
          'status': inv.$6,
        },
      );
    }
  }

  Future<void> _seedHrForSchool(dynamic conn, String schoolId) async {
    final empPrefix = schoolId == secondarySchoolId ? 'sec' : 'lo';
    const depts = [
      ('dept-admin', 'Administration', 'ADMIN'),
      ('dept-acad', 'Academics', 'ACAD'),
      ('dept-fin', 'Finance', 'FIN'),
      ('dept-sec', 'Security', 'SEC'),
      ('dept-health', 'Health', 'HEALTH'),
      ('dept-kitchen', 'Kitchen', 'KIT'),
      ('dept-transport', 'Transport', 'TRANS'),
    ];
    for (final d in depts) {
      await conn.execute(
        '''
        INSERT INTO hr_departments (id, school_id, name, code)
        VALUES (:id, :schoolId, :name, :code)
        ON DUPLICATE KEY UPDATE name = VALUES(name)
        ''',
        {'id': '$empPrefix-${d.$1}', 'schoolId': schoolId, 'name': d.$2, 'code': d.$3},
      );
    }

    const staff = [
      ('emp-hm-lower', 'demo-headmasterLower', 'EMP-L01', 'Headmaster', 'Lower', 'headmasterLower', 'dept-admin'),
      ('emp-hm-sec', 'demo-headmasterSecondary', 'EMP-S01', 'Headmaster', 'Secondary', 'headmasterSecondary', 'dept-admin'),
      ('emp-am-lower', 'demo-academicMasterLower', 'EMP-L02', 'Academic', 'Master Lower', 'academicMasterLower', 'dept-acad'),
      ('emp-am-sec', 'demo-academicMasterSecondary', 'EMP-S02', 'Academic', 'Master Secondary', 'academicMasterSecondary', 'dept-acad'),
      ('emp-acc', 'demo-accountsStaff', 'EMP-F01', 'Peter', 'Otieno', 'accountsStaff', 'dept-fin'),
      ('emp-hr', 'demo-hrStaff', 'EMP-H01', 'Rose', 'Macha', 'hrStaff', 'dept-admin'),
      ('emp-doc', 'demo-schoolDoctor', 'EMP-H02', 'Sarah', 'Mollel', 'schoolDoctor', 'dept-health'),
      ('emp-sec', 'demo-headSecurity', 'EMP-S03', 'James', 'Kassim', 'headSecurity', 'dept-sec'),
      ('emp-chef', 'demo-headChef', 'EMP-K01', 'Anna', 'Lyimo', 'headChef', 'dept-kitchen'),
      ('emp-driver', 'demo-headDriver', 'EMP-T01', 'Michael', 'Bakari', 'headDriver', 'dept-transport'),
    ];
    for (final s in staff) {
      final role = s.$6;
      final isLowerOnly = role.contains('Lower');
      final isSecondaryOnly = role.contains('Secondary');
      if (schoolId == lowerSchoolId && isSecondaryOnly) continue;
      if (schoolId == secondarySchoolId && isLowerOnly) continue;
      await conn.execute(
        '''
        INSERT INTO hr_employees (
          id, school_id, employee_number, first_name, last_name, gender, department_id, role_id,
          employment_type, hire_date, status, user_id, basic_salary, created_at
        ) VALUES (
          :id, :schoolId, :empNo, :first, :last, 'FEMALE', :dept, :role, 'PERMANENT', '2020-01-15', 'ACTIVE',
          :userId, :salary, NOW()
        )
        ON DUPLICATE KEY UPDATE first_name = VALUES(first_name), last_name = VALUES(last_name), user_id = VALUES(user_id), school_id = VALUES(school_id)
        ''',
        {
          'id': '$empPrefix-${s.$1}',
          'schoolId': schoolId,
          'empNo': s.$3,
          'first': s.$4,
          'last': s.$5,
          'dept': '$empPrefix-${s.$7}',
          'role': s.$6,
          'userId': s.$2,
          'salary': 1500000,
        },
      );
    }
  }

  Future<void> _seedParentLinks(MysqlDatabase db) async {
    final studentsRepo = MysqlStudentRepository(db);
    final users = MysqlUserRepository(db);
    final memberships = MysqlUserSchoolMembershipRepository(db);
    await DemoParentFamilySeed.ensureDemoParentUsers(users: users, memberships: memberships);

    final parentProvisioning = ParentProvisioningService(
      users: users,
      provisioning: SchoolUserProvisioningService(users: users, memberships: memberships),
      students: studentsRepo,
    );
    final conn = await db.connection();
    await conn.execute(
      '''
      DELETE sp FROM student_parents sp
      INNER JOIN parents p ON p.id = sp.parent_id
      INNER JOIN students s ON s.id = sp.student_id
      WHERE (s.id LIKE 'std-lower-%' OR s.id LIKE 'std-rc-%')
        AND p.user_id = 'demo-parent'
      ''',
    );
    final rows = await conn.execute(
      '''
      SELECT id FROM students
      WHERE id LIKE 'std-lower-%' OR id LIKE 'std-rc-%'
      ORDER BY id
      ''',
    );
    for (final row in rows.rows) {
      final studentId = row.assoc()['id']?.toString() ?? '';
      if (studentId.isEmpty) continue;
      final current = await studentsRepo.getStudent(studentId);
      if (current == null) continue;
      final withContact = DemoParentFamilySeed.applyGuardian(current);
      if (withContact == null) continue;
      if (withContact.guardianEmail != current.guardianEmail ||
          withContact.guardianFirstName != current.guardianFirstName) {
        await studentsRepo.saveStudent(withContact);
      }
      await parentProvisioning.ensureParentForStudent(withContact);
    }
  }

  Future<void> _seedAttendance(dynamic conn) async {
    const statuses = ['PRESENT', 'PRESENT', 'PRESENT', 'ABSENT', 'PRESENT', 'LATE', 'PRESENT', 'PRESENT'];
    for (var i = 0; i < statuses.length; i++) {
      final studentId = 'std-lower-${(i + 1).toString().padLeft(3, '0')}';
      final id = 'att-lower-$studentId-$_today';
      await conn.execute(
        '''
        INSERT INTO attendance_records (id, student_id, class_name, school_date, status, source, marked_by_user_id, created_at)
        VALUES (:id, :studentId, 'Standard III', :date, :status, 'CLASS_TEACHER', 'demo-classTeacher', NOW())
        ON DUPLICATE KEY UPDATE status = VALUES(status)
        ''',
        {'id': id, 'studentId': studentId, 'date': _today, 'status': statuses[i]},
      );
    }
  }

  Future<void> _seedNotifications(dynamic conn) async {
    final notes = [
      ('demo-notif-parent', 'demo-parent', 'Fee reminder', 'Term I school fees are due for your linked children'),
      ('demo-notif-hm-lower', 'demo-headmasterLower', 'Admission pending', '1 new application awaiting review'),
      ('demo-notif-am-sec', 'demo-academicMasterSecondary', 'Marks approved', 'Form II Mathematics marks ready for results'),
    ];
    for (final n in notes) {
      await conn.execute(
        '''
        INSERT INTO notifications (id, user_id, channel, title, body, is_read, created_at)
        VALUES (:id, :userId, 'IN_APP', :title, :body, 0, NOW())
        ON DUPLICATE KEY UPDATE title = VALUES(title), body = VALUES(body)
        ''',
        {'id': n.$1, 'userId': n.$2, 'title': n.$3, 'body': n.$4},
      );
    }
  }
}
