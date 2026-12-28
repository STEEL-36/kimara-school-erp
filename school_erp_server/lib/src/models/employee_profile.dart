import 'package:school_erp_server/src/models/leave_balance_utils.dart';

/// Extended employee profile stored as JSON on the employee record.
class EmployeeProfile {
  const EmployeeProfile({
    this.nationality,
    this.maritalStatus,
    this.voterIdNumber,
    this.drivingLicenseNumber,
    this.passportNumber,
    this.passportPhotoUrl,
    this.altPhone,
    this.region,
    this.district,
    this.ward,
    this.emergencyContactName,
    this.emergencyContactPhone,
    this.emergencyContactRelationship,
    this.staffType,
    this.designation,
    this.probationStartDate,
    this.probationEndDate,
    this.contractEndDate,
    this.username,
    this.systemRole,
    this.additionalRoles = const [],
    this.extraModuleAccess = const [],
    this.accountStatus,
    this.lastLogin,
    this.academicInfo = const {},
    this.qualifications = const [],
    this.payrollInfo = const {},
    this.leaveBalances = const {},
    this.attendanceInfo = const {},
    this.medicalInfo = const {},
    this.performanceSummary = const {},
    this.assignedAssets = const [],
    this.transportInfo = const {},
    this.securityInfo = const {},
  });

  final String? nationality;
  final String? maritalStatus;
  final String? voterIdNumber;
  final String? drivingLicenseNumber;
  final String? passportNumber;
  final String? passportPhotoUrl;
  final String? altPhone;
  final String? region;
  final String? district;
  final String? ward;
  final String? emergencyContactName;
  final String? emergencyContactPhone;
  final String? emergencyContactRelationship;
  final String? staffType;
  final String? designation;
  final String? probationStartDate;
  final String? probationEndDate;
  final String? contractEndDate;
  final String? username;
  final String? systemRole;
  final List<String> additionalRoles;
  final List<String> extraModuleAccess;
  final String? accountStatus;
  final String? lastLogin;
  final Map<String, dynamic> academicInfo;
  final List<Map<String, dynamic>> qualifications;
  final Map<String, dynamic> payrollInfo;
  final Map<String, dynamic> leaveBalances;
  final Map<String, dynamic> attendanceInfo;
  final Map<String, dynamic> medicalInfo;
  final Map<String, dynamic> performanceSummary;
  final List<Map<String, dynamic>> assignedAssets;
  final Map<String, dynamic> transportInfo;
  final Map<String, dynamic> securityInfo;

  Map<String, dynamic> toJson() => {
        if (nationality != null) 'nationality': nationality,
        if (maritalStatus != null) 'maritalStatus': maritalStatus,
        if (voterIdNumber != null) 'voterIdNumber': voterIdNumber,
        if (drivingLicenseNumber != null) 'drivingLicenseNumber': drivingLicenseNumber,
        if (passportNumber != null) 'passportNumber': passportNumber,
        if (passportPhotoUrl != null) 'passportPhotoUrl': passportPhotoUrl,
        if (altPhone != null) 'altPhone': altPhone,
        if (region != null) 'region': region,
        if (district != null) 'district': district,
        if (ward != null) 'ward': ward,
        if (emergencyContactName != null) 'emergencyContactName': emergencyContactName,
        if (emergencyContactPhone != null) 'emergencyContactPhone': emergencyContactPhone,
        if (emergencyContactRelationship != null) 'emergencyContactRelationship': emergencyContactRelationship,
        if (staffType != null) 'staffType': staffType,
        if (designation != null) 'designation': designation,
        if (probationStartDate != null) 'probationStartDate': probationStartDate,
        if (probationEndDate != null) 'probationEndDate': probationEndDate,
        if (contractEndDate != null) 'contractEndDate': contractEndDate,
        if (username != null) 'username': username,
        if (systemRole != null) 'systemRole': systemRole,
        if (additionalRoles.isNotEmpty) 'additionalRoles': additionalRoles,
        if (extraModuleAccess.isNotEmpty) 'extraModuleAccess': extraModuleAccess,
        if (accountStatus != null) 'accountStatus': accountStatus,
        if (lastLogin != null) 'lastLogin': lastLogin,
        if (academicInfo.isNotEmpty) 'academicInfo': academicInfo,
        if (qualifications.isNotEmpty) 'qualifications': qualifications,
        if (payrollInfo.isNotEmpty) 'payrollInfo': payrollInfo,
        if (leaveBalances.isNotEmpty) 'leaveBalances': normalizeLeaveBalancesStorage(leaveBalances),
        if (attendanceInfo.isNotEmpty) 'attendanceInfo': attendanceInfo,
        if (medicalInfo.isNotEmpty) 'medicalInfo': medicalInfo,
        if (performanceSummary.isNotEmpty) 'performanceSummary': performanceSummary,
        if (assignedAssets.isNotEmpty) 'assignedAssets': assignedAssets,
        if (transportInfo.isNotEmpty) 'transportInfo': transportInfo,
        if (securityInfo.isNotEmpty) 'securityInfo': securityInfo,
      };

  factory EmployeeProfile.fromJson(Map<String, dynamic>? json) {
    if (json == null || json.isEmpty) return const EmployeeProfile();
    return EmployeeProfile(
      nationality: json['nationality'] as String?,
      maritalStatus: json['maritalStatus'] as String?,
      voterIdNumber: json['voterIdNumber'] as String?,
      drivingLicenseNumber: json['drivingLicenseNumber'] as String?,
      passportNumber: json['passportNumber'] as String?,
      passportPhotoUrl: json['passportPhotoUrl'] as String?,
      altPhone: json['altPhone'] as String?,
      region: json['region'] as String?,
      district: json['district'] as String?,
      ward: json['ward'] as String?,
      emergencyContactName: json['emergencyContactName'] as String?,
      emergencyContactPhone: json['emergencyContactPhone'] as String?,
      emergencyContactRelationship: json['emergencyContactRelationship'] as String?,
      staffType: json['staffType'] as String?,
      designation: json['designation'] as String?,
      probationStartDate: json['probationStartDate'] as String?,
      probationEndDate: json['probationEndDate'] as String?,
      contractEndDate: json['contractEndDate'] as String?,
      username: json['username'] as String?,
      systemRole: json['systemRole'] as String?,
      additionalRoles: (json['additionalRoles'] as List? ?? []).map((e) => e.toString()).toList(),
      extraModuleAccess: (json['extraModuleAccess'] as List? ?? []).map((e) => e.toString()).toList(),
      accountStatus: json['accountStatus'] as String?,
      lastLogin: json['lastLogin'] as String?,
      academicInfo: Map<String, dynamic>.from(json['academicInfo'] as Map? ?? {}),
      qualifications: (json['qualifications'] as List? ?? [])
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList(),
      payrollInfo: Map<String, dynamic>.from(json['payrollInfo'] as Map? ?? {}),
      leaveBalances: normalizeLeaveBalancesStorage(json['leaveBalances']),
      attendanceInfo: Map<String, dynamic>.from(json['attendanceInfo'] as Map? ?? {}),
      medicalInfo: Map<String, dynamic>.from(json['medicalInfo'] as Map? ?? {}),
      performanceSummary: Map<String, dynamic>.from(json['performanceSummary'] as Map? ?? {}),
      assignedAssets: (json['assignedAssets'] as List? ?? [])
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList(),
      transportInfo: Map<String, dynamic>.from(json['transportInfo'] as Map? ?? {}),
      securityInfo: Map<String, dynamic>.from(json['securityInfo'] as Map? ?? {}),
    );
  }

  EmployeeProfile merge(Map<String, dynamic> body) {
    final profile = body['profile'] is Map ? Map<String, dynamic>.from(body['profile'] as Map) : body;
    return EmployeeProfile(
      nationality: profile['nationality'] as String? ?? nationality,
      maritalStatus: profile['maritalStatus'] as String? ?? maritalStatus,
      voterIdNumber: profile['voterIdNumber'] as String? ?? voterIdNumber,
      drivingLicenseNumber: profile['drivingLicenseNumber'] as String? ?? drivingLicenseNumber,
      passportNumber: profile['passportNumber'] as String? ?? passportNumber,
      passportPhotoUrl: profile['passportPhotoUrl'] as String? ?? passportPhotoUrl,
      altPhone: profile['altPhone'] as String? ?? altPhone,
      region: profile['region'] as String? ?? region,
      district: profile['district'] as String? ?? district,
      ward: profile['ward'] as String? ?? ward,
      emergencyContactName: profile['emergencyContactName'] as String? ?? emergencyContactName,
      emergencyContactPhone: profile['emergencyContactPhone'] as String? ?? emergencyContactPhone,
      emergencyContactRelationship:
          profile['emergencyContactRelationship'] as String? ?? emergencyContactRelationship,
      staffType: profile['staffType'] as String? ?? staffType,
      designation: profile['designation'] as String? ?? designation,
      probationStartDate: profile['probationStartDate'] as String? ?? probationStartDate,
      probationEndDate: profile['probationEndDate'] as String? ?? probationEndDate,
      contractEndDate: profile['contractEndDate'] as String? ?? contractEndDate,
      username: profile['username'] as String? ?? username,
      systemRole: profile['systemRole'] as String? ?? systemRole,
      additionalRoles: profile['additionalRoles'] is List
          ? (profile['additionalRoles'] as List).map((e) => e.toString()).toList()
          : additionalRoles,
      extraModuleAccess: profile['extraModuleAccess'] is List
          ? (profile['extraModuleAccess'] as List).map((e) => e.toString()).toList()
          : extraModuleAccess,
      accountStatus: profile['accountStatus'] as String? ?? accountStatus,
      lastLogin: profile['lastLogin'] as String? ?? lastLogin,
      academicInfo: profile['academicInfo'] is Map
          ? Map<String, dynamic>.from(profile['academicInfo'] as Map)
          : academicInfo,
      qualifications: profile['qualifications'] is List
          ? (profile['qualifications'] as List).map((e) => Map<String, dynamic>.from(e as Map)).toList()
          : qualifications,
      payrollInfo: profile['payrollInfo'] is Map
          ? Map<String, dynamic>.from(profile['payrollInfo'] as Map)
          : payrollInfo,
      leaveBalances: profile['leaveBalances'] != null
          ? normalizeLeaveBalancesStorage(profile['leaveBalances'])
          : leaveBalances,
      attendanceInfo: profile['attendanceInfo'] is Map
          ? Map<String, dynamic>.from(profile['attendanceInfo'] as Map)
          : attendanceInfo,
      medicalInfo: profile['medicalInfo'] is Map
          ? Map<String, dynamic>.from(profile['medicalInfo'] as Map)
          : medicalInfo,
      performanceSummary: profile['performanceSummary'] is Map
          ? Map<String, dynamic>.from(profile['performanceSummary'] as Map)
          : performanceSummary,
      assignedAssets: profile['assignedAssets'] is List
          ? (profile['assignedAssets'] as List).map((e) => Map<String, dynamic>.from(e as Map)).toList()
          : assignedAssets,
      transportInfo: profile['transportInfo'] is Map
          ? Map<String, dynamic>.from(profile['transportInfo'] as Map)
          : transportInfo,
      securityInfo: profile['securityInfo'] is Map
          ? Map<String, dynamic>.from(profile['securityInfo'] as Map)
          : securityInfo,
    );
  }
}

/// Common school staff designations / system roles.
const staffDesignations = [
  'Headmaster',
  'Academic Master',
  'Class Teacher',
  'Subject Teacher',
  'Accountant',
  'School Doctor',
  'Nurse',
  'Secretary',
  'Head Driver',
  'Driver',
  'Head Security',
  'Security Guard',
  'Head Chef',
  'Matron',
  'Patron',
  'HR Officer',
  'ICT Officer',
  'Librarian',
];
