import 'package:school_erp_server/src/models/student_leave_enums.dart';

/// Gate pass issued after leave approval (boarding).
class GatePass {
  const GatePass({
    required this.gatePassNumber,
    required this.schoolId,
    required this.leaveRequestId,
    required this.studentName,
    required this.admissionNumber,
    required this.classLabel,
    required this.leaveReason,
    required this.departureDate,
    required this.returnDate,
    required this.approvedBy,
    required this.guardianName,
    required this.guardianPhone,
    this.status = GatePassStatus.pendingExit,
    this.exitRecordedAt,
    this.returnRecordedAt,
  });

  final String gatePassNumber;
  final String schoolId;
  final String leaveRequestId;
  final String studentName;
  final String admissionNumber;
  final String classLabel;
  final String leaveReason;
  final String departureDate;
  final String returnDate;
  final String approvedBy;
  final String guardianName;
  final String guardianPhone;
  final GatePassStatus status;
  final String? exitRecordedAt;
  final String? returnRecordedAt;

  Map<String, dynamic> toJson() => {
        'gatePassNumber': gatePassNumber,
        'schoolId': schoolId,
        'leaveRequestId': leaveRequestId,
        'studentName': studentName,
        'admissionNumber': admissionNumber,
        'classLabel': classLabel,
        'class': classLabel,
        'leaveReason': leaveReason,
        'departureDate': departureDate,
        'returnDate': returnDate,
        'approvedBy': approvedBy,
        'guardianName': guardianName,
        'guardianPhone': guardianPhone,
        'status': status.apiCode,
        'statusLabel': status.label,
        'exitRecordedAt': exitRecordedAt,
        'returnRecordedAt': returnRecordedAt,
      };

  factory GatePass.fromLeave(Map<String, dynamic> leave, {String approvedBy = ''}) {
    return GatePass(
      gatePassNumber: leave['gatePassNumber'] as String? ?? '',
      schoolId: leave['schoolId'] as String? ?? '',
      leaveRequestId: leave['id'] as String? ?? '',
      studentName: leave['studentName'] as String? ?? '',
      admissionNumber: leave['admissionNumber'] as String? ?? '',
      classLabel: leave['classLabel'] as String? ?? '',
      leaveReason: leave['reason'] as String? ?? '',
      departureDate: leave['departureDate'] as String? ?? '',
      returnDate: leave['returnDate'] as String? ?? '',
      approvedBy: approvedBy.isNotEmpty ? approvedBy : leave['approvedBy'] as String? ?? '',
      guardianName: leave['guardianCollectingStudent'] as String? ?? '',
      guardianPhone: leave['guardianPhone'] as String? ?? '',
      status: GatePassStatus.fromRaw(leave['gatePassStatus'] as String?) == GatePassStatus.none
          ? GatePassStatus.pendingExit
          : GatePassStatus.fromRaw(leave['gatePassStatus'] as String?),
      exitRecordedAt: leave['exitRecordedAt'] as String?,
      returnRecordedAt: leave['actualReturnDate'] as String?,
    );
  }
}
