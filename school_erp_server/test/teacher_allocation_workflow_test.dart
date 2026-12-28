import 'package:school_erp_server/src/models/teacher_qualification.dart';
import 'package:school_erp_server/src/repositories/academic_structure_repository.dart';
import 'package:school_erp_server/src/repositories/teacher_qualification_repository.dart';
import 'package:school_erp_server/src/services/teacher_allocation_workflow_service.dart';
import 'package:test/test.dart';

void main() {
  late InMemoryAcademicStructureRepository academics;
  late InMemoryTeacherQualificationRepository qualifications;
  late TeacherAllocationWorkflowService workflow;

  setUp(() {
    academics = InMemoryAcademicStructureRepository();
    qualifications = InMemoryTeacherQualificationRepository();
    workflow = TeacherAllocationWorkflowService(
      repository: academics,
      qualifications: qualifications,
    );
  });

  test('rejects allocation when teacher not qualified', () async {
    await qualifications.add(
      TeacherSubjectQualification(
        id: 'q1',
        schoolId: 'sch-1',
        teacherId: 'emp-1',
        subjectId: 'math',
        subjectName: 'Mathematics',
      ),
    );

    expect(
      () => workflow.createAllocation(
        schoolId: 'sch-1',
        actorUserId: 'admin',
        body: {
          'teacherId': 'emp-1',
          'teacherName': 'John Mushi',
          'subjectName': 'History',
          'className': 'Form 3',
          'streamName': 'A',
          'weeklyHours': 4,
        },
      ),
      throwsA(isA<ArgumentError>()),
    );
  });

  test('allows qualified teacher allocation', () async {
    await qualifications.add(
      TeacherSubjectQualification(
        id: 'q1',
        schoolId: 'sch-1',
        teacherId: 'emp-1',
        subjectId: 'math',
        subjectName: 'Mathematics',
      ),
    );

    final created = await workflow.createAllocation(
      schoolId: 'sch-1',
      actorUserId: 'admin',
      body: {
        'teacherId': 'emp-1',
        'teacherName': 'John Mushi',
        'subjectName': 'Mathematics',
        'className': 'Form 3',
        'streamName': 'A',
        'weeklyHours': 4,
        'topicsTotal': 40,
      },
    );

    expect(created.subjectName, 'Mathematics');
    expect(created.teacherName, 'John Mushi');
  });
}
