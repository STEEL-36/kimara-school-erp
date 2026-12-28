class Hostel {
  const Hostel({
    required this.id,
    required this.name,
    required this.gender,
    required this.totalRooms,
    required this.capacity,
    required this.occupiedBeds,
    required this.blocks,
  });

  final String id;
  final String name;
  final String gender;
  final int totalRooms;
  final int capacity;
  final int occupiedBeds;
  final List<String> blocks;

  int get availableBeds => capacity - occupiedBeds;
  double get utilizationPercent => capacity == 0 ? 0 : (occupiedBeds / capacity) * 100;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'gender': gender,
        'totalRooms': totalRooms,
        'capacity': capacity,
        'occupiedBeds': occupiedBeds,
        'availableBeds': availableBeds,
        'utilizationPercent': double.parse(utilizationPercent.toStringAsFixed(1)),
        'blocks': blocks,
      };

  factory Hostel.fromJson(Map<String, dynamic> json) => Hostel(
        id: json['id'] as String? ?? '',
        name: json['name'] as String? ?? '',
        gender: json['gender'] as String? ?? '',
        totalRooms: json['totalRooms'] as int? ?? 0,
        capacity: json['capacity'] as int? ?? 0,
        occupiedBeds: json['occupiedBeds'] as int? ?? 0,
        blocks: (json['blocks'] as List<dynamic>? ?? []).cast<String>(),
      );
}

class HostelRoom {
  const HostelRoom({
    required this.id,
    required this.hostelId,
    required this.block,
    required this.floor,
    required this.roomNumber,
    required this.capacity,
    required this.occupied,
  });

  final String id;
  final String hostelId;
  final String block;
  final int floor;
  final String roomNumber;
  final int capacity;
  final int occupied;

  Map<String, dynamic> toJson() => {
        'id': id,
        'hostelId': hostelId,
        'block': block,
        'floor': floor,
        'roomNumber': roomNumber,
        'capacity': capacity,
        'occupied': occupied,
        'vacant': capacity - occupied,
      };

  factory HostelRoom.fromJson(Map<String, dynamic> json) => HostelRoom(
        id: json['id'] as String? ?? '',
        hostelId: json['hostelId'] as String? ?? '',
        block: json['block'] as String? ?? '',
        floor: json['floor'] as int? ?? 0,
        roomNumber: json['roomNumber'] as String? ?? '',
        capacity: json['capacity'] as int? ?? 0,
        occupied: json['occupied'] as int? ?? 0,
      );
}

class BedAllocation {
  const BedAllocation({
    required this.id,
    required this.studentId,
    required this.studentName,
    required this.hostelId,
    required this.hostelName,
    required this.roomNumber,
    required this.bedNumber,
    required this.status,
  });

  final String id;
  final String studentId;
  final String studentName;
  final String hostelId;
  final String hostelName;
  final String roomNumber;
  final String bedNumber;
  final String status;

  Map<String, dynamic> toJson() => {
        'id': id,
        'studentId': studentId,
        'studentName': studentName,
        'hostelId': hostelId,
        'hostelName': hostelName,
        'roomNumber': roomNumber,
        'bedNumber': bedNumber,
        'status': status,
      };

  factory BedAllocation.fromJson(Map<String, dynamic> json) => BedAllocation(
        id: json['id'] as String? ?? '',
        studentId: json['studentId'] as String? ?? '',
        studentName: json['studentName'] as String? ?? '',
        hostelId: json['hostelId'] as String? ?? '',
        hostelName: json['hostelName'] as String? ?? '',
        roomNumber: json['roomNumber'] as String? ?? '',
        bedNumber: json['bedNumber'] as String? ?? '',
        status: json['status'] as String? ?? 'OCCUPIED',
      );
}

class RoomTransfer {
  const RoomTransfer({
    required this.id,
    required this.studentId,
    required this.studentName,
    required this.fromHostel,
    required this.toHostel,
    required this.fromRoom,
    required this.toRoom,
    required this.transferDate,
    required this.reason,
  });

  final String id;
  final String studentId;
  final String studentName;
  final String fromHostel;
  final String toHostel;
  final String fromRoom;
  final String toRoom;
  final String transferDate;
  final String reason;

  Map<String, dynamic> toJson() => {
        'id': id,
        'studentId': studentId,
        'studentName': studentName,
        'fromHostel': fromHostel,
        'toHostel': toHostel,
        'fromRoom': fromRoom,
        'toRoom': toRoom,
        'transferDate': transferDate,
        'reason': reason,
      };

  factory RoomTransfer.fromJson(Map<String, dynamic> json) => RoomTransfer(
        id: json['id'] as String? ?? '',
        studentId: json['studentId'] as String? ?? '',
        studentName: json['studentName'] as String? ?? '',
        fromHostel: json['fromHostel'] as String? ?? '',
        toHostel: json['toHostel'] as String? ?? '',
        fromRoom: json['fromRoom'] as String? ?? '',
        toRoom: json['toRoom'] as String? ?? '',
        transferDate: json['transferDate'] as String? ?? '',
        reason: json['reason'] as String? ?? '',
      );
}

class BoardingStudentProfile {
  const BoardingStudentProfile({
    required this.studentId,
    required this.fullName,
    required this.classLabel,
    required this.hostelName,
    required this.roomNumber,
    required this.bedNumber,
    required this.parentContact,
    required this.medicalNotes,
    required this.allergies,
    required this.status,
  });

  final String studentId;
  final String fullName;
  final String classLabel;
  final String hostelName;
  final String roomNumber;
  final String bedNumber;
  final String parentContact;
  final String medicalNotes;
  final String allergies;
  final String status;

  Map<String, dynamic> toJson() => {
        'studentId': studentId,
        'fullName': fullName,
        'classLabel': classLabel,
        'hostelName': hostelName,
        'roomNumber': roomNumber,
        'bedNumber': bedNumber,
        'parentContact': parentContact,
        'medicalNotes': medicalNotes,
        'allergies': allergies,
        'status': status,
      };

  factory BoardingStudentProfile.fromJson(Map<String, dynamic> json) => BoardingStudentProfile(
        studentId: json['studentId'] as String? ?? '',
        fullName: json['fullName'] as String? ?? '',
        classLabel: json['classLabel'] as String? ?? '',
        hostelName: json['hostelName'] as String? ?? '',
        roomNumber: json['roomNumber'] as String? ?? '',
        bedNumber: json['bedNumber'] as String? ?? '',
        parentContact: json['parentContact'] as String? ?? '',
        medicalNotes: json['medicalNotes'] as String? ?? '',
        allergies: json['allergies'] as String? ?? '',
        status: json['status'] as String? ?? 'ACTIVE',
      );
}

class CheckInOutRecord {
  const CheckInOutRecord({
    required this.id,
    required this.studentId,
    required this.studentName,
    required this.periodType,
    required this.arrivalDate,
    this.departureDate,
    this.returnDate,
    required this.status,
  });

  final String id;
  final String studentId;
  final String studentName;
  final String periodType;
  final String arrivalDate;
  final String? departureDate;
  final String? returnDate;
  final String status;

  Map<String, dynamic> toJson() => {
        'id': id,
        'studentId': studentId,
        'studentName': studentName,
        'periodType': periodType,
        'arrivalDate': arrivalDate,
        'departureDate': departureDate,
        'returnDate': returnDate,
        'status': status,
      };

  factory CheckInOutRecord.fromJson(Map<String, dynamic> json) => CheckInOutRecord(
        id: json['id'] as String? ?? '',
        studentId: json['studentId'] as String? ?? '',
        studentName: json['studentName'] as String? ?? '',
        periodType: json['periodType'] as String? ?? '',
        arrivalDate: json['arrivalDate'] as String? ?? '',
        departureDate: json['departureDate'] as String?,
        returnDate: json['returnDate'] as String?,
        status: json['status'] as String? ?? 'CHECKED_IN',
      );
}

class HostelAttendanceRecord {
  const HostelAttendanceRecord({
    required this.id,
    required this.date,
    required this.session,
    required this.studentId,
    required this.studentName,
    required this.status,
  });

  final String id;
  final String date;
  final String session;
  final String studentId;
  final String studentName;
  final String status;

  Map<String, dynamic> toJson() => {
        'id': id,
        'date': date,
        'session': session,
        'studentId': studentId,
        'studentName': studentName,
        'status': status,
      };

  factory HostelAttendanceRecord.fromJson(Map<String, dynamic> json) => HostelAttendanceRecord(
        id: json['id'] as String? ?? '',
        date: json['date'] as String? ?? '',
        session: json['session'] as String? ?? '',
        studentId: json['studentId'] as String? ?? '',
        studentName: json['studentName'] as String? ?? '',
        status: json['status'] as String? ?? 'PRESENT',
      );
}

class LeaveRequest {
  const LeaveRequest({
    required this.id,
    required this.studentId,
    required this.studentName,
    required this.leaveType,
    required this.reason,
    required this.destination,
    required this.departureTime,
    required this.returnTime,
    required this.parentContact,
    required this.status,
  });

  final String id;
  final String studentId;
  final String studentName;
  final String leaveType;
  final String reason;
  final String destination;
  final String departureTime;
  final String returnTime;
  final String parentContact;
  final String status;

  Map<String, dynamic> toJson() => {
        'id': id,
        'studentId': studentId,
        'studentName': studentName,
        'leaveType': leaveType,
        'reason': reason,
        'destination': destination,
        'departureTime': departureTime,
        'returnTime': returnTime,
        'parentContact': parentContact,
        'status': status,
      };

  factory LeaveRequest.fromJson(Map<String, dynamic> json) => LeaveRequest(
        id: json['id'] as String? ?? '',
        studentId: json['studentId'] as String? ?? '',
        studentName: json['studentName'] as String? ?? '',
        leaveType: json['leaveType'] as String? ?? '',
        reason: json['reason'] as String? ?? '',
        destination: json['destination'] as String? ?? '',
        departureTime: json['departureTime'] as String? ?? '',
        returnTime: json['returnTime'] as String? ?? '',
        parentContact: json['parentContact'] as String? ?? '',
        status: json['status'] as String? ?? 'PENDING',
      );

  LeaveRequest copyWith({String? status}) => LeaveRequest(
        id: id,
        studentId: studentId,
        studentName: studentName,
        leaveType: leaveType,
        reason: reason,
        destination: destination,
        departureTime: departureTime,
        returnTime: returnTime,
        parentContact: parentContact,
        status: status ?? this.status,
      );
}

class WelfareRecord {
  const WelfareRecord({
    required this.id,
    required this.studentId,
    required this.studentName,
    required this.recordType,
    required this.description,
    required this.followUp,
    required this.status,
    required this.recordDate,
  });

  final String id;
  final String studentId;
  final String studentName;
  final String recordType;
  final String description;
  final String followUp;
  final String status;
  final String recordDate;

  Map<String, dynamic> toJson() => {
        'id': id,
        'studentId': studentId,
        'studentName': studentName,
        'recordType': recordType,
        'description': description,
        'followUp': followUp,
        'status': status,
        'recordDate': recordDate,
      };

  factory WelfareRecord.fromJson(Map<String, dynamic> json) => WelfareRecord(
        id: json['id'] as String? ?? '',
        studentId: json['studentId'] as String? ?? '',
        studentName: json['studentName'] as String? ?? '',
        recordType: json['recordType'] as String? ?? '',
        description: json['description'] as String? ?? '',
        followUp: json['followUp'] as String? ?? '',
        status: json['status'] as String? ?? 'OPEN',
        recordDate: json['recordDate'] as String? ?? '',
      );
}

class SupportCase {
  const SupportCase({
    required this.id,
    required this.studentId,
    required this.studentName,
    required this.caseType,
    required this.description,
    required this.status,
  });

  final String id;
  final String studentId;
  final String studentName;
  final String caseType;
  final String description;
  final String status;

  Map<String, dynamic> toJson() => {
        'id': id,
        'studentId': studentId,
        'studentName': studentName,
        'caseType': caseType,
        'description': description,
        'status': status,
      };

  factory SupportCase.fromJson(Map<String, dynamic> json) => SupportCase(
        id: json['id'] as String? ?? '',
        studentId: json['studentId'] as String? ?? '',
        studentName: json['studentName'] as String? ?? '',
        caseType: json['caseType'] as String? ?? '',
        description: json['description'] as String? ?? '',
        status: json['status'] as String? ?? 'OPEN',
      );
}

class SickBayRecord {
  const SickBayRecord({
    required this.id,
    required this.studentId,
    required this.studentName,
    required this.symptoms,
    required this.dateReported,
    required this.treatmentGiven,
    required this.referralStatus,
    required this.chronicCondition,
  });

  final String id;
  final String studentId;
  final String studentName;
  final String symptoms;
  final String dateReported;
  final String treatmentGiven;
  final String referralStatus;
  final bool chronicCondition;

  Map<String, dynamic> toJson() => {
        'id': id,
        'studentId': studentId,
        'studentName': studentName,
        'symptoms': symptoms,
        'dateReported': dateReported,
        'treatmentGiven': treatmentGiven,
        'referralStatus': referralStatus,
        'chronicCondition': chronicCondition,
      };

  factory SickBayRecord.fromJson(Map<String, dynamic> json) => SickBayRecord(
        id: json['id'] as String? ?? '',
        studentId: json['studentId'] as String? ?? '',
        studentName: json['studentName'] as String? ?? '',
        symptoms: json['symptoms'] as String? ?? '',
        dateReported: json['dateReported'] as String? ?? '',
        treatmentGiven: json['treatmentGiven'] as String? ?? '',
        referralStatus: json['referralStatus'] as String? ?? 'NONE',
        chronicCondition: json['chronicCondition'] as bool? ?? false,
      );
}

class HostelDisciplineRecord {
  const HostelDisciplineRecord({
    required this.id,
    required this.studentId,
    required this.studentName,
    required this.incidentDate,
    required this.incidentType,
    required this.description,
    required this.actionTaken,
    required this.followUpNotes,
    required this.status,
  });

  final String id;
  final String studentId;
  final String studentName;
  final String incidentDate;
  final String incidentType;
  final String description;
  final String actionTaken;
  final String followUpNotes;
  final String status;

  Map<String, dynamic> toJson() => {
        'id': id,
        'studentId': studentId,
        'studentName': studentName,
        'incidentDate': incidentDate,
        'incidentType': incidentType,
        'description': description,
        'actionTaken': actionTaken,
        'followUpNotes': followUpNotes,
        'status': status,
      };

  factory HostelDisciplineRecord.fromJson(Map<String, dynamic> json) => HostelDisciplineRecord(
        id: json['id'] as String? ?? '',
        studentId: json['studentId'] as String? ?? '',
        studentName: json['studentName'] as String? ?? '',
        incidentDate: json['incidentDate'] as String? ?? '',
        incidentType: json['incidentType'] as String? ?? '',
        description: json['description'] as String? ?? '',
        actionTaken: json['actionTaken'] as String? ?? '',
        followUpNotes: json['followUpNotes'] as String? ?? '',
        status: json['status'] as String? ?? 'ACTIVE',
      );
}

class VisitorRecord {
  const VisitorRecord({
    required this.id,
    required this.visitorName,
    required this.relationship,
    required this.studentId,
    required this.studentName,
    required this.visitDate,
    required this.entryTime,
    required this.exitTime,
    required this.authorized,
    required this.status,
  });

  final String id;
  final String visitorName;
  final String relationship;
  final String studentId;
  final String studentName;
  final String visitDate;
  final String entryTime;
  final String exitTime;
  final bool authorized;
  final String status;

  Map<String, dynamic> toJson() => {
        'id': id,
        'visitorName': visitorName,
        'relationship': relationship,
        'studentId': studentId,
        'studentName': studentName,
        'visitDate': visitDate,
        'entryTime': entryTime,
        'exitTime': exitTime,
        'authorized': authorized,
        'status': status,
      };

  factory VisitorRecord.fromJson(Map<String, dynamic> json) => VisitorRecord(
        id: json['id'] as String? ?? '',
        visitorName: json['visitorName'] as String? ?? '',
        relationship: json['relationship'] as String? ?? '',
        studentId: json['studentId'] as String? ?? '',
        studentName: json['studentName'] as String? ?? '',
        visitDate: json['visitDate'] as String? ?? '',
        entryTime: json['entryTime'] as String? ?? '',
        exitTime: json['exitTime'] as String? ?? '',
        authorized: json['authorized'] as bool? ?? false,
        status: json['status'] as String? ?? 'PENDING',
      );

  VisitorRecord copyWith({bool? authorized, String? status, String? entryTime, String? exitTime}) => VisitorRecord(
        id: id,
        visitorName: visitorName,
        relationship: relationship,
        studentId: studentId,
        studentName: studentName,
        visitDate: visitDate,
        entryTime: entryTime ?? this.entryTime,
        exitTime: exitTime ?? this.exitTime,
        authorized: authorized ?? this.authorized,
        status: status ?? this.status,
      );
}

class HostelMaintenanceRequest {
  const HostelMaintenanceRequest({
    required this.id,
    required this.hostelId,
    required this.hostelName,
    required this.issueType,
    required this.description,
    required this.reportedDate,
    required this.status,
  });

  final String id;
  final String hostelId;
  final String hostelName;
  final String issueType;
  final String description;
  final String reportedDate;
  final String status;

  Map<String, dynamic> toJson() => {
        'id': id,
        'hostelId': hostelId,
        'hostelName': hostelName,
        'issueType': issueType,
        'description': description,
        'reportedDate': reportedDate,
        'status': status,
      };

  factory HostelMaintenanceRequest.fromJson(Map<String, dynamic> json) => HostelMaintenanceRequest(
        id: json['id'] as String? ?? '',
        hostelId: json['hostelId'] as String? ?? '',
        hostelName: json['hostelName'] as String? ?? '',
        issueType: json['issueType'] as String? ?? '',
        description: json['description'] as String? ?? '',
        reportedDate: json['reportedDate'] as String? ?? '',
        status: json['status'] as String? ?? 'OPEN',
      );
}

class LostFoundItem {
  const LostFoundItem({
    required this.id,
    required this.itemName,
    required this.itemType,
    required this.studentId,
    required this.studentName,
    required this.recordDate,
    required this.status,
  });

  final String id;
  final String itemName;
  final String itemType;
  final String studentId;
  final String studentName;
  final String recordDate;
  final String status;

  Map<String, dynamic> toJson() => {
        'id': id,
        'itemName': itemName,
        'itemType': itemType,
        'studentId': studentId,
        'studentName': studentName,
        'recordDate': recordDate,
        'status': status,
      };

  factory LostFoundItem.fromJson(Map<String, dynamic> json) => LostFoundItem(
        id: json['id'] as String? ?? '',
        itemName: json['itemName'] as String? ?? '',
        itemType: json['itemType'] as String? ?? '',
        studentId: json['studentId'] as String? ?? '',
        studentName: json['studentName'] as String? ?? '',
        recordDate: json['recordDate'] as String? ?? '',
        status: json['status'] as String? ?? 'OPEN',
      );
}

class BoardingNotice {
  const BoardingNotice({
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

  factory BoardingNotice.fromJson(Map<String, dynamic> json) => BoardingNotice(
        id: json['id'] as String? ?? '',
        recipientType: json['recipientType'] as String? ?? '',
        subject: json['subject'] as String? ?? '',
        message: json['message'] as String? ?? '',
        channel: json['channel'] as String? ?? 'SMS',
        status: json['status'] as String? ?? 'SENT',
        createdAt: json['createdAt'] as String? ?? '',
      );
}
