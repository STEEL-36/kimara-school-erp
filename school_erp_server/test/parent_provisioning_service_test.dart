import 'package:excel/excel.dart';
import 'package:school_erp_server/src/auth/password_hasher.dart';
import 'package:school_erp_server/src/models/institution.dart';
import 'package:school_erp_server/src/models/student_registration.dart';
import 'package:school_erp_server/src/repositories/student_repository.dart';
import 'package:school_erp_server/src/repositories/user_repository.dart';
import 'package:school_erp_server/src/repositories/user_school_membership_repository.dart';
import 'package:school_erp_server/src/services/parent_provisioning_service.dart';
import 'package:school_erp_server/src/services/school_user_provisioning_service.dart';
import 'package:school_erp_server/src/services/student_batch_service.dart';
import 'package:school_erp_server/src/services/student_service.dart';
import 'package:test/test.dart';

void main() {
  late InMemoryUserRepository users;
  late InMemoryStudentRepository students;
  late ParentProvisioningService service;

  setUp(() {
    users = InMemoryUserRepository();
    students = InMemoryStudentRepository();
    service = ParentProvisioningService(
      users: users,
      provisioning: SchoolUserProvisioningService(
        users: users,
        memberships: InMemoryUserSchoolMembershipRepository(),
      ),
      students: students,
    );
  });

  StudentRegistration _student({
    required String id,
    required String admissionNo,
    String? guardianEmail,
    String primaryContact = 'GUARDIAN',
  }) {
    return StudentRegistration(
      id: id,
      schoolId: Institution.id,
      admissionNo: admissionNo,
      firstName: 'Asha',
      lastName: 'Mwangi',
      gender: 'FEMALE',
      dateOfBirth: '2015-01-01',
      className: 'Form 1',
      streamName: 'A',
      academicYear: '2026',
      studentType: 'DAY_SCHOLAR',
      studentStatus: 'PENDING_APPROVAL',
      primaryContact: primaryContact,
      guardianFirstName: 'Grace',
      guardianLastName: 'Mwangi',
      guardianPhone: '+255700000001',
      guardianEmail: guardianEmail,
      fatherPhone: '+255700000002',
    );
  }

  test('creates parent account from guardian email and links student', () async {
    final student = _student(id: 'std-test-1', admissionNo: 'ADM-TEST-001', guardianEmail: 'guardian.new@dello.test');
    await students.createStudent(student);

    final result = await service.ensureParentForStudent(student);

    expect(result.status, 'created');
    expect(result.email, 'guardian.new@dello.test');
    expect(result.temporaryPassword, isNotEmpty);

    final linked = await students.listStudentsForParent(result.parentUserId!);
    expect(linked.map((s) => s.id), contains('std-test-1'));
  });

  test('links existing parent account by email', () async {
    await users.createUser(
      id: 'usr-existing-parent',
      email: 'existing.parent@dello.test',
      fullName: 'Existing Parent',
      passwordHash: PasswordHasher.hash('TestPass1!'),
    );
    await users.assignRole('usr-existing-parent', 'parent');
    final student = _student(id: 'std-test-2', admissionNo: 'ADM-TEST-002', guardianEmail: 'existing.parent@dello.test');
    await students.createStudent(student);

    final result = await service.ensureParentForStudent(student);

    expect(result.status, 'linked');
    expect(result.parentUserId, 'usr-existing-parent');
    expect(result.temporaryPassword, isNull);
  });

  test('skips when no parent email is available', () async {
    final result = await service.ensureParentForStudent(
      _student(id: 'std-test-3', admissionNo: 'ADM-TEST-003'),
    );
    expect(result.status, 'skipped_no_email');
  });

  test('skips deceased parent emails and provisions living mother or guardian portal instead', () async {
    final fatherDeceasedStudent = StudentRegistration(
      id: 'std-test-deceased-father',
      schoolId: Institution.id,
      admissionNo: 'ADM-TEST-004',
      firstName: 'Juma',
      lastName: 'Salim',
      gender: 'MALE',
      dateOfBirth: '2014-03-10',
      className: 'Standard VI',
      streamName: 'A',
      academicYear: '2026',
      studentType: 'DAY_SCHOLAR',
      studentStatus: 'PENDING_APPROVAL',
      fatherLivingStatus: 'DECEASED',
      fatherEmail: 'deceased.father@dello.test',
      motherLivingStatus: 'ALIVE',
      motherFirstName: 'Halima',
      motherLastName: 'Salim',
      motherPhone: '+255711111111',
      motherEmail: 'halima.mother@dello.test',
      primaryContact: 'FATHER',
    );
    await students.createStudent(fatherDeceasedStudent);

    final motherResult = await service.ensureParentForStudent(fatherDeceasedStudent);
    expect(motherResult.status, 'created');
    expect(motherResult.relationship, 'MOTHER');
    expect(motherResult.email, 'halima.mother@dello.test');

    final orphanWithGuardian = StudentRegistration(
      id: 'std-test-orphan',
      schoolId: Institution.id,
      admissionNo: 'ADM-TEST-005',
      firstName: 'Neema',
      lastName: 'Khamis',
      gender: 'FEMALE',
      dateOfBirth: '2013-07-22',
      className: 'Standard VII',
      streamName: 'B',
      academicYear: '2026',
      studentType: 'DAY_SCHOLAR',
      studentStatus: 'PENDING_APPROVAL',
      fatherLivingStatus: 'DECEASED',
      fatherEmail: 'dead.dad@dello.test',
      motherLivingStatus: 'DECEASED',
      motherEmail: 'dead.mom@dello.test',
      guardianFirstName: 'Auntie',
      guardianLastName: 'Rehema',
      guardianRelation: 'AUNT',
      guardianPhone: '+255722222222',
      guardianEmail: 'rehema.guardian@dello.test',
      primaryContact: 'GUARDIAN',
    );
    await students.createStudent(orphanWithGuardian);

    final guardianResult = await service.ensureParentForStudent(orphanWithGuardian);
    expect(guardianResult.status, 'created');
    expect(guardianResult.relationship, 'AUNT');
    expect(guardianResult.email, 'rehema.guardian@dello.test');
  });

  test('StudentService and StudentBatchService enforce deceased parent and guardian rules', () async {
    final studentSvc = StudentService(students)..bindParentProvisioning(service);
    final batchSvc = StudentBatchService(studentSvc, users: users);

    // Reject selecting a deceased father as primaryContact.
    await expectLater(
      () => studentSvc.admitStudent({
        'admissionNo': 'ADM-LV-1',
        'firstName': 'Musa',
        'lastName': 'Hassan',
        'gender': 'MALE',
        'dateOfBirth': '2015-05-01',
        'nationality': 'Tanzanian',
        'className': 'Standard V',
        'streamName': 'A',
        'academicYear': '2026',
        'studentType': 'DAY_SCHOLAR',
        'fatherLivingStatus': 'DECEASED',
        'primaryContact': 'FATHER',
      }),
      throwsArgumentError,
    );

    // Reject both parents deceased without guardian name & phone.
    await expectLater(
      () => studentSvc.admitStudent({
        'admissionNo': 'ADM-LV-2',
        'firstName': 'Amina',
        'lastName': 'Bakari',
        'gender': 'FEMALE',
        'dateOfBirth': '2015-06-01',
        'nationality': 'Tanzanian',
        'className': 'Standard V',
        'streamName': 'A',
        'academicYear': '2026',
        'studentType': 'DAY_SCHOLAR',
        'fatherLivingStatus': 'DECEASED',
        'motherLivingStatus': 'DECEASED',
      }),
      throwsArgumentError,
    );

    // Accept both parents deceased when guardian is supplied and auto-resolve primaryContact to GUARDIAN.
    final orphanAdmitted = await studentSvc.admitStudent({
      'admissionNo': 'ADM-LV-3',
      'firstName': 'Amina',
      'lastName': 'Bakari',
      'gender': 'FEMALE',
      'dateOfBirth': '2015-06-01',
      'nationality': 'Tanzanian',
      'className': 'Standard V',
      'streamName': 'A',
      'academicYear': '2026',
      'studentType': 'DAY_SCHOLAR',
      'fatherLivingStatus': 'DECEASED',
      'motherLivingStatus': 'DECEASED',
      'guardianFirstName': 'Mariam',
      'guardianLastName': 'Ally',
      'guardianPhone': '+255733333333',
      'guardianEmail': 'mariam.ally@dello.test',
      'guardianRelation': 'Grandmother',
    });
    expect(orphanAdmitted.student.primaryContact, 'GUARDIAN');
    expect(orphanAdmitted.parentAccount?.email, 'mariam.ally@dello.test');

    // Batch template checks living parent/guardian rules row-by-row.
    final templateBytes = batchSvc.generateTemplateBytes();
    final excel = Excel.decodeBytes(templateBytes);
    final sheet = excel[StudentBatchService.dataSheetName];
    final headers = sheet.rows.first.map((c) => c?.value.toString() ?? '').toList();
    List<CellValue> buildRow(Map<String, String> values) => [
          for (final h in headers) TextCellValue(values[h] ?? ''),
        ];

    // Invalid: both deceased, missing guardian.
    sheet.appendRow(buildRow({
      'firstName': 'Said',
      'lastName': 'Nuru',
      'gender': 'MALE',
      'dateOfBirth': '2016-01-10',
      'className': 'Standard IV',
      'streamName': 'A',
      'academicYear': '2026',
      'studentType': 'DAY_SCHOLAR',
      'fatherLivingStatus': 'DECEASED',
      'motherLivingStatus': 'DECEASED',
      'fatherPhone': '+255700000099',
    }));

    // Valid: father deceased, mother alive, no explicit primaryContact -> auto-selects MOTHER.
    sheet.appendRow(buildRow({
      'firstName': 'Salma',
      'lastName': 'Omari',
      'gender': 'FEMALE',
      'dateOfBirth': '2016-02-14',
      'className': 'Standard IV',
      'streamName': 'A',
      'academicYear': '2026',
      'studentType': 'DAY_SCHOLAR',
      'fatherLivingStatus': 'DECEASED',
      'motherLivingStatus': 'ALIVE',
      'motherFirstName': 'Hawa',
      'motherLastName': 'Omari',
      'motherPhone': '+255744444444',
      'motherEmail': 'hawa.omari@dello.test',
      'primaryContact': '',
    }));

    final batchResult = await batchSvc.registerFromExcelBytes(excel.encode()!, schoolId: Institution.id);
    expect(batchResult.failed, 1);
    expect(batchResult.errors.single.message, contains('Guardian name and phone number are required'));
    expect(batchResult.created, 1);
    final savedSalma = await students.getStudent(batchResult.items.single['id'] as String);
    expect(savedSalma?.fatherLivingStatus, 'DECEASED');
    expect(savedSalma?.primaryContact, 'MOTHER');
  });
}
