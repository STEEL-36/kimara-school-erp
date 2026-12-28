import 'package:school_erp_server/src/models/student_registration.dart';
import 'package:school_erp_server/src/services/headmaster_student_adapter.dart';
import 'package:test/test.dart';

void main() {
  test('maps registration to headmaster student record', () {
    final reg = StudentRegistration(
      id: 'std-1',
      admissionNo: 'ADM-001',
      firstName: 'Asha',
      lastName: 'Juma',
      gender: 'FEMALE',
      dateOfBirth: '2012-01-01',
      className: 'Form 1',
      streamName: 'A',
      academicYear: '2026',
      studentType: 'BOARDING',
      studentStatus: 'PENDING_APPROVAL',
      primaryContact: 'GUARDIAN',
      guardianPhone: '+255700000001',
    );

    final record = headmasterRecordFromRegistration(reg);
    expect(record.id, 'std-1');
    expect(record.status, 'PENDING_ACTIVATION');
    expect(record.boardingStatus, 'BOARDING');
  });

  test('maps pending SIS student to admission application', () {
    final reg = StudentRegistration(
      id: 'st-adm-1',
      admissionNo: 'ADM-2026-99',
      firstName: 'Ben',
      lastName: 'Kimaro',
      gender: 'MALE',
      dateOfBirth: '2011-05-05',
      className: 'Form 2',
      streamName: 'B',
      academicYear: '2026',
      studentType: 'DAY_SCHOLAR',
      studentStatus: 'PENDING_APPROVAL',
      primaryContact: 'GUARDIAN',
      guardianPhone: '+255700000002',
      academicApprovalStatus: 'PENDING',
    );

    final app = admissionApplicationFromStudent(reg);
    expect(app.id, 'st-adm-1');
    expect(app.source, 'SIS');
    expect(app.status, 'PENDING_REVIEW');
    expect(app.workflowStage, 'ACADEMIC_PENDING');
  });
}
