class StudentSummary {
  StudentSummary({
    required this.id,
    required this.admissionNo,
    this.bankControlNumber,
    required this.fullName,
    required this.studentType,
    required this.className,
    required this.streamName,
    this.studentStatus = 'PENDING_APPROVAL',
    this.academicApprovalStatus = 'PENDING',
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

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'admissionNo': admissionNo,
      if (bankControlNumber != null && bankControlNumber!.isNotEmpty)
        'bankControlNumber': bankControlNumber,
      'fullName': fullName,
      'studentType': studentType,
      'className': className,
      'streamName': streamName,
      'studentStatus': studentStatus,
      'academicApprovalStatus': academicApprovalStatus,
    };
  }
}
