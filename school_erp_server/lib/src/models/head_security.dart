class SecurityStaffMember {
  const SecurityStaffMember({
    required this.id,
    required this.employeeNumber,
    required this.fullName,
    required this.rank,
    required this.contact,
    required this.dutyAssignment,
    required this.shift,
    required this.status,
  });

  final String id;
  final String employeeNumber;
  final String fullName;
  final String rank;
  final String contact;
  final String dutyAssignment;
  final String shift;
  final String status;

  Map<String, dynamic> toJson() => {
        'id': id,
        'employeeNumber': employeeNumber,
        'fullName': fullName,
        'rank': rank,
        'contact': contact,
        'dutyAssignment': dutyAssignment,
        'shift': shift,
        'status': status,
      };

  factory SecurityStaffMember.fromJson(Map<String, dynamic> json) => SecurityStaffMember(
        id: json['id'] as String? ?? '',
        employeeNumber: json['employeeNumber'] as String? ?? '',
        fullName: json['fullName'] as String? ?? '',
        rank: json['rank'] as String? ?? '',
        contact: json['contact'] as String? ?? '',
        dutyAssignment: json['dutyAssignment'] as String? ?? '',
        shift: json['shift'] as String? ?? 'DAY',
        status: json['status'] as String? ?? 'ON_DUTY',
      );
}

class DutyRosterEntry {
  const DutyRosterEntry({
    required this.id,
    required this.rosterDate,
    required this.shift,
    required this.location,
    required this.patrolArea,
    required this.guardName,
    required this.status,
  });

  final String id;
  final String rosterDate;
  final String shift;
  final String location;
  final String patrolArea;
  final String guardName;
  final String status;

  Map<String, dynamic> toJson() => {
        'id': id,
        'rosterDate': rosterDate,
        'shift': shift,
        'location': location,
        'patrolArea': patrolArea,
        'guardName': guardName,
        'status': status,
      };

  factory DutyRosterEntry.fromJson(Map<String, dynamic> json) => DutyRosterEntry(
        id: json['id'] as String? ?? '',
        rosterDate: json['rosterDate'] as String? ?? '',
        shift: json['shift'] as String? ?? 'DAY',
        location: json['location'] as String? ?? '',
        patrolArea: json['patrolArea'] as String? ?? '',
        guardName: json['guardName'] as String? ?? '',
        status: json['status'] as String? ?? 'SCHEDULED',
      );
}

class AccessLogEntry {
  const AccessLogEntry({
    required this.id,
    required this.entryPoint,
    required this.personName,
    required this.personType,
    required this.direction,
    required this.logTime,
    required this.authorized,
    required this.notes,
  });

  final String id;
  final String entryPoint;
  final String personName;
  final String personType;
  final String direction;
  final String logTime;
  final bool authorized;
  final String notes;

  Map<String, dynamic> toJson() => {
        'id': id,
        'entryPoint': entryPoint,
        'personName': personName,
        'personType': personType,
        'direction': direction,
        'logTime': logTime,
        'authorized': authorized,
        'notes': notes,
      };

  factory AccessLogEntry.fromJson(Map<String, dynamic> json) => AccessLogEntry(
        id: json['id'] as String? ?? '',
        entryPoint: json['entryPoint'] as String? ?? '',
        personName: json['personName'] as String? ?? '',
        personType: json['personType'] as String? ?? '',
        direction: json['direction'] as String? ?? 'ENTRY',
        logTime: json['logTime'] as String? ?? '',
        authorized: json['authorized'] as bool? ?? true,
        notes: json['notes'] as String? ?? '',
      );
}

class SecurityVisitor {
  const SecurityVisitor({
    required this.id,
    required this.visitorName,
    required this.idNumber,
    required this.phone,
    required this.personVisiting,
    required this.purpose,
    required this.entryTime,
    required this.exitTime,
    required this.status,
    this.passNumber = '',
    this.passReturned = false,
    this.remarks = '',
  });

  final String id;
  final String visitorName;
  final String idNumber;
  final String phone;
  final String personVisiting;
  final String purpose;
  final String entryTime;
  final String exitTime;
  final String status;
  final String passNumber;
  final bool passReturned;
  final String remarks;

  SecurityVisitor copyWith({
    String? status,
    String? entryTime,
    String? exitTime,
    String? passNumber,
    bool? passReturned,
    String? remarks,
  }) =>
      SecurityVisitor(
        id: id,
        visitorName: visitorName,
        idNumber: idNumber,
        phone: phone,
        personVisiting: personVisiting,
        purpose: purpose,
        entryTime: entryTime ?? this.entryTime,
        exitTime: exitTime ?? this.exitTime,
        status: status ?? this.status,
        passNumber: passNumber ?? this.passNumber,
        passReturned: passReturned ?? this.passReturned,
        remarks: remarks ?? this.remarks,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'visitorName': visitorName,
        'idNumber': idNumber,
        'phone': phone,
        'personVisiting': personVisiting,
        'purpose': purpose,
        'entryTime': entryTime,
        'exitTime': exitTime,
        'status': status,
        'passNumber': passNumber,
        'passReturned': passReturned,
        'remarks': remarks,
      };

  factory SecurityVisitor.fromJson(Map<String, dynamic> json) => SecurityVisitor(
        id: json['id'] as String? ?? '',
        visitorName: json['visitorName'] as String? ?? '',
        idNumber: json['idNumber'] as String? ?? '',
        phone: json['phone'] as String? ?? '',
        personVisiting: json['personVisiting'] as String? ?? '',
        purpose: json['purpose'] as String? ?? '',
        entryTime: json['entryTime'] as String? ?? '',
        exitTime: json['exitTime'] as String? ?? '',
        status: json['status'] as String? ?? 'PENDING',
        passNumber: json['passNumber'] as String? ?? '',
        passReturned: json['passReturned'] as bool? ?? false,
        remarks: json['remarks'] as String? ?? '',
      );
}

class VehicleLogEntry {
  const VehicleLogEntry({
    required this.id,
    required this.plateNumber,
    required this.driverName,
    required this.vehicleType,
    required this.entryTime,
    required this.exitTime,
    required this.status,
    this.purpose = '',
    this.securityCheckCompleted = false,
  });

  final String id;
  final String plateNumber;
  final String driverName;
  final String vehicleType;
  final String entryTime;
  final String exitTime;
  final String status;
  final String purpose;
  final bool securityCheckCompleted;

  VehicleLogEntry copyWith({
    String? exitTime,
    String? status,
    bool? securityCheckCompleted,
  }) =>
      VehicleLogEntry(
        id: id,
        plateNumber: plateNumber,
        driverName: driverName,
        vehicleType: vehicleType,
        entryTime: entryTime,
        exitTime: exitTime ?? this.exitTime,
        status: status ?? this.status,
        purpose: purpose,
        securityCheckCompleted: securityCheckCompleted ?? this.securityCheckCompleted,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'plateNumber': plateNumber,
        'driverName': driverName,
        'vehicleType': vehicleType,
        'entryTime': entryTime,
        'exitTime': exitTime,
        'status': status,
        'purpose': purpose,
        'securityCheckCompleted': securityCheckCompleted,
      };

  factory VehicleLogEntry.fromJson(Map<String, dynamic> json) => VehicleLogEntry(
        id: json['id'] as String? ?? '',
        plateNumber: json['plateNumber'] as String? ?? '',
        driverName: json['driverName'] as String? ?? '',
        vehicleType: json['vehicleType'] as String? ?? '',
        entryTime: json['entryTime'] as String? ?? '',
        exitTime: json['exitTime'] as String? ?? '',
        status: json['status'] as String? ?? 'ON_CAMPUS',
        purpose: json['purpose'] as String? ?? '',
        securityCheckCompleted: json['securityCheckCompleted'] as bool? ?? false,
      );
}

class StudentExitLog {
  const StudentExitLog({
    required this.id,
    required this.studentName,
    required this.className,
    required this.exitTime,
    required this.expectedReturnTime,
    required this.returnTime,
    required this.verificationStatus,
    required this.leavePassVerified,
    required this.parentAuthorization,
    required this.adminApproval,
    required this.recordedBy,
    required this.status,
  });

  final String id;
  final String studentName;
  final String className;
  final String exitTime;
  final String expectedReturnTime;
  final String returnTime;
  final String verificationStatus;
  final bool leavePassVerified;
  final bool parentAuthorization;
  final bool adminApproval;
  final String recordedBy;
  final String status;

  StudentExitLog copyWith({String? returnTime, String? verificationStatus, String? status}) => StudentExitLog(
        id: id,
        studentName: studentName,
        className: className,
        exitTime: exitTime,
        expectedReturnTime: expectedReturnTime,
        returnTime: returnTime ?? this.returnTime,
        verificationStatus: verificationStatus ?? this.verificationStatus,
        leavePassVerified: leavePassVerified,
        parentAuthorization: parentAuthorization,
        adminApproval: adminApproval,
        recordedBy: recordedBy,
        status: status ?? this.status,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'studentName': studentName,
        'className': className,
        'exitTime': exitTime,
        'expectedReturnTime': expectedReturnTime,
        'returnTime': returnTime,
        'verificationStatus': verificationStatus,
        'leavePassVerified': leavePassVerified,
        'parentAuthorization': parentAuthorization,
        'adminApproval': adminApproval,
        'recordedBy': recordedBy,
        'status': status,
      };

  factory StudentExitLog.fromJson(Map<String, dynamic> json) => StudentExitLog(
        id: json['id'] as String? ?? '',
        studentName: json['studentName'] as String? ?? '',
        className: json['className'] as String? ?? '',
        exitTime: json['exitTime'] as String? ?? '',
        expectedReturnTime: json['expectedReturnTime'] as String? ?? '',
        returnTime: json['returnTime'] as String? ?? '',
        verificationStatus: json['verificationStatus'] as String? ?? 'PENDING',
        leavePassVerified: json['leavePassVerified'] as bool? ?? false,
        parentAuthorization: json['parentAuthorization'] as bool? ?? false,
        adminApproval: json['adminApproval'] as bool? ?? false,
        recordedBy: json['recordedBy'] as String? ?? '',
        status: json['status'] as String? ?? 'OUT',
      );
}

class SecurityIncident {
  const SecurityIncident({
    required this.id,
    required this.incidentNumber,
    required this.incidentDate,
    required this.incidentTime,
    required this.location,
    required this.incidentCategory,
    required this.description,
    required this.personsInvolved,
    required this.status,
    required this.investigationNotes,
  });

  final String id;
  final String incidentNumber;
  final String incidentDate;
  final String incidentTime;
  final String location;
  final String incidentCategory;
  final String description;
  final List<String> personsInvolved;
  final String status;
  final List<InvestigationNote> investigationNotes;

  SecurityIncident copyWith({String? status, List<InvestigationNote>? investigationNotes}) => SecurityIncident(
        id: id,
        incidentNumber: incidentNumber,
        incidentDate: incidentDate,
        incidentTime: incidentTime,
        location: location,
        incidentCategory: incidentCategory,
        description: description,
        personsInvolved: personsInvolved,
        status: status ?? this.status,
        investigationNotes: investigationNotes ?? this.investigationNotes,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'incidentNumber': incidentNumber,
        'incidentDate': incidentDate,
        'incidentTime': incidentTime,
        'location': location,
        'incidentCategory': incidentCategory,
        'description': description,
        'personsInvolved': personsInvolved,
        'status': status,
        'investigationNotes': investigationNotes.map((e) => e.toJson()).toList(),
      };

  factory SecurityIncident.fromJson(Map<String, dynamic> json) => SecurityIncident(
        id: json['id'] as String? ?? '',
        incidentNumber: json['incidentNumber'] as String? ?? '',
        incidentDate: json['incidentDate'] as String? ?? '',
        incidentTime: json['incidentTime'] as String? ?? '',
        location: json['location'] as String? ?? '',
        incidentCategory: json['incidentCategory'] as String? ?? '',
        description: json['description'] as String? ?? '',
        personsInvolved: (json['personsInvolved'] as List<dynamic>? ?? []).cast<String>(),
        status: json['status'] as String? ?? 'OPEN',
        investigationNotes: (json['investigationNotes'] as List<dynamic>? ?? [])
            .map((e) => InvestigationNote.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}

class InvestigationNote {
  const InvestigationNote({required this.id, required this.noteDate, required this.author, required this.content});

  final String id;
  final String noteDate;
  final String author;
  final String content;

  Map<String, dynamic> toJson() => {'id': id, 'noteDate': noteDate, 'author': author, 'content': content};

  factory InvestigationNote.fromJson(Map<String, dynamic> json) => InvestigationNote(
        id: json['id'] as String? ?? '',
        noteDate: json['noteDate'] as String? ?? '',
        author: json['author'] as String? ?? '',
        content: json['content'] as String? ?? '',
      );
}

class EmergencyRecord {
  const EmergencyRecord({
    required this.id,
    required this.emergencyType,
    required this.incidentTime,
    required this.location,
    required this.responseTeam,
    required this.actionsTaken,
    required this.status,
  });

  final String id;
  final String emergencyType;
  final String incidentTime;
  final String location;
  final String responseTeam;
  final String actionsTaken;
  final String status;

  Map<String, dynamic> toJson() => {
        'id': id,
        'emergencyType': emergencyType,
        'incidentTime': incidentTime,
        'location': location,
        'responseTeam': responseTeam,
        'actionsTaken': actionsTaken,
        'status': status,
      };

  factory EmergencyRecord.fromJson(Map<String, dynamic> json) => EmergencyRecord(
        id: json['id'] as String? ?? '',
        emergencyType: json['emergencyType'] as String? ?? '',
        incidentTime: json['incidentTime'] as String? ?? '',
        location: json['location'] as String? ?? '',
        responseTeam: json['responseTeam'] as String? ?? '',
        actionsTaken: json['actionsTaken'] as String? ?? '',
        status: json['status'] as String? ?? 'ACTIVE',
      );
}

class EmergencyDrill {
  const EmergencyDrill({
    required this.id,
    required this.drillType,
    required this.drillDate,
    required this.participationRate,
    required this.outcome,
    required this.notes,
  });

  final String id;
  final String drillType;
  final String drillDate;
  final String participationRate;
  final String outcome;
  final String notes;

  Map<String, dynamic> toJson() => {
        'id': id,
        'drillType': drillType,
        'drillDate': drillDate,
        'participationRate': participationRate,
        'outcome': outcome,
        'notes': notes,
      };

  factory EmergencyDrill.fromJson(Map<String, dynamic> json) => EmergencyDrill(
        id: json['id'] as String? ?? '',
        drillType: json['drillType'] as String? ?? '',
        drillDate: json['drillDate'] as String? ?? '',
        participationRate: json['participationRate'] as String? ?? '',
        outcome: json['outcome'] as String? ?? '',
        notes: json['notes'] as String? ?? '',
      );
}

class CctvCamera {
  const CctvCamera({
    required this.id,
    required this.cameraName,
    required this.location,
    required this.recordingStatus,
    required this.status,
  });

  final String id;
  final String cameraName;
  final String location;
  final String recordingStatus;
  final String status;

  Map<String, dynamic> toJson() => {
        'id': id,
        'cameraName': cameraName,
        'location': location,
        'recordingStatus': recordingStatus,
        'status': status,
      };

  factory CctvCamera.fromJson(Map<String, dynamic> json) => CctvCamera(
        id: json['id'] as String? ?? '',
        cameraName: json['cameraName'] as String? ?? '',
        location: json['location'] as String? ?? '',
        recordingStatus: json['recordingStatus'] as String? ?? 'RECORDING',
        status: json['status'] as String? ?? 'ONLINE',
      );
}

class PatrolRecord {
  const PatrolRecord({
    required this.id,
    required this.patrolTime,
    required this.patrolOfficer,
    required this.patrolArea,
    required this.findings,
    required this.status,
  });

  final String id;
  final String patrolTime;
  final String patrolOfficer;
  final String patrolArea;
  final String findings;
  final String status;

  Map<String, dynamic> toJson() => {
        'id': id,
        'patrolTime': patrolTime,
        'patrolOfficer': patrolOfficer,
        'patrolArea': patrolArea,
        'findings': findings,
        'status': status,
      };

  factory PatrolRecord.fromJson(Map<String, dynamic> json) => PatrolRecord(
        id: json['id'] as String? ?? '',
        patrolTime: json['patrolTime'] as String? ?? '',
        patrolOfficer: json['patrolOfficer'] as String? ?? '',
        patrolArea: json['patrolArea'] as String? ?? '',
        findings: json['findings'] as String? ?? '',
        status: json['status'] as String? ?? 'COMPLETED',
      );
}

class LostFoundItem {
  const LostFoundItem({
    required this.id,
    required this.itemType,
    required this.description,
    required this.foundLocation,
    required this.recordDate,
    required this.status,
    this.claimedBy = '',
  });

  final String id;
  final String itemType;
  final String description;
  final String foundLocation;
  final String recordDate;
  final String status;
  final String claimedBy;

  LostFoundItem copyWith({String? status, String? claimedBy}) => LostFoundItem(
        id: id,
        itemType: itemType,
        description: description,
        foundLocation: foundLocation,
        recordDate: recordDate,
        status: status ?? this.status,
        claimedBy: claimedBy ?? this.claimedBy,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'itemType': itemType,
        'description': description,
        'foundLocation': foundLocation,
        'recordDate': recordDate,
        'status': status,
        'claimedBy': claimedBy,
      };

  factory LostFoundItem.fromJson(Map<String, dynamic> json) => LostFoundItem(
        id: json['id'] as String? ?? '',
        itemType: json['itemType'] as String? ?? 'FOUND',
        description: json['description'] as String? ?? '',
        foundLocation: json['foundLocation'] as String? ?? '',
        recordDate: json['recordDate'] as String? ?? '',
        status: json['status'] as String? ?? 'UNCLAIMED',
        claimedBy: json['claimedBy'] as String? ?? '',
      );
}

class SecurityEquipment {
  const SecurityEquipment({
    required this.id,
    required this.equipmentName,
    required this.equipmentType,
    required this.assignedTo,
    required this.status,
  });

  final String id;
  final String equipmentName;
  final String equipmentType;
  final String assignedTo;
  final String status;

  Map<String, dynamic> toJson() => {
        'id': id,
        'equipmentName': equipmentName,
        'equipmentType': equipmentType,
        'assignedTo': assignedTo,
        'status': status,
      };

  factory SecurityEquipment.fromJson(Map<String, dynamic> json) => SecurityEquipment(
        id: json['id'] as String? ?? '',
        equipmentName: json['equipmentName'] as String? ?? '',
        equipmentType: json['equipmentType'] as String? ?? '',
        assignedTo: json['assignedTo'] as String? ?? '',
        status: json['status'] as String? ?? 'OPERATIONAL',
      );
}

class SecurityCommunication {
  const SecurityCommunication({
    required this.id,
    required this.recipient,
    required this.subject,
    required this.message,
    required this.communicationType,
    required this.sentDate,
  });

  final String id;
  final String recipient;
  final String subject;
  final String message;
  final String communicationType;
  final String sentDate;

  Map<String, dynamic> toJson() => {
        'id': id,
        'recipient': recipient,
        'subject': subject,
        'message': message,
        'communicationType': communicationType,
        'sentDate': sentDate,
      };

  factory SecurityCommunication.fromJson(Map<String, dynamic> json) => SecurityCommunication(
        id: json['id'] as String? ?? '',
        recipient: json['recipient'] as String? ?? '',
        subject: json['subject'] as String? ?? '',
        message: json['message'] as String? ?? '',
        communicationType: json['communicationType'] as String? ?? 'ALERT',
        sentDate: json['sentDate'] as String? ?? '',
      );
}
