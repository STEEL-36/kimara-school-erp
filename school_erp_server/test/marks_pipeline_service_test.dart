import 'package:school_erp_server/src/auth/jwt_claims.dart';
import 'package:school_erp_server/src/models/auth_user.dart';
import 'package:school_erp_server/src/models/erp_role.dart';
import 'package:school_erp_server/src/models/mark_sheet.dart';
import 'package:school_erp_server/src/models/subject_teacher.dart';
import 'package:school_erp_server/src/repositories/academic_structure_repository.dart';
import 'package:school_erp_server/src/repositories/subject_teacher_repository.dart';
import 'package:school_erp_server/src/services/marks_pipeline_service.dart';
import 'package:school_erp_server/src/tenant/tenant_context.dart';
import 'package:school_erp_server/src/testing/test_fixtures.dart';
import 'package:test/test.dart';

void main() {
  late InMemorySubjectTeacherRepository subjectRepo;
  late InMemoryAcademicStructureRepository academicRepo;
  late MarksPipelineService pipeline;

  setUp(() {
    TestFixtures.seedAcademicPipelineFixtures();
    subjectRepo = InMemorySubjectTeacherRepository();
    academicRepo = InMemoryAcademicStructureRepository();
    pipeline = MarksPipelineService(
      academicRepoFactory: (_) => academicRepo,
      subjectTeacherRepo: subjectRepo,
    );
  });

  test('bridgeTeacherSubmission creates HOD_PENDING mark sheet', () async {
    const userId = 'usr-subjectTeacher-a';
    const assessmentId = 'asm-unit-1';
    InMemorySubjectTeacherRepository.seedAssignment(
      userId,
      const SubjectTeacherAssignment(subject: 'Mathematics', className: 'Form 1', streamName: 'A'),
    );
    await subjectRepo.saveAssessment(
      userId,
      const SubjectAssessment(
        id: assessmentId,
        name: 'Unit Test Exam',
        className: 'Form 1',
        streamName: 'A',
        type: 'EXAM',
        maxMarks: 100,
        weightPercent: 100,
        status: 'OPEN',
      ),
    );
    await subjectRepo.saveMark(
      userId,
      const SubjectMarkEntry(
        id: 'mk-1',
        assessmentId: assessmentId,
        studentId: TestFixtures.studentAId,
        studentName: 'Amina Juma',
        score: 75,
        maxMarks: 100,
        status: 'DRAFT',
      ),
    );

    final tenant = TenantContext(
      user: const AuthUser(
        id: userId,
        email: 'subjectTeacher-a@dello.test',
        fullName: 'Test subjectTeacher',
        roleCodes: ['subjectTeacher'],
      ),
      claims: JwtClaims(
        userId: userId,
        roles: ['subjectTeacher'],
        institutionId: TestFixtures.schoolA,
        activeAcademicUnit: 'SECONDARY',
        activeRole: 'subjectTeacher',
        expiresAtEpoch: DateTime.now().add(const Duration(hours: 1)).millisecondsSinceEpoch ~/ 1000,
      ),
      activeRole: ErpRole.subjectTeacher,
    );

    final sheet = await pipeline.bridgeTeacherSubmission(
      tenant: tenant,
      userId: userId,
      assessmentId: assessmentId,
    );

    expect(sheet.status, MarkSheetStatus.hodPending);
    expect(sheet.subject, 'Mathematics');
    expect(sheet.entries, hasLength(1));
    expect(sheet.entries.first.score, 75);
  });
}
