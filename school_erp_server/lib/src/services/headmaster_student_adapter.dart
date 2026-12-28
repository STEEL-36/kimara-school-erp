import 'package:school_erp_server/src/models/headmaster.dart';
import 'package:school_erp_server/src/models/student_registration.dart';

HeadmasterStudentRecord headmasterRecordFromRegistration(StudentRegistration student) {
  return HeadmasterStudentRecord(
    id: student.id,
    admissionNo: student.admissionNo,
    fullName: student.fullName,
    gender: student.gender,
    className: student.className,
    streamName: student.streamName,
    status: _headmasterStatus(student.studentStatus),
    boardingStatus: student.studentType == 'BOARDING' ? 'BOARDING' : 'DAY',
  );
}

AdmissionApplication admissionApplicationFromStudent(StudentRegistration student) {
  final submitted = DateTime.now().toIso8601String().substring(0, 10);
  return AdmissionApplication(
    id: student.id,
    applicantName: student.fullName,
    gender: student.gender,
    classApplied: student.className,
    status: student.studentStatus == 'PENDING_APPROVAL' ? 'PENDING_REVIEW' : 'REGISTERED',
    documentsStatus: 'COMPLETE',
    source: 'SIS',
    submittedDate: submitted,
    admissionNumber: student.admissionNo,
    workflowStage: _workflowStage(student),
  );
}

String _workflowStage(StudentRegistration student) {
  if (student.academicApprovalStatus == 'PENDING') return 'ACADEMIC_PENDING';
  if (student.financeApprovalStatus == 'PENDING') return 'FEE_PENDING';
  if (student.boardingApprovalStatus == 'PENDING') return 'BOARDING_PENDING';
  if (student.transportApprovalStatus == 'PENDING') return 'TRANSPORT_PENDING';
  return 'CLASS_ASSIGNED';
}

String _headmasterStatus(String studentStatus) => switch (studentStatus) {
      'PENDING_APPROVAL' => 'PENDING_ACTIVATION',
      'ACTIVE' => 'ACTIVE',
      'SUSPENDED' => 'SUSPENDED',
      'WITHDRAWN' => 'WITHDRAWN',
      'TRANSFERRED' => 'WITHDRAWN',
      'GRADUATED' || 'ALUMNI' => 'GRADUATED',
      _ => studentStatus,
    };

String studentStatusFromHeadmasterAction(String action, {required String currentStatus}) {
  return switch (action.toUpperCase()) {
    'SUSPEND' => 'SUSPENDED',
    'WITHDRAW' => 'WITHDRAWN',
    'RE_ADMIT' || 'ACTIVATE' => 'ACTIVE',
    'PROMOTE' => currentStatus,
    _ => currentStatus,
  };
}

Map<String, dynamic> headmasterQuickAdmissionPayload({
  required Map<String, dynamic> body,
  required String admissionNo,
  required String studentId,
  required String applicantName,
  required String classApplied,
  required String gender,
}) {
  final nameParts = applicantName.split(' ').where((p) => p.isNotEmpty).toList();
  final firstName = body['firstName'] as String? ?? (nameParts.isNotEmpty ? nameParts.first : 'Student');
  final lastName = body['lastName'] as String? ??
      (nameParts.length > 1 ? nameParts.sublist(1).join(' ') : 'Unknown');
  final boarding = body['hostelAssignment'] != null;
  return {
    'id': studentId,
    'schoolId': body['schoolId'] as String? ?? 'sch-1',
    'admissionNo': admissionNo,
    'firstName': firstName,
    'lastName': lastName,
    'gender': gender,
    'dateOfBirth': body['dateOfBirth'] as String? ?? '2010-01-01',
    'className': classApplied,
    'streamName': body['stream'] as String? ?? 'A',
    'academicYear': body['academicYear'] as String? ?? '${DateTime.now().year}',
    'studentType': boarding ? 'BOARDING' : 'DAY_SCHOLAR',
    'transportRequired': body['transportRequired'] as bool? ?? false,
    'primaryContact': body['primaryContact'] as String? ?? 'GUARDIAN',
    'guardianPhone': body['guardianPhone'] as String? ??
        body['phone'] as String? ??
        body['fatherPhone'] as String? ??
        '+255700000001',
    if (body['guardianEmail'] != null) 'guardianEmail': body['guardianEmail'],
    if (body['fatherEmail'] != null) 'fatherEmail': body['fatherEmail'],
    if (body['motherEmail'] != null) 'motherEmail': body['motherEmail'],
    if (body['fatherPhone'] != null) 'fatherPhone': body['fatherPhone'],
    if (body['motherPhone'] != null) 'motherPhone': body['motherPhone'],
  };
}

Map<String, dynamic> admissionApplicationJson(AdmissionApplication admission, {String? studentId}) {
  return {
    ...admission.toJson(),
    if (studentId != null && studentId.isNotEmpty) 'studentId': studentId,
  };
}
