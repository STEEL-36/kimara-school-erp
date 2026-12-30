import 'package:school_erp_app/src/features/students/domain/student_detail.dart';

class Student {
  const Student({
    required this.id,
    required this.admissionNo,
    this.bankControlNumber,
    required this.fullName,
    required this.studentType,
    required this.className,
    required this.streamName,
    this.studentStatus = 'PENDING_APPROVAL',
    this.academicApprovalStatus = 'PENDING',
    this.passportPhotoDocumentId,
  });

  final String id;
  final String admissionNo;
  final String? bankControlNumber;
  final String fullName;
  final String studentType;
  final String className;
  final String streamName;
  final String studentStatus;
  final String academicApprovalStatus;
  final String? passportPhotoDocumentId;

  bool get isAcademicallyEnrolled => academicApprovalStatus == 'ACCEPTED';

  String get displayStatus => studentStatus == 'ACTIVE'
      ? 'Active'
      : isAcademicallyEnrolled
          ? 'Enrolled — pending other approvals'
          : studentStatus.replaceAll('_', ' ');

  factory Student.fromDetail(StudentDetail detail) => Student(
        id: detail.id,
        admissionNo: detail.admissionNo,
        bankControlNumber: detail.bankControlNumber,
        fullName: detail.fullName,
        studentType: detail.studentType,
        className: detail.className,
        streamName: detail.streamName,
        studentStatus: detail.studentStatus,
        academicApprovalStatus: detail.academicApprovalStatus,
        passportPhotoDocumentId: detail.passportPhotoDocumentId,
      );
}
