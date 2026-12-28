/// Human Resource Management & Payroll domain models.

import 'package:school_erp_server/src/models/employee_profile.dart';

enum EmployeeStatus {
  active,
  onLeave,
  suspended,
  terminated;

  static EmployeeStatus fromRaw(String? v) {
    switch (v?.toUpperCase()) {
      case 'ON_LEAVE':
        return EmployeeStatus.onLeave;
      case 'SUSPENDED':
        return EmployeeStatus.suspended;
      case 'TERMINATED':
        return EmployeeStatus.terminated;
      default:
        return EmployeeStatus.active;
    }
  }

  String get wire => switch (this) {
        EmployeeStatus.active => 'ACTIVE',
        EmployeeStatus.onLeave => 'ON_LEAVE',
        EmployeeStatus.suspended => 'SUSPENDED',
        EmployeeStatus.terminated => 'TERMINATED',
      };
}

enum EmploymentType {
  permanent,
  contract,
  partTime,
  intern;

  static EmploymentType fromRaw(String? v) {
    switch (v?.toUpperCase()) {
      case 'CONTRACT':
        return EmploymentType.contract;
      case 'PART_TIME':
        return EmploymentType.partTime;
      case 'INTERN':
        return EmploymentType.intern;
      default:
        return EmploymentType.permanent;
    }
  }

  String get wire => switch (this) {
        EmploymentType.permanent => 'PERMANENT',
        EmploymentType.contract => 'CONTRACT',
        EmploymentType.partTime => 'PART_TIME',
        EmploymentType.intern => 'INTERN',
      };
}

enum StaffLeaveType {
  annual,
  sick,
  maternity,
  paternity,
  unpaid,
  compassionate,
  other;

  static StaffLeaveType fromRaw(String? v) {
    switch (v?.toUpperCase()) {
      case 'SICK':
        return StaffLeaveType.sick;
      case 'MATERNITY':
        return StaffLeaveType.maternity;
      case 'PATERNITY':
        return StaffLeaveType.paternity;
      case 'UNPAID':
        return StaffLeaveType.unpaid;
      case 'COMPASSIONATE':
        return StaffLeaveType.compassionate;
      case 'OTHER':
        return StaffLeaveType.other;
      default:
        return StaffLeaveType.annual;
    }
  }

  String get wire => switch (this) {
        StaffLeaveType.annual => 'ANNUAL',
        StaffLeaveType.sick => 'SICK',
        StaffLeaveType.maternity => 'MATERNITY',
        StaffLeaveType.paternity => 'PATERNITY',
        StaffLeaveType.unpaid => 'UNPAID',
        StaffLeaveType.compassionate => 'COMPASSIONATE',
        StaffLeaveType.other => 'OTHER',
      };
}

class Department {
  const Department({required this.id, required this.schoolId, required this.name, required this.code});
  final String id;
  final String schoolId;
  final String name;
  final String code;

  Map<String, dynamic> toJson() => {'id': id, 'schoolId': schoolId, 'name': name, 'code': code};
}

class Employee {
  const Employee({
    required this.id,
    required this.schoolId,
    required this.employeeNumber,
    required this.firstName,
    this.middleName,
    required this.lastName,
    required this.gender,
    required this.dateOfBirth,
    required this.phone,
    required this.email,
    required this.address,
    required this.nationalId,
    this.tinNumber,
    this.nssfNumber,
    this.pensionNumber,
    required this.departmentId,
    required this.roleId,
    required this.employmentType,
    required this.hireDate,
    required this.status,
    this.userId,
    this.basicSalary,
    this.profilePhoto,
    this.emergencyContact,
    this.profile = const EmployeeProfile(),
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String schoolId;
  final String employeeNumber;
  final String firstName;
  final String? middleName;
  final String lastName;
  final String gender;
  final String dateOfBirth;
  final String phone;
  final String email;
  final String address;
  final String nationalId;
  final String? tinNumber;
  final String? nssfNumber;
  final String? pensionNumber;
  final String departmentId;
  final String roleId;
  final EmploymentType employmentType;
  final String hireDate;
  final EmployeeStatus status;
  final String? userId;
  final double? basicSalary;
  final String? profilePhoto;
  final String? emergencyContact;
  final EmployeeProfile profile;
  final String? createdAt;
  final String? updatedAt;

  String get fullName {
    final parts = <String>[firstName];
    if (middleName != null && middleName!.isNotEmpty) parts.add(middleName!);
    if (lastName.isNotEmpty) parts.add(lastName);
    return parts.join(' ');
  }

  Employee copyWith({
    String? id,
    String? schoolId,
    String? employeeNumber,
    String? firstName,
    String? middleName,
    String? lastName,
    String? gender,
    String? dateOfBirth,
    String? phone,
    String? email,
    String? address,
    String? nationalId,
    String? tinNumber,
    String? nssfNumber,
    String? pensionNumber,
    String? departmentId,
    String? roleId,
    EmploymentType? employmentType,
    String? hireDate,
    EmployeeStatus? status,
    String? userId,
    bool clearUserId = false,
    double? basicSalary,
    String? profilePhoto,
    String? emergencyContact,
    EmployeeProfile? profile,
    String? createdAt,
    String? updatedAt,
  }) {
    return Employee(
      id: id ?? this.id,
      schoolId: schoolId ?? this.schoolId,
      employeeNumber: employeeNumber ?? this.employeeNumber,
      firstName: firstName ?? this.firstName,
      middleName: middleName ?? this.middleName,
      lastName: lastName ?? this.lastName,
      gender: gender ?? this.gender,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      address: address ?? this.address,
      nationalId: nationalId ?? this.nationalId,
      tinNumber: tinNumber ?? this.tinNumber,
      nssfNumber: nssfNumber ?? this.nssfNumber,
      pensionNumber: pensionNumber ?? this.pensionNumber,
      departmentId: departmentId ?? this.departmentId,
      roleId: roleId ?? this.roleId,
      employmentType: employmentType ?? this.employmentType,
      hireDate: hireDate ?? this.hireDate,
      status: status ?? this.status,
      userId: clearUserId ? null : (userId ?? this.userId),
      basicSalary: basicSalary ?? this.basicSalary,
      profilePhoto: profilePhoto ?? this.profilePhoto,
      emergencyContact: emergencyContact ?? this.emergencyContact,
      profile: profile ?? this.profile,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  static Employee fromBody(String schoolId, Map<String, dynamic> body, {Employee? existing}) {
    final profileBody = body['profile'];
    final mergedProfile = profileBody is Map
        ? (existing?.profile ?? const EmployeeProfile()).merge(Map<String, dynamic>.from(profileBody))
        : existing?.profile ?? EmployeeProfile.fromJson(null);

    return Employee(
      id: body['id'] as String? ?? existing?.id ?? 'emp-${DateTime.now().millisecondsSinceEpoch}',
      schoolId: schoolId,
      employeeNumber: body['employeeNumber'] as String? ?? existing?.employeeNumber ?? '',
      firstName: body['firstName'] as String? ?? existing?.firstName ?? '',
      middleName: body['middleName'] as String? ?? existing?.middleName,
      lastName: body['lastName'] as String? ?? existing?.lastName ?? '',
      gender: body['gender'] as String? ?? existing?.gender ?? '',
      dateOfBirth: body['dateOfBirth'] as String? ?? existing?.dateOfBirth ?? '',
      phone: body['phone'] as String? ?? existing?.phone ?? '',
      email: body['email'] as String? ?? existing?.email ?? '',
      address: body['address'] as String? ?? existing?.address ?? '',
      nationalId: body['nationalId'] as String? ?? existing?.nationalId ?? '',
      tinNumber: body['tinNumber'] as String? ?? existing?.tinNumber,
      nssfNumber: body['nssfNumber'] as String? ?? existing?.nssfNumber,
      pensionNumber: body['pensionNumber'] as String? ?? existing?.pensionNumber,
      departmentId: body['departmentId'] as String? ?? existing?.departmentId ?? '$schoolId-dept-admin',
      roleId: body['roleId'] as String? ?? existing?.roleId ?? '',
      employmentType: EmploymentType.fromRaw(body['employmentType'] as String? ?? existing?.employmentType.wire),
      hireDate: body['hireDate'] as String? ?? existing?.hireDate ?? '',
      status: EmployeeStatus.fromRaw(body['status'] as String? ?? existing?.status.wire),
      userId: body['userId'] as String? ?? existing?.userId,
      basicSalary: _asDouble(body['basicSalary']) ?? existing?.basicSalary,
      profilePhoto: body['profilePhoto'] as String? ?? existing?.profilePhoto,
      emergencyContact: body['emergencyContact'] as String? ?? existing?.emergencyContact,
      profile: mergedProfile,
      createdAt: existing?.createdAt ?? DateTime.now().toUtc().toIso8601String(),
      updatedAt: DateTime.now().toUtc().toIso8601String(),
    );
  }

  Map<String, dynamic> toJson({String? departmentName}) => {
        'id': id,
        'schoolId': schoolId,
        'employeeNumber': employeeNumber,
        'firstName': firstName,
        if (middleName != null) 'middleName': middleName,
        'lastName': lastName,
        'fullName': fullName,
        'gender': gender,
        'dateOfBirth': dateOfBirth,
        'phone': phone,
        'email': email,
        'address': address,
        'nationalId': nationalId,
        if (tinNumber != null) 'tinNumber': tinNumber,
        if (nssfNumber != null) 'nssfNumber': nssfNumber,
        if (pensionNumber != null) 'pensionNumber': pensionNumber,
        'departmentId': departmentId,
        if (departmentName != null) 'departmentName': departmentName,
        'roleId': roleId,
        'employmentType': employmentType.wire,
        'hireDate': hireDate,
        'status': status.wire,
        if (userId != null) 'userId': userId,
        if (basicSalary != null) 'basicSalary': basicSalary,
        if (profilePhoto != null) 'profilePhoto': profilePhoto,
        if (emergencyContact != null) 'emergencyContact': emergencyContact,
        'profile': profile.toJson(),
        if (createdAt != null) 'createdAt': createdAt,
        if (updatedAt != null) 'updatedAt': updatedAt,
      };
}

class StaffDocument {
  const StaffDocument({
    required this.id,
    required this.schoolId,
    required this.employeeId,
    required this.documentType,
    required this.fileName,
    required this.fileUrl,
    required this.version,
    required this.uploadedAt,
    this.mimeType,
    this.fileContent,
  });

  final String id;
  final String schoolId;
  final String employeeId;
  final String documentType;
  final String fileName;
  final String fileUrl;
  final int version;
  final String uploadedAt;
  final String? mimeType;
  final String? fileContent;

  Map<String, dynamic> toJson() => {
        'id': id,
        'schoolId': schoolId,
        'employeeId': employeeId,
        'documentType': documentType,
        'fileName': fileName,
        'fileUrl': fileUrl,
        'version': version,
        'uploadedAt': uploadedAt,
        if (mimeType != null) 'mimeType': mimeType,
        if (fileContent != null) 'fileContent': fileContent,
      };
}

class StaffAttendanceRecord {
  const StaffAttendanceRecord({
    required this.id,
    required this.schoolId,
    required this.employeeId,
    required this.date,
    this.checkIn,
    this.checkOut,
    required this.status,
    this.source,
  });

  final String id;
  final String schoolId;
  final String employeeId;
  final String date;
  final String? checkIn;
  final String? checkOut;
  final String status;
  final String? source;

  Map<String, dynamic> toJson() => {
        'id': id,
        'schoolId': schoolId,
        'employeeId': employeeId,
        'date': date,
        if (checkIn != null) 'checkIn': checkIn,
        if (checkOut != null) 'checkOut': checkOut,
        'status': status,
        if (source != null) 'source': source,
      };
}

class StaffLeaveRequest {
  const StaffLeaveRequest({
    required this.id,
    required this.schoolId,
    required this.employeeId,
    required this.leaveType,
    required this.startDate,
    required this.endDate,
    required this.days,
    required this.reason,
    required this.status,
    required this.currentStage,
    this.workflowRequestId,
  });

  final String id;
  final String schoolId;
  final String employeeId;
  final StaffLeaveType leaveType;
  final String startDate;
  final String endDate;
  final int days;
  final String reason;
  final String status;
  final String currentStage;
  final String? workflowRequestId;

  Map<String, dynamic> toJson() => {
        'id': id,
        'schoolId': schoolId,
        'employeeId': employeeId,
        'leaveType': leaveType.wire,
        'startDate': startDate,
        'endDate': endDate,
        'days': days,
        'reason': reason,
        'status': status,
        'currentStage': currentStage,
        if (workflowRequestId != null) 'workflowRequestId': workflowRequestId,
      };
}

class StaffLoan {
  const StaffLoan({
    required this.id,
    required this.schoolId,
    required this.employeeId,
    required this.loanType,
    required this.amount,
    required this.balance,
    required this.monthlyDeduction,
    required this.startDate,
    required this.status,
  });

  final String id;
  final String schoolId;
  final String employeeId;
  final String loanType;
  final double amount;
  final double balance;
  final double monthlyDeduction;
  final String startDate;
  final String status;

  Map<String, dynamic> toJson() => {
        'id': id,
        'schoolId': schoolId,
        'employeeId': employeeId,
        'loanType': loanType,
        'amount': amount,
        'balance': balance,
        'monthlyDeduction': monthlyDeduction,
        'startDate': startDate,
        'status': status,
      };
}

class PayrollRun {
  const PayrollRun({
    required this.id,
    required this.schoolId,
    required this.periodLabel,
    required this.periodStart,
    required this.periodEnd,
    required this.status,
    required this.totalGross,
    required this.totalNet,
    required this.employeeCount,
    this.processedAt,
    this.createdAt,
  });

  final String id;
  final String schoolId;
  final String periodLabel;
  final String periodStart;
  final String periodEnd;
  final String status;
  final double totalGross;
  final double totalNet;
  final int employeeCount;
  final String? processedAt;
  final String? createdAt;

  Map<String, dynamic> toJson() => {
        'id': id,
        'schoolId': schoolId,
        'periodLabel': periodLabel,
        'periodStart': periodStart,
        'periodEnd': periodEnd,
        'status': status,
        'totalGross': totalGross,
        'totalNet': totalNet,
        'employeeCount': employeeCount,
        if (processedAt != null) 'processedAt': processedAt,
        if (createdAt != null) 'createdAt': createdAt,
      };
}

class Payslip {
  const Payslip({
    required this.id,
    required this.schoolId,
    required this.payrollRunId,
    required this.employeeId,
    required this.employeeName,
    required this.employeeNumber,
    required this.earnings,
    required this.deductions,
    required this.grossSalary,
    required this.netSalary,
    required this.periodLabel,
  });

  final String id;
  final String schoolId;
  final String payrollRunId;
  final String employeeId;
  final String employeeName;
  final String employeeNumber;
  final Map<String, double> earnings;
  final Map<String, double> deductions;
  final double grossSalary;
  final double netSalary;
  final String periodLabel;

  Map<String, dynamic> toJson() => {
        'id': id,
        'schoolId': schoolId,
        'payrollRunId': payrollRunId,
        'employeeId': employeeId,
        'employeeName': employeeName,
        'employeeNumber': employeeNumber,
        'earnings': earnings,
        'deductions': deductions,
        'grossSalary': grossSalary,
        'netSalary': netSalary,
        'periodLabel': periodLabel,
      };
}

class PerformanceReview {
  const PerformanceReview({
    required this.id,
    required this.schoolId,
    required this.employeeId,
    required this.reviewPeriod,
    required this.overallRating,
    required this.comments,
    required this.reviewerId,
    required this.status,
    this.metrics,
  });

  final String id;
  final String schoolId;
  final String employeeId;
  final String reviewPeriod;
  final double overallRating;
  final String comments;
  final String reviewerId;
  final String status;
  final Map<String, dynamic>? metrics;

  Map<String, dynamic> toJson() => {
        'id': id,
        'schoolId': schoolId,
        'employeeId': employeeId,
        'reviewPeriod': reviewPeriod,
        'overallRating': overallRating,
        'comments': comments,
        'reviewerId': reviewerId,
        'status': status,
        if (metrics != null) 'metrics': metrics,
      };
}

class DisciplinaryRecord {
  const DisciplinaryRecord({
    required this.id,
    required this.schoolId,
    required this.employeeId,
    required this.actionType,
    required this.description,
    required this.date,
    required this.status,
  });

  final String id;
  final String schoolId;
  final String employeeId;
  final String actionType;
  final String description;
  final String date;
  final String status;

  Map<String, dynamic> toJson() => {
        'id': id,
        'schoolId': schoolId,
        'employeeId': employeeId,
        'actionType': actionType,
        'description': description,
        'date': date,
        'status': status,
      };
}

class PromotionTransfer {
  const PromotionTransfer({
    required this.id,
    required this.schoolId,
    required this.employeeId,
    required this.changeType,
    required this.fromRole,
    required this.toRole,
    required this.fromDepartment,
    required this.toDepartment,
    required this.effectiveDate,
    required this.reason,
  });

  final String id;
  final String schoolId;
  final String employeeId;
  final String changeType;
  final String fromRole;
  final String toRole;
  final String fromDepartment;
  final String toDepartment;
  final String effectiveDate;
  final String reason;

  Map<String, dynamic> toJson() => {
        'id': id,
        'schoolId': schoolId,
        'employeeId': employeeId,
        'changeType': changeType,
        'fromRole': fromRole,
        'toRole': toRole,
        'fromDepartment': fromDepartment,
        'toDepartment': toDepartment,
        'effectiveDate': effectiveDate,
        'reason': reason,
      };
}

class TrainingRecord {
  const TrainingRecord({
    required this.id,
    required this.schoolId,
    required this.employeeId,
    required this.title,
    required this.trainingType,
    required this.startDate,
    required this.endDate,
    required this.status,
  });

  final String id;
  final String schoolId;
  final String employeeId;
  final String title;
  final String trainingType;
  final String startDate;
  final String endDate;
  final String status;

  Map<String, dynamic> toJson() => {
        'id': id,
        'schoolId': schoolId,
        'employeeId': employeeId,
        'title': title,
        'trainingType': trainingType,
        'startDate': startDate,
        'endDate': endDate,
        'status': status,
      };
}

class LeaveBalance {
  const LeaveBalance({
    required this.employeeId,
    required this.leaveType,
    required this.entitled,
    required this.used,
    required this.remaining,
  });

  final String employeeId;
  final String leaveType;
  final num entitled;
  final num used;
  final num remaining;

  Map<String, dynamic> toJson() => {
        'employeeId': employeeId,
        'leaveType': leaveType,
        'entitled': entitled,
        'used': used,
        'remaining': remaining,
      };
}

double? _asDouble(Object? value) {
  if (value == null) return null;
  if (value is num) return value.toDouble();
  return double.tryParse(value.toString());
}
