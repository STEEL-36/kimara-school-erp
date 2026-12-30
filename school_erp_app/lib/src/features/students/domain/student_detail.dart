/// Full student record from GET /api/v1/students/:id
class StudentDetail {
  const StudentDetail({
    required this.id,
    required this.admissionNo,
    this.bankControlNumber,
    required this.fullName,
    required this.firstName,
    this.middleName,
    required this.lastName,
    required this.studentType,
    required this.className,
    required this.streamName,
    required this.academicYear,
    required this.studentStatus,
    required this.academicApprovalStatus,
    required this.transportApprovalStatus,
    required this.transportRequired,
    this.route,
    this.pickupPoint,
    required this.boardingApprovalStatus,
    required this.financeApprovalStatus,
    this.assignedTransportRoute,
    this.assignedTransportVehicle,
    this.assignedTransportDriver,
    this.assignedTransportPickupPoint,
    this.assignedDormitory,
    this.assignedRoom,
    this.assignedBed,
    this.fatherPhone,
    this.guardianPhone,
    this.assignedFeeCharges = const [],
    this.passportPhotoFileName,
    this.passportPhotoDocumentId,
    this.documents = const [],
    this.gender,
    this.dateOfBirth,
    this.healthNotes,
  });

  final String id;
  final String admissionNo;
  final String? bankControlNumber;
  final String fullName;
  final String firstName;
  final String? middleName;
  final String lastName;
  final String studentType;
  final String className;
  final String streamName;
  final String academicYear;
  final String studentStatus;
  final String academicApprovalStatus;
  final String transportApprovalStatus;
  final bool transportRequired;
  final String? route;
  final String? pickupPoint;
  final String boardingApprovalStatus;
  final String financeApprovalStatus;
  final String? assignedTransportRoute;
  final String? assignedTransportVehicle;
  final String? assignedTransportDriver;
  final String? assignedTransportPickupPoint;
  final String? assignedDormitory;
  final String? assignedRoom;
  final String? assignedBed;
  final String? fatherPhone;
  final String? guardianPhone;
  final List<Map<String, dynamic>> assignedFeeCharges;
  final String? passportPhotoFileName;
  final String? passportPhotoDocumentId;
  final List<Map<String, dynamic>> documents;
  final String? gender;
  final String? dateOfBirth;
  final String? healthNotes;

  factory StudentDetail.fromJson(Map<String, dynamic> json) {
    return StudentDetail(
      id: json['id'] as String? ?? '',
      admissionNo: json['admissionNo'] as String? ?? '',
      bankControlNumber: (json['bankControlNumber'] ?? json['controlNumber'])?.toString(),
      fullName: json['fullName'] as String? ??
          [
            json['firstName'] as String? ?? '',
            json['middleName'] as String? ?? '',
            json['lastName'] as String? ?? '',
          ].where((part) => part.trim().isNotEmpty).join(' '),
      firstName: json['firstName'] as String? ?? '',
      middleName: json['middleName'] as String?,
      lastName: json['lastName'] as String? ?? '',
      studentType: json['studentType'] as String? ?? '',
      className: json['className'] as String? ?? '',
      streamName: json['streamName'] as String? ?? '',
      academicYear: json['academicYear'] as String? ?? '',
      studentStatus: json['studentStatus'] as String? ?? 'PENDING_APPROVAL',
      academicApprovalStatus: json['academicApprovalStatus'] as String? ?? 'PENDING',
      transportApprovalStatus: json['transportApprovalStatus'] as String? ?? 'NOT_APPLICABLE',
      transportRequired: json['transportRequired'] as bool? ?? false,
      route: json['route'] as String?,
      pickupPoint: json['pickupPoint'] as String?,
      boardingApprovalStatus: json['boardingApprovalStatus'] as String? ?? 'NOT_APPLICABLE',
      financeApprovalStatus: json['financeApprovalStatus'] as String? ?? 'PENDING',
      assignedTransportRoute: json['assignedTransportRoute'] as String?,
      assignedTransportVehicle: json['assignedTransportVehicle'] as String?,
      assignedTransportDriver: json['assignedTransportDriver'] as String?,
      assignedTransportPickupPoint: json['assignedTransportPickupPoint'] as String?,
      assignedDormitory: json['assignedDormitory'] as String?,
      assignedRoom: json['assignedRoom'] as String?,
      assignedBed: json['assignedBed'] as String?,
      fatherPhone: json['fatherPhone'] as String?,
      guardianPhone: json['guardianPhone'] as String?,
      assignedFeeCharges: (json['assignedFeeCharges'] as List<dynamic>? ?? [])
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList(),
      passportPhotoFileName: json['passportPhotoFileName'] as String?,
      passportPhotoDocumentId: json['passportPhotoDocumentId'] as String?,
      documents: (json['documents'] as List? ?? [])
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList(),
      gender: json['gender'] as String?,
      dateOfBirth: json['dateOfBirth'] as String?,
      healthNotes: json['healthNotes'] as String?,
    );
  }

  bool get isBoarder =>
      studentType.toUpperCase().contains('BOARD') || boardingApprovalStatus != 'NOT_APPLICABLE';

  String get boardingDayLabel => isBoarder ? 'Boarding' : 'Day scholar';

  bool get isFullyActive => studentStatus == 'ACTIVE';

  bool get readyForFinanceAssignment =>
      academicApprovalStatus == 'ACCEPTED' &&
      transportApprovalStatus != 'PENDING' &&
      boardingApprovalStatus != 'PENDING' &&
      boardingApprovalStatus != 'DORMITORY_ASSIGNED' &&
      financeApprovalStatus == 'PENDING';
}

enum StudentAssignmentArea { academic, transport, boardingDormitory, boardingBed, finance }

extension StudentAssignmentAreaX on StudentAssignmentArea {
  String get apiValue => switch (this) {
        StudentAssignmentArea.academic => 'academic',
        StudentAssignmentArea.transport => 'transport',
        StudentAssignmentArea.boardingDormitory => 'boarding-dormitory',
        StudentAssignmentArea.boardingBed => 'boarding-bed',
        StudentAssignmentArea.finance => 'finance',
      };

  String get title => switch (this) {
        StudentAssignmentArea.academic => 'Pending admissions',
        StudentAssignmentArea.transport => 'Pending transport admissions',
        StudentAssignmentArea.boardingDormitory => 'Pending boarding — dormitory',
        StudentAssignmentArea.boardingBed => 'Pending boarding — bed assignment',
        StudentAssignmentArea.finance => 'Pending fee assignment',
      };

  String get subtitle => switch (this) {
        StudentAssignmentArea.academic =>
          'Every new student must be approved here first — assign class and stream before transport or boarding',
        StudentAssignmentArea.transport =>
          'Head driver accepts day scholars and assigns bus, driver & route',
        StudentAssignmentArea.boardingDormitory =>
          'Head matron accepts boarding students and assigns a dormitory',
        StudentAssignmentArea.boardingBed =>
          'Dormitory matron or patron assigns room and bed',
        StudentAssignmentArea.finance =>
          'Accounts accepts students and assigns tuition installments and other charges',
      };

  String get routePath => switch (this) {
        StudentAssignmentArea.academic => '/academics/pending-admissions',
        StudentAssignmentArea.transport => '/transport/pending-admissions',
        StudentAssignmentArea.boardingDormitory => '/head-boarding/pending-admissions',
        StudentAssignmentArea.boardingBed => '/boarding-guardian/pending-admissions',
        StudentAssignmentArea.finance => '/finance/pending-admissions',
      };

  String get confirmButtonLabel => switch (this) {
        StudentAssignmentArea.transport => 'Accept & assign route',
        StudentAssignmentArea.boardingDormitory => 'Accept & assign dormitory',
        StudentAssignmentArea.boardingBed => 'Assign room & bed',
        StudentAssignmentArea.finance => 'Accept & assign fees',
        _ => 'Accept & assign',
      };
}
