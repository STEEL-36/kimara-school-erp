import 'package:school_erp_server/src/models/student_summary.dart';

/// Full student admission payload (Tanzania SIS registration).
class StudentRegistration {
  StudentRegistration({
    required this.id,
    this.schoolId = 'sch-1',
    this.academicUnit = 'LOWER',
    this.division = 'PRIMARY',
    this.boardingStatus = 'DAY',
    required this.admissionNo,
    this.bankControlNumber,
    required this.firstName,
    this.middleName,
    required this.lastName,
    required this.gender,
    this.dateOfBirth,
    this.nationality,
    this.nidaNumber,
    this.birthCertificateNo,
    this.bloodGroup,
    this.phone,
    this.email,
    this.address,
    this.region,
    this.district,
    this.ward,
    this.villageStreet,
    this.passportPhotoFileName,
    this.birthCertificateFileName,
    this.admissionDate,
    required this.className,
    required this.streamName,
    required this.academicYear,
    this.previousSchool,
    this.previousSchoolHeadmasterPhone,
    this.transferStatus,
    this.transferLetterFileName,
    this.religion,
    required this.studentType,
    this.fatherFirstName,
    this.fatherMiddleName,
    this.fatherLastName,
    this.motherFirstName,
    this.motherMiddleName,
    this.motherLastName,
    this.fatherOccupation,
    this.motherOccupation,
    this.fatherLivingStatus = 'ALIVE',
    this.motherLivingStatus = 'ALIVE',
    this.fatherNida,
    this.motherNida,
    this.fatherPhone,
    this.motherPhone,
    this.fatherEmail,
    this.motherEmail,
    this.fatherPassportFileName,
    this.motherPassportFileName,
    this.guardianFirstName,
    this.guardianMiddleName,
    this.guardianLastName,
    this.guardianPhone,
    this.guardianEmail,
    this.guardianNida,
    this.guardianRelation,
    this.guardianPassportFileName,
    this.primaryContact,
    this.emergencyContactName,
    this.emergencyContactPhone,
    this.emergencyContactRelation,
    this.healthNotes,
    this.medicalDocumentFileName,
    this.clinicCardFileName,
    this.transportRequired = false,
    this.route,
    this.pickupPoint,
    required this.studentStatus,
    this.academicApprovalStatus = 'PENDING',
    this.academicApprovedBy,
    this.academicApprovedAt,
    this.transportApprovalStatus = 'NOT_APPLICABLE',
    this.assignedTransportRoute,
    this.assignedTransportVehicle,
    this.assignedTransportDriver,
    this.assignedTransportPickupPoint,
    this.transportApprovedBy,
    this.transportApprovedAt,
    this.boardingApprovalStatus = 'NOT_APPLICABLE',
    this.assignedDormitory,
    this.assignedMatron,
    this.assignedRoom,
    this.assignedBed,
    this.boardingApprovedBy,
    this.boardingApprovedAt,
    this.financeApprovalStatus = 'PENDING',
    this.financeApprovedBy,
    this.financeApprovedAt,
    this.assignedFeeCharges = const [],
  });

  final String id;
  final String schoolId;
  final String academicUnit;
  final String division;
  final String boardingStatus;
  final String admissionNo;
  final String? bankControlNumber;
  final String firstName;
  final String? middleName;
  final String lastName;
  final String gender;
  final String? dateOfBirth;
  final String? nationality;
  final String? nidaNumber;
  final String? birthCertificateNo;
  final String? bloodGroup;
  final String? phone;
  final String? email;
  final String? address;
  final String? region;
  final String? district;
  final String? ward;
  final String? villageStreet;
  final String? passportPhotoFileName;
  final String? birthCertificateFileName;
  final String? admissionDate;
  final String className;
  final String streamName;
  final String academicYear;
  final String? previousSchool;
  final String? previousSchoolHeadmasterPhone;
  final String? transferStatus;
  final String? transferLetterFileName;
  final String? religion;
  final String studentType;
  final String? fatherFirstName;
  final String? fatherMiddleName;
  final String? fatherLastName;
  final String? motherFirstName;
  final String? motherMiddleName;
  final String? motherLastName;
  final String? fatherOccupation;
  final String? motherOccupation;
  final String fatherLivingStatus;
  final String motherLivingStatus;
  final String? fatherNida;
  final String? motherNida;
  final String? fatherPhone;
  final String? motherPhone;
  final String? fatherEmail;
  final String? motherEmail;
  final String? fatherPassportFileName;
  final String? motherPassportFileName;
  final String? guardianFirstName;
  final String? guardianMiddleName;
  final String? guardianLastName;
  final String? guardianPhone;
  final String? guardianEmail;
  final String? guardianNida;
  final String? guardianRelation;
  final String? guardianPassportFileName;
  final String? primaryContact;
  final String? emergencyContactName;
  final String? emergencyContactPhone;
  final String? emergencyContactRelation;
  final String? healthNotes;
  final String? medicalDocumentFileName;
  final String? clinicCardFileName;
  final bool transportRequired;
  final String? route;
  final String? pickupPoint;
  final String studentStatus;
  final String academicApprovalStatus;
  final String? academicApprovedBy;
  final String? academicApprovedAt;
  final String transportApprovalStatus;
  final String? assignedTransportRoute;
  final String? assignedTransportVehicle;
  final String? assignedTransportDriver;
  final String? assignedTransportPickupPoint;
  final String? transportApprovedBy;
  final String? transportApprovedAt;
  final String boardingApprovalStatus;
  final String? assignedDormitory;
  final String? assignedMatron;
  final String? assignedRoom;
  final String? assignedBed;
  final String? boardingApprovedBy;
  final String? boardingApprovedAt;
  final String financeApprovalStatus;
  final String? financeApprovedBy;
  final String? financeApprovedAt;
  final List<Map<String, dynamic>> assignedFeeCharges;

  bool get departmentsReadyForFinance =>
      academicApprovalStatus == 'ACCEPTED' &&
      transportApprovalStatus != 'PENDING' &&
      boardingApprovalStatus != 'PENDING' &&
      boardingApprovalStatus != 'DORMITORY_ASSIGNED';

  String get fullName =>
      [firstName, if (middleName != null && middleName!.isNotEmpty) middleName, lastName]
          .whereType<String>()
          .join(' ')
          .trim();

  StudentSummary toSummary() => StudentSummary(
        id: id,
        admissionNo: admissionNo,
        bankControlNumber: bankControlNumber,
        fullName: fullName,
        studentType: studentType,
        className: className,
        streamName: streamName,
        studentStatus: studentStatus,
        academicApprovalStatus: academicApprovalStatus,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'schoolId': schoolId,
        'academicUnit': academicUnit,
        'division': division,
        'boardingStatus': boardingStatus,
        'admissionNo': admissionNo,
        'bankControlNumber': bankControlNumber,
        'firstName': firstName,
        'middleName': middleName,
        'lastName': lastName,
        'fullName': fullName,
        'gender': gender,
        'dateOfBirth': dateOfBirth,
        'nationality': nationality,
        'nidaNumber': nidaNumber,
        'birthCertificateNo': birthCertificateNo,
        'bloodGroup': bloodGroup,
        'phone': phone,
        'email': email,
        'address': address,
        'region': region,
        'district': district,
        'ward': ward,
        'villageStreet': villageStreet,
        'passportPhotoFileName': passportPhotoFileName,
        'birthCertificateFileName': birthCertificateFileName,
        'admissionDate': admissionDate,
        'className': className,
        'streamName': streamName,
        'academicYear': academicYear,
        'previousSchool': previousSchool,
        'previousSchoolHeadmasterPhone': previousSchoolHeadmasterPhone,
        'transferStatus': transferStatus,
        'transferLetterFileName': transferLetterFileName,
        'religion': religion,
        'studentType': studentType,
        'fatherFirstName': fatherFirstName,
        'fatherMiddleName': fatherMiddleName,
        'fatherLastName': fatherLastName,
        'motherFirstName': motherFirstName,
        'motherMiddleName': motherMiddleName,
        'motherLastName': motherLastName,
        'fatherOccupation': fatherOccupation,
        'motherOccupation': motherOccupation,
        'fatherLivingStatus': fatherLivingStatus,
        'motherLivingStatus': motherLivingStatus,
        'fatherNida': fatherNida,
        'motherNida': motherNida,
        'fatherPhone': fatherPhone,
        'motherPhone': motherPhone,
        'fatherEmail': fatherEmail,
        'motherEmail': motherEmail,
        'fatherPassportFileName': fatherPassportFileName,
        'motherPassportFileName': motherPassportFileName,
        'guardianFirstName': guardianFirstName,
        'guardianMiddleName': guardianMiddleName,
        'guardianLastName': guardianLastName,
        'guardianPhone': guardianPhone,
        'guardianEmail': guardianEmail,
        'guardianNida': guardianNida,
        'guardianRelation': guardianRelation,
        'guardianPassportFileName': guardianPassportFileName,
        'primaryContact': primaryContact,
        'emergencyContactName': emergencyContactName,
        'emergencyContactPhone': emergencyContactPhone,
        'emergencyContactRelation': emergencyContactRelation,
        'healthNotes': healthNotes,
        'medicalDocumentFileName': medicalDocumentFileName,
        'clinicCardFileName': clinicCardFileName,
        'transportRequired': transportRequired,
        'route': route,
        'pickupPoint': pickupPoint,
        'studentStatus': studentStatus,
        'academicApprovalStatus': academicApprovalStatus,
        'academicApprovedBy': academicApprovedBy,
        'academicApprovedAt': academicApprovedAt,
        'transportApprovalStatus': transportApprovalStatus,
        'assignedTransportRoute': assignedTransportRoute,
        'assignedTransportVehicle': assignedTransportVehicle,
        'assignedTransportDriver': assignedTransportDriver,
        'assignedTransportPickupPoint': assignedTransportPickupPoint,
        'transportApprovedBy': transportApprovedBy,
        'transportApprovedAt': transportApprovedAt,
        'boardingApprovalStatus': boardingApprovalStatus,
        'assignedDormitory': assignedDormitory,
        'assignedMatron': assignedMatron,
        'assignedRoom': assignedRoom,
        'assignedBed': assignedBed,
        'boardingApprovedBy': boardingApprovedBy,
        'boardingApprovedAt': boardingApprovedAt,
        'financeApprovalStatus': financeApprovalStatus,
        'financeApprovedBy': financeApprovedBy,
        'financeApprovedAt': financeApprovedAt,
        'assignedFeeCharges': assignedFeeCharges,
      };

  factory StudentRegistration.fromJson(Map<String, dynamic> json) {
    return StudentRegistration(
      id: json['id'] as String? ?? '',
      schoolId: json['schoolId'] as String? ?? 'sch-1',
      academicUnit: json['academicUnit'] as String? ??
          (((json['division'] as String?) == 'SECONDARY') ? 'SECONDARY' : 'LOWER'),
      division: json['division'] as String? ?? 'PRIMARY',
      boardingStatus: json['boardingStatus'] as String? ??
          (((json['studentType'] as String?) == 'BOARDING') ? 'BOARDING' : 'DAY'),
      admissionNo: json['admissionNo'] as String? ?? '',
      bankControlNumber: (json['bankControlNumber'] ?? json['controlNumber'])?.toString().trim(),
      firstName: json['firstName'] as String? ?? '',
      middleName: json['middleName'] as String?,
      lastName: json['lastName'] as String? ?? '',
      gender: json['gender'] as String? ?? 'MALE',
      dateOfBirth: json['dateOfBirth'] as String?,
      nationality: json['nationality'] as String?,
      nidaNumber: json['nidaNumber'] as String?,
      birthCertificateNo: json['birthCertificateNo'] as String?,
      bloodGroup: json['bloodGroup'] as String?,
      phone: json['phone'] as String?,
      email: json['email'] as String?,
      address: json['address'] as String?,
      region: json['region'] as String?,
      district: json['district'] as String?,
      ward: json['ward'] as String?,
      villageStreet: json['villageStreet'] as String?,
      passportPhotoFileName: json['passportPhotoFileName'] as String?,
      birthCertificateFileName: json['birthCertificateFileName'] as String?,
      admissionDate: json['admissionDate'] as String?,
      className: json['className'] as String? ?? '',
      streamName: json['streamName'] as String? ?? '',
      academicYear: json['academicYear'] as String? ?? '',
      previousSchool: json['previousSchool'] as String?,
      previousSchoolHeadmasterPhone: json['previousSchoolHeadmasterPhone'] as String?,
      transferStatus: json['transferStatus'] as String?,
      transferLetterFileName: json['transferLetterFileName'] as String?,
      religion: json['religion'] as String?,
      studentType: json['studentType'] as String? ?? 'DAY_SCHOLAR',
      fatherFirstName: json['fatherFirstName'] as String?,
      fatherMiddleName: json['fatherMiddleName'] as String?,
      fatherLastName: json['fatherLastName'] as String?,
      motherFirstName: json['motherFirstName'] as String?,
      motherMiddleName: json['motherMiddleName'] as String?,
      motherLastName: json['motherLastName'] as String?,
      fatherOccupation: json['fatherOccupation'] as String?,
      motherOccupation: json['motherOccupation'] as String?,
      fatherLivingStatus: json['fatherLivingStatus'] as String? ?? 'ALIVE',
      motherLivingStatus: json['motherLivingStatus'] as String? ?? 'ALIVE',
      fatherNida: json['fatherNida'] as String?,
      motherNida: json['motherNida'] as String?,
      fatherPhone: json['fatherPhone'] as String?,
      motherPhone: json['motherPhone'] as String?,
      fatherEmail: json['fatherEmail'] as String?,
      motherEmail: json['motherEmail'] as String?,
      fatherPassportFileName: json['fatherPassportFileName'] as String?,
      motherPassportFileName: json['motherPassportFileName'] as String?,
      guardianFirstName: json['guardianFirstName'] as String?,
      guardianMiddleName: json['guardianMiddleName'] as String?,
      guardianLastName: json['guardianLastName'] as String?,
      guardianPhone: json['guardianPhone'] as String?,
      guardianEmail: json['guardianEmail'] as String?,
      guardianNida: json['guardianNida'] as String?,
      guardianRelation: json['guardianRelation'] as String?,
      guardianPassportFileName: json['guardianPassportFileName'] as String?,
      primaryContact: json['primaryContact'] as String?,
      emergencyContactName: json['emergencyContactName'] as String?,
      emergencyContactPhone: json['emergencyContactPhone'] as String?,
      emergencyContactRelation: json['emergencyContactRelation'] as String?,
      healthNotes: json['healthNotes'] as String?,
      medicalDocumentFileName: json['medicalDocumentFileName'] as String?,
      clinicCardFileName: json['clinicCardFileName'] as String?,
      transportRequired: json['transportRequired'] as bool? ?? false,
      route: json['route'] as String?,
      pickupPoint: json['pickupPoint'] as String?,
      studentStatus: json['studentStatus'] as String? ?? 'PENDING_APPROVAL',
      academicApprovalStatus: json['academicApprovalStatus'] as String? ?? 'PENDING',
      academicApprovedBy: json['academicApprovedBy'] as String?,
      academicApprovedAt: json['academicApprovedAt'] as String?,
      transportApprovalStatus: json['transportApprovalStatus'] as String? ?? 'NOT_APPLICABLE',
      assignedTransportRoute: json['assignedTransportRoute'] as String?,
      assignedTransportVehicle: json['assignedTransportVehicle'] as String?,
      assignedTransportDriver: json['assignedTransportDriver'] as String?,
      assignedTransportPickupPoint: json['assignedTransportPickupPoint'] as String?,
      transportApprovedBy: json['transportApprovedBy'] as String?,
      transportApprovedAt: json['transportApprovedAt'] as String?,
      boardingApprovalStatus: json['boardingApprovalStatus'] as String? ?? 'NOT_APPLICABLE',
      assignedDormitory: json['assignedDormitory'] as String?,
      assignedMatron: json['assignedMatron'] as String?,
      assignedRoom: json['assignedRoom'] as String?,
      assignedBed: json['assignedBed'] as String?,
      boardingApprovedBy: json['boardingApprovedBy'] as String?,
      boardingApprovedAt: json['boardingApprovedAt'] as String?,
      financeApprovalStatus: json['financeApprovalStatus'] as String? ?? 'PENDING',
      financeApprovedBy: json['financeApprovedBy'] as String?,
      financeApprovedAt: json['financeApprovedAt'] as String?,
      assignedFeeCharges: (json['assignedFeeCharges'] as List<dynamic>? ?? [])
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList(),
    );
  }
}
