import 'package:school_erp_server/src/utils/tanzanian_driving_license.dart';

class TransportVehicle {
  const TransportVehicle({
    required this.id,
    required this.plateNumber,
    required this.vehicleType,
    required this.capacity,
    required this.model,
    required this.year,
    required this.status,
    this.insuranceExpiry,
    this.licenseExpiry,
  });

  final String id;
  final String plateNumber;
  final String vehicleType;
  final int capacity;
  final String model;
  final int year;
  final String status;
  final String? insuranceExpiry;
  final String? licenseExpiry;

  Map<String, dynamic> toJson() => {
        'id': id,
        'plateNumber': plateNumber,
        'vehicleType': vehicleType,
        'capacity': capacity,
        'model': model,
        'year': year,
        'status': status,
        'insuranceExpiry': insuranceExpiry,
        'licenseExpiry': licenseExpiry,
      };

  factory TransportVehicle.fromJson(Map<String, dynamic> json) => TransportVehicle(
        id: json['id'] as String? ?? '',
        plateNumber: json['plateNumber'] as String? ?? '',
        vehicleType: json['vehicleType'] as String? ?? '',
        capacity: json['capacity'] as int? ?? 0,
        model: json['model'] as String? ?? '',
        year: json['year'] as int? ?? 0,
        status: json['status'] as String? ?? 'ACTIVE',
        insuranceExpiry: json['insuranceExpiry'] as String?,
        licenseExpiry: json['licenseExpiry'] as String?,
      );
}

class VehicleMaintenance {
  const VehicleMaintenance({
    required this.id,
    required this.vehicleId,
    required this.plateNumber,
    required this.serviceDate,
    required this.mileage,
    required this.serviceType,
    required this.repairDetails,
    required this.cost,
    required this.serviceProvider,
  });

  final String id;
  final String vehicleId;
  final String plateNumber;
  final String serviceDate;
  final int mileage;
  final String serviceType;
  final String repairDetails;
  final double cost;
  final String serviceProvider;

  Map<String, dynamic> toJson() => {
        'id': id,
        'vehicleId': vehicleId,
        'plateNumber': plateNumber,
        'serviceDate': serviceDate,
        'mileage': mileage,
        'serviceType': serviceType,
        'repairDetails': repairDetails,
        'cost': cost,
        'serviceProvider': serviceProvider,
      };

  factory VehicleMaintenance.fromJson(Map<String, dynamic> json) => VehicleMaintenance(
        id: json['id'] as String? ?? '',
        vehicleId: json['vehicleId'] as String? ?? '',
        plateNumber: json['plateNumber'] as String? ?? '',
        serviceDate: json['serviceDate'] as String? ?? '',
        mileage: json['mileage'] as int? ?? 0,
        serviceType: json['serviceType'] as String? ?? '',
        repairDetails: json['repairDetails'] as String? ?? '',
        cost: (json['cost'] as num?)?.toDouble() ?? 0,
        serviceProvider: json['serviceProvider'] as String? ?? '',
      );
}

class TransportDriver {
  const TransportDriver({
    required this.id,
    required this.fullName,
    required this.employeeNumber,
    required this.licenseNumber,
    required this.licenseExpiry,
    required this.phone,
    required this.status,
  });

  final String id;
  final String fullName;
  final String employeeNumber;
  final String licenseNumber;
  final String licenseExpiry;
  final String phone;
  final String status;

  Map<String, dynamic> toJson() => {
        'id': id,
        'fullName': fullName,
        'employeeNumber': employeeNumber,
        'licenseNumber': TanzanianDrivingLicense.normalize(licenseNumber),
        'licenseExpiry': licenseExpiry,
        'phone': phone,
        'status': status,
      };

  factory TransportDriver.fromJson(Map<String, dynamic> json) => TransportDriver(
        id: json['id'] as String? ?? '',
        fullName: json['fullName'] as String? ?? '',
        employeeNumber: json['employeeNumber'] as String? ?? '',
        licenseNumber: TanzanianDrivingLicense.normalize(json['licenseNumber'] as String? ?? ''),
        licenseExpiry: json['licenseExpiry'] as String? ?? '',
        phone: json['phone'] as String? ?? '',
        status: json['status'] as String? ?? 'ACTIVE',
      );
}

class TransportRoute {
  const TransportRoute({
    required this.id,
    required this.name,
    required this.pickupLocations,
    required this.dropOffLocation,
    required this.distanceKm,
    required this.estimatedMinutes,
    required this.capacity,
    required this.occupancy,
    this.assignedVehicleId,
    this.assignedDriverId,
  });

  final String id;
  final String name;
  final List<String> pickupLocations;
  final String dropOffLocation;
  final double distanceKm;
  final int estimatedMinutes;
  final int capacity;
  final int occupancy;
  final String? assignedVehicleId;
  final String? assignedDriverId;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'pickupLocations': pickupLocations,
        'dropOffLocation': dropOffLocation,
        'distanceKm': distanceKm,
        'estimatedMinutes': estimatedMinutes,
        'capacity': capacity,
        'occupancy': occupancy,
        'occupancyRate': capacity == 0 ? 0 : ((occupancy / capacity) * 100).toStringAsFixed(1),
        'assignedVehicleId': assignedVehicleId,
        'assignedDriverId': assignedDriverId,
      };

  factory TransportRoute.fromJson(Map<String, dynamic> json) => TransportRoute(
        id: json['id'] as String? ?? '',
        name: json['name'] as String? ?? '',
        pickupLocations: (json['pickupLocations'] as List<dynamic>? ?? []).cast<String>(),
        dropOffLocation: json['dropOffLocation'] as String? ?? '',
        distanceKm: (json['distanceKm'] as num?)?.toDouble() ?? 0,
        estimatedMinutes: json['estimatedMinutes'] as int? ?? 0,
        capacity: json['capacity'] as int? ?? 0,
        occupancy: json['occupancy'] as int? ?? 0,
        assignedVehicleId: json['assignedVehicleId'] as String?,
        assignedDriverId: json['assignedDriverId'] as String?,
      );
}

class StudentTransportAssignment {
  const StudentTransportAssignment({
    required this.id,
    required this.studentId,
    required this.studentName,
    required this.routeName,
    required this.pickupPoint,
    required this.dropOffPoint,
    required this.status,
  });

  final String id;
  final String studentId;
  final String studentName;
  final String routeName;
  final String pickupPoint;
  final String dropOffPoint;
  final String status;

  Map<String, dynamic> toJson() => {
        'id': id,
        'studentId': studentId,
        'studentName': studentName,
        'routeName': routeName,
        'pickupPoint': pickupPoint,
        'dropOffPoint': dropOffPoint,
        'status': status,
      };

  factory StudentTransportAssignment.fromJson(Map<String, dynamic> json) => StudentTransportAssignment(
        id: json['id'] as String? ?? '',
        studentId: json['studentId'] as String? ?? '',
        studentName: json['studentName'] as String? ?? '',
        routeName: json['routeName'] as String? ?? '',
        pickupPoint: json['pickupPoint'] as String? ?? '',
        dropOffPoint: json['dropOffPoint'] as String? ?? '',
        status: json['status'] as String? ?? 'ACTIVE',
      );
}

class TransportTrip {
  const TransportTrip({
    required this.id,
    required this.routeName,
    required this.vehiclePlate,
    required this.driverName,
    required this.departureTime,
    required this.arrivalTime,
    required this.status,
    this.delayMinutes,
    this.incident,
  });

  final String id;
  final String routeName;
  final String vehiclePlate;
  final String driverName;
  final String departureTime;
  final String arrivalTime;
  final String status;
  final int? delayMinutes;
  final String? incident;

  Map<String, dynamic> toJson() => {
        'id': id,
        'routeName': routeName,
        'vehiclePlate': vehiclePlate,
        'driverName': driverName,
        'departureTime': departureTime,
        'arrivalTime': arrivalTime,
        'status': status,
        'delayMinutes': delayMinutes,
        'incident': incident,
      };

  factory TransportTrip.fromJson(Map<String, dynamic> json) => TransportTrip(
        id: json['id'] as String? ?? '',
        routeName: json['routeName'] as String? ?? '',
        vehiclePlate: json['vehiclePlate'] as String? ?? '',
        driverName: json['driverName'] as String? ?? '',
        departureTime: json['departureTime'] as String? ?? '',
        arrivalTime: json['arrivalTime'] as String? ?? '',
        status: json['status'] as String? ?? 'SCHEDULED',
        delayMinutes: json['delayMinutes'] as int?,
        incident: json['incident'] as String?,
      );
}

class FuelRecord {
  const FuelRecord({
    required this.id,
    required this.vehiclePlate,
    required this.purchaseDate,
    required this.litres,
    required this.costTzs,
    required this.mileage,
  });

  final String id;
  final String vehiclePlate;
  final String purchaseDate;
  final double litres;
  final double costTzs;
  final int mileage;

  Map<String, dynamic> toJson() => {
        'id': id,
        'vehiclePlate': vehiclePlate,
        'purchaseDate': purchaseDate,
        'litres': litres,
        'costTzs': costTzs,
        'mileage': mileage,
      };

  factory FuelRecord.fromJson(Map<String, dynamic> json) => FuelRecord(
        id: json['id'] as String? ?? '',
        vehiclePlate: json['vehiclePlate'] as String? ?? '',
        purchaseDate: json['purchaseDate'] as String? ?? '',
        litres: (json['litres'] as num?)?.toDouble() ?? 0,
        costTzs: (json['costTzs'] as num?)?.toDouble() ?? 0,
        mileage: json['mileage'] as int? ?? 0,
      );
}

class TransportIncident {
  const TransportIncident({
    required this.id,
    required this.incidentDate,
    required this.incidentTime,
    required this.vehiclePlate,
    required this.driverName,
    required this.incidentType,
    required this.description,
    required this.correctiveAction,
  });

  final String id;
  final String incidentDate;
  final String incidentTime;
  final String vehiclePlate;
  final String driverName;
  final String incidentType;
  final String description;
  final String correctiveAction;

  Map<String, dynamic> toJson() => {
        'id': id,
        'incidentDate': incidentDate,
        'incidentTime': incidentTime,
        'vehiclePlate': vehiclePlate,
        'driverName': driverName,
        'incidentType': incidentType,
        'description': description,
        'correctiveAction': correctiveAction,
      };

  factory TransportIncident.fromJson(Map<String, dynamic> json) => TransportIncident(
        id: json['id'] as String? ?? '',
        incidentDate: json['incidentDate'] as String? ?? '',
        incidentTime: json['incidentTime'] as String? ?? '',
        vehiclePlate: json['vehiclePlate'] as String? ?? '',
        driverName: json['driverName'] as String? ?? '',
        incidentType: json['incidentType'] as String? ?? '',
        description: json['description'] as String? ?? '',
        correctiveAction: json['correctiveAction'] as String? ?? '',
      );
}

class TransportNotice {
  const TransportNotice({
    required this.id,
    required this.recipientType,
    required this.subject,
    required this.message,
    required this.channel,
    required this.status,
    required this.createdAt,
  });

  final String id;
  final String recipientType;
  final String subject;
  final String message;
  final String channel;
  final String status;
  final String createdAt;

  Map<String, dynamic> toJson() => {
        'id': id,
        'recipientType': recipientType,
        'subject': subject,
        'message': message,
        'channel': channel,
        'status': status,
        'createdAt': createdAt,
      };

  factory TransportNotice.fromJson(Map<String, dynamic> json) => TransportNotice(
        id: json['id'] as String? ?? '',
        recipientType: json['recipientType'] as String? ?? '',
        subject: json['subject'] as String? ?? '',
        message: json['message'] as String? ?? '',
        channel: json['channel'] as String? ?? 'SMS',
        status: json['status'] as String? ?? 'SENT',
        createdAt: json['createdAt'] as String? ?? '',
      );
}
