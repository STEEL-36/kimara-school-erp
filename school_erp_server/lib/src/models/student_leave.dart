import 'package:school_erp_server/src/models/student_leave_enums.dart';

/// Student leave request — parent-initiated absence / campus exit.
class StudentLeaveRequest {
  StudentLeaveRequest({
    required this.id,
    required this.studentId,
    required this.studentName,
    required this.admissionNumber,
    required this.classLabel,
    required this.parentUserId,
    required this.leaveMode,
    required this.reason,
    required this.details,
    required this.departureDate,
    required this.returnDate,
    required this.workflowRequestId,
    required this.workflowType,
    this.schoolId,
    this.guardianCollectingStudent,
    this.guardianPhone,
    this.attachments = const [],
    this.gatePassNumber,
    this.gatePassStatus = 'NONE',
    this.status = 'PENDING',
    this.currentStage = 'parentRequest',
    this.attendanceMarked = false,
    this.attendanceStatus = 'APPROVED_LEAVE',
    this.notifications = const [],
    this.createdAt,
    this.actualReturnDate,
    this.approvedBy,
    this.approvedAt,
    this.exitRecordedAt,
    this.medicalReviewId,
  });

  final String id;
  final String? schoolId;
  final String studentId;
  final String studentName;
  final String admissionNumber;
  final String classLabel;
  final String parentUserId;
  final String leaveMode;
  final String reason;
  final String details;
  final String departureDate;
  final String returnDate;
  final String? actualReturnDate;
  final String workflowRequestId;
  final String workflowType;
  final String? guardianCollectingStudent;
  final String? guardianPhone;
  final List<String> attachments;
  final String? gatePassNumber;
  final String gatePassStatus;
  final String status;
  final String currentStage;
  final bool attendanceMarked;
  final String attendanceStatus;
  final List<Map<String, dynamic>> notifications;
  final String? createdAt;
  final String? approvedBy;
  final String? approvedAt;
  final String? exitRecordedAt;
  final String? medicalReviewId;

  String get leaveType => LeaveType.fromRaw(leaveMode)?.code ?? leaveMode.toLowerCase();
  String get leaveReason => LeaveReason.fromRaw(reason)?.code ?? reason.toLowerCase();
  String get workflowInstanceId => workflowRequestId;
  String get currentApprovalLevel => currentStage;
  List<String> get attachmentUrls => attachments;

  Map<String, dynamic> toJson() => {
        'id': id,
        'schoolId': schoolId,
        'studentId': studentId,
        'parentId': parentUserId,
        'parentUserId': parentUserId,
        'studentName': studentName,
        'admissionNumber': admissionNumber,
        'classLabel': classLabel,
        'class': classLabel,
        'leaveMode': leaveMode,
        'leaveType': leaveType,
        'reason': reason,
        'leaveReason': leaveReason,
        'details': details,
        'description': details,
        'departureDate': departureDate,
        'returnDate': returnDate,
        'expectedReturnDate': returnDate,
        'actualReturnDate': actualReturnDate,
        'workflowRequestId': workflowRequestId,
        'workflowInstanceId': workflowInstanceId,
        'workflowType': workflowType,
        'guardianCollectingStudent': guardianCollectingStudent,
        'guardianName': guardianCollectingStudent,
        'guardianPhone': guardianPhone,
        'attachments': attachments,
        'attachmentUrls': attachments,
        'gatePassNumber': gatePassNumber,
        'gatePassStatus': gatePassStatus,
        'status': status,
        'statusCode': LeaveStatus.fromRaw(status)?.code ?? status.toLowerCase(),
        'currentStage': currentStage,
        'currentApprovalLevel': currentApprovalLevel,
        'attendanceMarked': attendanceMarked,
        'attendanceStatus': attendanceStatus,
        'notifications': notifications,
        'createdAt': createdAt,
        'approvedBy': approvedBy,
        'approvedAt': approvedAt,
        'exitRecordedAt': exitRecordedAt,
        'medicalReviewId': medicalReviewId,
      };

  StudentLeaveRequest copyWith({
    String? status,
    String? currentStage,
    String? gatePassNumber,
    String? gatePassStatus,
    bool? attendanceMarked,
    String? attendanceStatus,
    List<Map<String, dynamic>>? notifications,
    String? actualReturnDate,
    String? approvedBy,
    String? approvedAt,
    String? exitRecordedAt,
    String? medicalReviewId,
    String? guardianPhone,
  }) {
    return StudentLeaveRequest(
      id: id,
      schoolId: schoolId,
      studentId: studentId,
      studentName: studentName,
      admissionNumber: admissionNumber,
      classLabel: classLabel,
      parentUserId: parentUserId,
      leaveMode: leaveMode,
      reason: reason,
      details: details,
      departureDate: departureDate,
      returnDate: returnDate,
      workflowRequestId: workflowRequestId,
      workflowType: workflowType,
      guardianCollectingStudent: guardianCollectingStudent,
      guardianPhone: guardianPhone ?? this.guardianPhone,
      attachments: attachments,
      gatePassNumber: gatePassNumber ?? this.gatePassNumber,
      gatePassStatus: gatePassStatus ?? this.gatePassStatus,
      status: status ?? this.status,
      currentStage: currentStage ?? this.currentStage,
      attendanceMarked: attendanceMarked ?? this.attendanceMarked,
      attendanceStatus: attendanceStatus ?? this.attendanceStatus,
      notifications: notifications ?? this.notifications,
      createdAt: createdAt,
      actualReturnDate: actualReturnDate ?? this.actualReturnDate,
      approvedBy: approvedBy ?? this.approvedBy,
      approvedAt: approvedAt ?? this.approvedAt,
      exitRecordedAt: exitRecordedAt ?? this.exitRecordedAt,
      medicalReviewId: medicalReviewId ?? this.medicalReviewId,
    );
  }
}
