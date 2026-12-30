/// Full student admission payload sent to POST /api/v1/students.
class StudentRegistration {
  const StudentRegistration({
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
  });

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

  Map<String, dynamic> toJson() => {
        'admissionNo': admissionNo,
        if (bankControlNumber != null && bankControlNumber!.isNotEmpty) 'bankControlNumber': bankControlNumber,
        'firstName': firstName,
        if (middleName != null && middleName!.isNotEmpty) 'middleName': middleName,
        'lastName': lastName,
        'gender': gender,
        if (dateOfBirth != null) 'dateOfBirth': dateOfBirth,
        if (nationality != null) 'nationality': nationality,
        if (nidaNumber != null) 'nidaNumber': nidaNumber,
        if (birthCertificateNo != null) 'birthCertificateNo': birthCertificateNo,
        if (bloodGroup != null) 'bloodGroup': bloodGroup,
        if (phone != null) 'phone': phone,
        if (email != null) 'email': email,
        if (address != null) 'address': address,
        if (region != null) 'region': region,
        if (district != null) 'district': district,
        if (ward != null) 'ward': ward,
        if (passportPhotoFileName != null) 'passportPhotoFileName': passportPhotoFileName,
        if (birthCertificateFileName != null) 'birthCertificateFileName': birthCertificateFileName,
        if (admissionDate != null) 'admissionDate': admissionDate,
        'className': className,
        'streamName': streamName,
        'academicYear': academicYear,
        if (previousSchool != null) 'previousSchool': previousSchool,
        if (previousSchoolHeadmasterPhone != null) 'previousSchoolHeadmasterPhone': previousSchoolHeadmasterPhone,
        if (transferStatus != null) 'transferStatus': transferStatus,
        if (transferLetterFileName != null) 'transferLetterFileName': transferLetterFileName,
        if (religion != null) 'religion': religion,
        'studentType': studentType,
        if (fatherFirstName != null) 'fatherFirstName': fatherFirstName,
        if (fatherMiddleName != null) 'fatherMiddleName': fatherMiddleName,
        if (fatherLastName != null) 'fatherLastName': fatherLastName,
        if (motherFirstName != null) 'motherFirstName': motherFirstName,
        if (motherMiddleName != null) 'motherMiddleName': motherMiddleName,
        if (motherLastName != null) 'motherLastName': motherLastName,
        if (fatherOccupation != null) 'fatherOccupation': fatherOccupation,
        if (motherOccupation != null) 'motherOccupation': motherOccupation,
        'fatherLivingStatus': fatherLivingStatus,
        'motherLivingStatus': motherLivingStatus,
        if (fatherNida != null) 'fatherNida': fatherNida,
        if (motherNida != null) 'motherNida': motherNida,
        if (fatherPhone != null) 'fatherPhone': fatherPhone,
        if (motherPhone != null) 'motherPhone': motherPhone,
        if (fatherEmail != null) 'fatherEmail': fatherEmail,
        if (motherEmail != null) 'motherEmail': motherEmail,
        if (fatherPassportFileName != null) 'fatherPassportFileName': fatherPassportFileName,
        if (motherPassportFileName != null) 'motherPassportFileName': motherPassportFileName,
        if (guardianFirstName != null) 'guardianFirstName': guardianFirstName,
        if (guardianMiddleName != null) 'guardianMiddleName': guardianMiddleName,
        if (guardianLastName != null) 'guardianLastName': guardianLastName,
        if (guardianPhone != null) 'guardianPhone': guardianPhone,
        if (guardianEmail != null) 'guardianEmail': guardianEmail,
        if (guardianNida != null) 'guardianNida': guardianNida,
        if (guardianRelation != null) 'guardianRelation': guardianRelation,
        if (guardianPassportFileName != null) 'guardianPassportFileName': guardianPassportFileName,
        if (primaryContact != null) 'primaryContact': primaryContact,
        if (emergencyContactName != null) 'emergencyContactName': emergencyContactName,
        if (emergencyContactPhone != null) 'emergencyContactPhone': emergencyContactPhone,
        if (emergencyContactRelation != null) 'emergencyContactRelation': emergencyContactRelation,
        if (healthNotes != null) 'healthNotes': healthNotes,
        if (medicalDocumentFileName != null) 'medicalDocumentFileName': medicalDocumentFileName,
        if (clinicCardFileName != null) 'clinicCardFileName': clinicCardFileName,
        'transportRequired': transportRequired,
        if (route != null) 'route': route,
        if (pickupPoint != null) 'pickupPoint': pickupPoint,
        'studentStatus': studentStatus,
      };

  factory StudentRegistration.fromJson(Map<String, dynamic> json) {
    return StudentRegistration(
      admissionNo: json['admissionNo'] as String? ?? '',
      bankControlNumber: (json['bankControlNumber'] ?? json['controlNumber'])?.toString(),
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
    );
  }
}

/// Shared pick-list values for admission forms.
abstract final class AdmissionOptions {
  static const genders = ['MALE', 'FEMALE'];
  static const genderLabels = {'MALE': 'Male', 'FEMALE': 'Female'};
  static const studentTypes = ['DAY_SCHOLAR', 'BOARDING'];
  static const studentTypeLabels = {'DAY_SCHOLAR': 'Day scholar', 'BOARDING': 'Boarding'};
  static const transferStatuses = ['NOT_APPLICABLE', 'PENDING', 'APPROVED', 'REJECTED'];
  static const transferStatusLabels = {
    'NOT_APPLICABLE': 'New admission (not a transfer)',
    'PENDING': 'Transfer — pending verification',
    'APPROVED': 'Transfer — approved',
    'REJECTED': 'Transfer — rejected',
  };
  static const studentStatuses = ['PENDING_APPROVAL', 'ACTIVE', 'GRADUATED', 'SUSPENDED', 'TRANSFERRED', 'DECEASED'];
  static const studentStatusLabels = {
    'PENDING_APPROVAL': 'Pending approval',
    'ACTIVE': 'Active',
    'GRADUATED': 'Graduated',
    'SUSPENDED': 'Suspended',
    'TRANSFERRED': 'Transferred',
    'DECEASED': 'Deceased',
  };
  static const parentLivingStatuses = ['ALIVE', 'DECEASED'];
  static const parentLivingStatusLabels = {
    'ALIVE': 'Alive',
    'DECEASED': 'Deceased',
  };
  static const primaryContacts = ['FATHER', 'MOTHER', 'GUARDIAN'];
  static const primaryContactLabels = {
    'FATHER': 'Father',
    'MOTHER': 'Mother',
    'GUARDIAN': 'Guardian',
  };
  static const bloodGroups = ['A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-', 'UNKNOWN'];
  static const lowerClasses = [
    'Baby Class',
    'Middle Class',
    'Pre-Unit',
    'Standard I',
    'Standard II',
    'Standard III',
    'Standard IV',
    'Standard V',
    'Standard VI',
    'Standard VII',
  ];
  static const secondaryClasses = ['Form 1', 'Form 2', 'Form 3', 'Form 4', 'Form 5', 'Form 6'];
  static const classes = secondaryClasses;
  static const streams = ['A', 'B', 'C', 'D'];
  static const religions = [
    'Christianity',
    'Islam',
    'Hinduism',
    'Traditional',
    'Other',
  ];
  static const routes = ['Route 1 — City centre', 'Route 2 — Mikocheni', 'Route 3 — Kinondoni', 'Route 4 — Ubungo'];
  static const tanzaniaRegions = [
    'Arusha',
    'Dar es Salaam',
    'Dodoma',
    'Geita',
    'Iringa',
    'Kagera',
    'Katavi',
    'Kigoma',
    'Kilimanjaro',
    'Lindi',
    'Manyara',
    'Mara',
    'Mbeya',
    'Morogoro',
    'Mtwara',
    'Mwanza',
    'Njombe',
    'Pemba North',
    'Pemba South',
    'Pwani',
    'Rukwa',
    'Ruvuma',
    'Shinyanga',
    'Simiyu',
    'Singida',
    'Songwe',
    'Tabora',
    'Tanga',
    'Zanzibar North',
    'Zanzibar South',
    'Zanzibar Urban/West',
  ];
}
