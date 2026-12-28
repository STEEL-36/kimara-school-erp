class VehicleInspection {
  const VehicleInspection({
    required this.id,
    required this.driverId,
    required this.vehicleId,
    required this.inspectionDate,
    required this.checks,
    required this.overallStatus,
    this.notes,
  });

  final String id;
  final String driverId;
  final String vehicleId;
  final String inspectionDate;
  final Map<String, String> checks;
  final String overallStatus;
  final String? notes;

  Map<String, dynamic> toJson() => {
        'id': id,
        'driverId': driverId,
        'vehicleId': vehicleId,
        'inspectionDate': inspectionDate,
        'checks': checks,
        'overallStatus': overallStatus,
        'notes': notes,
      };

  factory VehicleInspection.fromJson(Map<String, dynamic> json) => VehicleInspection(
        id: json['id'] as String? ?? '',
        driverId: json['driverId'] as String? ?? '',
        vehicleId: json['vehicleId'] as String? ?? '',
        inspectionDate: json['inspectionDate'] as String? ?? '',
        checks: (json['checks'] as Map<String, dynamic>? ?? {}).map((k, v) => MapEntry(k, v.toString())),
        overallStatus: json['overallStatus'] as String? ?? 'PASS',
        notes: json['notes'] as String?,
      );
}

class DriverTripSession {
  const DriverTripSession({
    required this.id,
    required this.driverId,
    required this.routeName,
    required this.vehiclePlate,
    required this.tripDate,
    required this.departureTime,
    required this.startingMileage,
    required this.vehicleCondition,
    required this.status,
    this.arrivalTime,
    this.endingMileage,
    this.tripNotes,
    this.passengerLog = const [],
  });

  final String id;
  final String driverId;
  final String routeName;
  final String vehiclePlate;
  final String tripDate;
  final String departureTime;
  final int startingMileage;
  final String vehicleCondition;
  final String status;
  final String? arrivalTime;
  final int? endingMileage;
  final String? tripNotes;
  final List<PassengerAttendance> passengerLog;

  int? get distanceCovered =>
      endingMileage != null ? endingMileage! - startingMileage : null;

  Map<String, dynamic> toJson() => {
        'id': id,
        'driverId': driverId,
        'routeName': routeName,
        'vehiclePlate': vehiclePlate,
        'tripDate': tripDate,
        'departureTime': departureTime,
        'startingMileage': startingMileage,
        'vehicleCondition': vehicleCondition,
        'status': status,
        'arrivalTime': arrivalTime,
        'endingMileage': endingMileage,
        'tripNotes': tripNotes,
        'distanceCovered': distanceCovered,
        'passengerLog': passengerLog.map((e) => e.toJson()).toList(),
      };

  DriverTripSession copyWith({
    String? status,
    String? arrivalTime,
    int? endingMileage,
    String? tripNotes,
    List<PassengerAttendance>? passengerLog,
  }) =>
      DriverTripSession(
        id: id,
        driverId: driverId,
        routeName: routeName,
        vehiclePlate: vehiclePlate,
        tripDate: tripDate,
        departureTime: departureTime,
        startingMileage: startingMileage,
        vehicleCondition: vehicleCondition,
        status: status ?? this.status,
        arrivalTime: arrivalTime ?? this.arrivalTime,
        endingMileage: endingMileage ?? this.endingMileage,
        tripNotes: tripNotes ?? this.tripNotes,
        passengerLog: passengerLog ?? this.passengerLog,
      );

  factory DriverTripSession.fromJson(Map<String, dynamic> json) => DriverTripSession(
        id: json['id'] as String? ?? '',
        driverId: json['driverId'] as String? ?? '',
        routeName: json['routeName'] as String? ?? '',
        vehiclePlate: json['vehiclePlate'] as String? ?? '',
        tripDate: json['tripDate'] as String? ?? '',
        departureTime: json['departureTime'] as String? ?? '',
        startingMileage: json['startingMileage'] as int? ?? 0,
        vehicleCondition: json['vehicleCondition'] as String? ?? 'GOOD',
        status: json['status'] as String? ?? 'IN_PROGRESS',
        arrivalTime: json['arrivalTime'] as String?,
        endingMileage: json['endingMileage'] as int?,
        tripNotes: json['tripNotes'] as String?,
        passengerLog: (json['passengerLog'] as List<dynamic>? ?? [])
            .map((e) => PassengerAttendance.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}

class PassengerAttendance {
  const PassengerAttendance({
    required this.studentId,
    required this.studentName,
    required this.status,
  });

  final String studentId;
  final String studentName;
  final String status;

  Map<String, dynamic> toJson() => {
        'studentId': studentId,
        'studentName': studentName,
        'status': status,
      };

  factory PassengerAttendance.fromJson(Map<String, dynamic> json) => PassengerAttendance(
        studentId: json['studentId'] as String? ?? '',
        studentName: json['studentName'] as String? ?? '',
        status: json['status'] as String? ?? 'SCHEDULED',
      );
}

class DriverFuelSubmission {
  const DriverFuelSubmission({
    required this.id,
    required this.driverId,
    required this.vehiclePlate,
    required this.purchaseDate,
    required this.litres,
    required this.costTzs,
    required this.mileage,
    required this.status,
  });

  final String id;
  final String driverId;
  final String vehiclePlate;
  final String purchaseDate;
  final double litres;
  final double costTzs;
  final int mileage;
  final String status;

  Map<String, dynamic> toJson() => {
        'id': id,
        'driverId': driverId,
        'vehiclePlate': vehiclePlate,
        'purchaseDate': purchaseDate,
        'litres': litres,
        'costTzs': costTzs,
        'mileage': mileage,
        'status': status,
      };

  factory DriverFuelSubmission.fromJson(Map<String, dynamic> json) => DriverFuelSubmission(
        id: json['id'] as String? ?? '',
        driverId: json['driverId'] as String? ?? '',
        vehiclePlate: json['vehiclePlate'] as String? ?? '',
        purchaseDate: json['purchaseDate'] as String? ?? '',
        litres: (json['litres'] as num?)?.toDouble() ?? 0,
        costTzs: (json['costTzs'] as num?)?.toDouble() ?? 0,
        mileage: json['mileage'] as int? ?? 0,
        status: json['status'] as String? ?? 'PENDING',
      );
}

class DriverIncidentReport {
  const DriverIncidentReport({
    required this.id,
    required this.driverId,
    required this.incidentDate,
    required this.incidentTime,
    required this.location,
    required this.incidentType,
    required this.description,
    required this.vehiclePlate,
    this.photoUrls = const [],
  });

  final String id;
  final String driverId;
  final String incidentDate;
  final String incidentTime;
  final String location;
  final String incidentType;
  final String description;
  final String vehiclePlate;
  final List<String> photoUrls;

  Map<String, dynamic> toJson() => {
        'id': id,
        'driverId': driverId,
        'incidentDate': incidentDate,
        'incidentTime': incidentTime,
        'location': location,
        'incidentType': incidentType,
        'description': description,
        'vehiclePlate': vehiclePlate,
        'photoUrls': photoUrls,
      };

  factory DriverIncidentReport.fromJson(Map<String, dynamic> json) => DriverIncidentReport(
        id: json['id'] as String? ?? '',
        driverId: json['driverId'] as String? ?? '',
        incidentDate: json['incidentDate'] as String? ?? '',
        incidentTime: json['incidentTime'] as String? ?? '',
        location: json['location'] as String? ?? '',
        incidentType: json['incidentType'] as String? ?? '',
        description: json['description'] as String? ?? '',
        vehiclePlate: json['vehiclePlate'] as String? ?? '',
        photoUrls: (json['photoUrls'] as List<dynamic>? ?? []).cast<String>(),
      );
}

class DriverMaintenanceRequest {
  const DriverMaintenanceRequest({
    required this.id,
    required this.driverId,
    required this.vehicleId,
    required this.plateNumber,
    required this.reportedDate,
    required this.issueType,
    required this.description,
    required this.status,
  });

  final String id;
  final String driverId;
  final String vehicleId;
  final String plateNumber;
  final String reportedDate;
  final String issueType;
  final String description;
  final String status;

  Map<String, dynamic> toJson() => {
        'id': id,
        'driverId': driverId,
        'vehicleId': vehicleId,
        'plateNumber': plateNumber,
        'reportedDate': reportedDate,
        'issueType': issueType,
        'description': description,
        'status': status,
      };

  factory DriverMaintenanceRequest.fromJson(Map<String, dynamic> json) => DriverMaintenanceRequest(
        id: json['id'] as String? ?? '',
        driverId: json['driverId'] as String? ?? '',
        vehicleId: json['vehicleId'] as String? ?? '',
        plateNumber: json['plateNumber'] as String? ?? '',
        reportedDate: json['reportedDate'] as String? ?? '',
        issueType: json['issueType'] as String? ?? '',
        description: json['description'] as String? ?? '',
        status: json['status'] as String? ?? 'OPEN',
      );
}

class DriverNotification {
  const DriverNotification({
    required this.id,
    required this.category,
    required this.title,
    required this.message,
    required this.priority,
    required this.createdAt,
  });

  final String id;
  final String category;
  final String title;
  final String message;
  final String priority;
  final String createdAt;

  Map<String, dynamic> toJson() => {
        'id': id,
        'category': category,
        'title': title,
        'message': message,
        'priority': priority,
        'createdAt': createdAt,
      };

  factory DriverNotification.fromJson(Map<String, dynamic> json) => DriverNotification(
        id: json['id'] as String? ?? '',
        category: json['category'] as String? ?? '',
        title: json['title'] as String? ?? '',
        message: json['message'] as String? ?? '',
        priority: json['priority'] as String? ?? 'NORMAL',
        createdAt: json['createdAt'] as String? ?? '',
      );
}
