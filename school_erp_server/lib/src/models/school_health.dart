class StudentHealthProfile {
  const StudentHealthProfile({
    required this.id,
    required this.studentId,
    required this.fullName,
    required this.classLabel,
    required this.hostel,
    required this.bloodGroup,
    required this.allergies,
    required this.chronicDiseases,
    required this.disabilityInfo,
    required this.emergencyContact,
    required this.insuranceInfo,
    required this.medicalHistory,
  });

  final String id;
  final String studentId;
  final String fullName;
  final String classLabel;
  final String hostel;
  final String bloodGroup;
  final List<String> allergies;
  final List<String> chronicDiseases;
  final String disabilityInfo;
  final String emergencyContact;
  final String insuranceInfo;
  final String medicalHistory;

  Map<String, dynamic> toJson() => {
        'id': id,
        'studentId': studentId,
        'fullName': fullName,
        'classLabel': classLabel,
        'hostel': hostel,
        'bloodGroup': bloodGroup,
        'allergies': allergies,
        'chronicDiseases': chronicDiseases,
        'disabilityInfo': disabilityInfo,
        'emergencyContact': emergencyContact,
        'insuranceInfo': insuranceInfo,
        'medicalHistory': medicalHistory,
      };

  factory StudentHealthProfile.fromJson(Map<String, dynamic> json) => StudentHealthProfile(
        id: json['id'] as String? ?? '',
        studentId: json['studentId'] as String? ?? '',
        fullName: json['fullName'] as String? ?? '',
        classLabel: json['classLabel'] as String? ?? '',
        hostel: json['hostel'] as String? ?? '',
        bloodGroup: json['bloodGroup'] as String? ?? '',
        allergies: (json['allergies'] as List<dynamic>? ?? []).cast<String>(),
        chronicDiseases: (json['chronicDiseases'] as List<dynamic>? ?? []).cast<String>(),
        disabilityInfo: json['disabilityInfo'] as String? ?? '',
        emergencyContact: json['emergencyContact'] as String? ?? '',
        insuranceInfo: json['insuranceInfo'] as String? ?? '',
        medicalHistory: json['medicalHistory'] as String? ?? '',
      );
}

class ClinicVisit {
  const ClinicVisit({
    required this.id,
    required this.studentId,
    required this.studentName,
    required this.classLabel,
    required this.visitDate,
    required this.visitTime,
    required this.symptoms,
    required this.vitalSigns,
    required this.assessment,
    required this.treatment,
    required this.diagnosis,
    required this.prescription,
    required this.status,
    required this.recordedBy,
    required this.severity,
  });

  final String id;
  final String studentId;
  final String studentName;
  final String classLabel;
  final String visitDate;
  final String visitTime;
  final String symptoms;
  final String vitalSigns;
  final String assessment;
  final String treatment;
  final String diagnosis;
  final String prescription;
  final String status;
  final String recordedBy;
  final String severity;

  ClinicVisit copyWith({
    String? status,
    String? assessment,
    String? treatment,
    String? diagnosis,
    String? prescription,
    String? severity,
  }) =>
      ClinicVisit(
        id: id,
        studentId: studentId,
        studentName: studentName,
        classLabel: classLabel,
        visitDate: visitDate,
        visitTime: visitTime,
        symptoms: symptoms,
        vitalSigns: vitalSigns,
        assessment: assessment ?? this.assessment,
        treatment: treatment ?? this.treatment,
        diagnosis: diagnosis ?? this.diagnosis,
        prescription: prescription ?? this.prescription,
        status: status ?? this.status,
        recordedBy: recordedBy,
        severity: severity ?? this.severity,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'studentId': studentId,
        'studentName': studentName,
        'classLabel': classLabel,
        'visitDate': visitDate,
        'visitTime': visitTime,
        'symptoms': symptoms,
        'vitalSigns': vitalSigns,
        'assessment': assessment,
        'treatment': treatment,
        'diagnosis': diagnosis,
        'prescription': prescription,
        'status': status,
        'recordedBy': recordedBy,
        'severity': severity,
      };

  factory ClinicVisit.fromJson(Map<String, dynamic> json) => ClinicVisit(
        id: json['id'] as String? ?? '',
        studentId: json['studentId'] as String? ?? '',
        studentName: json['studentName'] as String? ?? '',
        classLabel: json['classLabel'] as String? ?? '',
        visitDate: json['visitDate'] as String? ?? '',
        visitTime: json['visitTime'] as String? ?? '',
        symptoms: json['symptoms'] as String? ?? '',
        vitalSigns: json['vitalSigns'] as String? ?? '',
        assessment: json['assessment'] as String? ?? '',
        treatment: json['treatment'] as String? ?? '',
        diagnosis: json['diagnosis'] as String? ?? '',
        prescription: json['prescription'] as String? ?? '',
        status: json['status'] as String? ?? 'OPEN',
        recordedBy: json['recordedBy'] as String? ?? '',
        severity: json['severity'] as String? ?? 'MINOR',
      );
}

class SickBayRecord {
  const SickBayRecord({
    required this.id,
    required this.studentId,
    required this.studentName,
    required this.bedNumber,
    required this.admissionTime,
    required this.symptoms,
    required this.treatmentGiven,
    required this.dischargeTime,
    required this.status,
  });

  final String id;
  final String studentId;
  final String studentName;
  final String bedNumber;
  final String admissionTime;
  final String symptoms;
  final String treatmentGiven;
  final String dischargeTime;
  final String status;

  SickBayRecord copyWith({String? status, String? dischargeTime, String? treatmentGiven}) => SickBayRecord(
        id: id,
        studentId: studentId,
        studentName: studentName,
        bedNumber: bedNumber,
        admissionTime: admissionTime,
        symptoms: symptoms,
        treatmentGiven: treatmentGiven ?? this.treatmentGiven,
        dischargeTime: dischargeTime ?? this.dischargeTime,
        status: status ?? this.status,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'studentId': studentId,
        'studentName': studentName,
        'bedNumber': bedNumber,
        'admissionTime': admissionTime,
        'symptoms': symptoms,
        'treatmentGiven': treatmentGiven,
        'dischargeTime': dischargeTime,
        'status': status,
      };

  factory SickBayRecord.fromJson(Map<String, dynamic> json) => SickBayRecord(
        id: json['id'] as String? ?? '',
        studentId: json['studentId'] as String? ?? '',
        studentName: json['studentName'] as String? ?? '',
        bedNumber: json['bedNumber'] as String? ?? '',
        admissionTime: json['admissionTime'] as String? ?? '',
        symptoms: json['symptoms'] as String? ?? '',
        treatmentGiven: json['treatmentGiven'] as String? ?? '',
        dischargeTime: json['dischargeTime'] as String? ?? '',
        status: json['status'] as String? ?? 'UNDER_OBSERVATION',
      );
}

class MedicationInventoryItem {
  const MedicationInventoryItem({
    required this.id,
    required this.medicineName,
    required this.batchNumber,
    required this.quantity,
    required this.unit,
    required this.expiryDate,
    required this.status,
  });

  final String id;
  final String medicineName;
  final String batchNumber;
  final double quantity;
  final String unit;
  final String expiryDate;
  final String status;

  Map<String, dynamic> toJson() => {
        'id': id,
        'medicineName': medicineName,
        'batchNumber': batchNumber,
        'quantity': quantity,
        'unit': unit,
        'expiryDate': expiryDate,
        'status': status,
      };

  factory MedicationInventoryItem.fromJson(Map<String, dynamic> json) => MedicationInventoryItem(
        id: json['id'] as String? ?? '',
        medicineName: json['medicineName'] as String? ?? '',
        batchNumber: json['batchNumber'] as String? ?? '',
        quantity: (json['quantity'] as num?)?.toDouble() ?? 0,
        unit: json['unit'] as String? ?? '',
        expiryDate: json['expiryDate'] as String? ?? '',
        status: json['status'] as String? ?? 'IN_STOCK',
      );
}

class MedicationAdministration {
  const MedicationAdministration({
    required this.id,
    required this.studentId,
    required this.studentName,
    required this.medication,
    required this.dosage,
    required this.timeGiven,
    required this.administeredBy,
  });

  final String id;
  final String studentId;
  final String studentName;
  final String medication;
  final String dosage;
  final String timeGiven;
  final String administeredBy;

  Map<String, dynamic> toJson() => {
        'id': id,
        'studentId': studentId,
        'studentName': studentName,
        'medication': medication,
        'dosage': dosage,
        'timeGiven': timeGiven,
        'administeredBy': administeredBy,
      };

  factory MedicationAdministration.fromJson(Map<String, dynamic> json) => MedicationAdministration(
        id: json['id'] as String? ?? '',
        studentId: json['studentId'] as String? ?? '',
        studentName: json['studentName'] as String? ?? '',
        medication: json['medication'] as String? ?? '',
        dosage: json['dosage'] as String? ?? '',
        timeGiven: json['timeGiven'] as String? ?? '',
        administeredBy: json['administeredBy'] as String? ?? '',
      );
}

class EmergencyCase {
  const EmergencyCase({
    required this.id,
    required this.studentId,
    required this.studentName,
    required this.incidentType,
    required this.incidentTime,
    required this.location,
    required this.actionTaken,
    required this.parentNotified,
    required this.referralStatus,
    required this.status,
  });

  final String id;
  final String studentId;
  final String studentName;
  final String incidentType;
  final String incidentTime;
  final String location;
  final String actionTaken;
  final bool parentNotified;
  final String referralStatus;
  final String status;

  Map<String, dynamic> toJson() => {
        'id': id,
        'studentId': studentId,
        'studentName': studentName,
        'incidentType': incidentType,
        'incidentTime': incidentTime,
        'location': location,
        'actionTaken': actionTaken,
        'parentNotified': parentNotified,
        'referralStatus': referralStatus,
        'status': status,
      };

  factory EmergencyCase.fromJson(Map<String, dynamic> json) => EmergencyCase(
        id: json['id'] as String? ?? '',
        studentId: json['studentId'] as String? ?? '',
        studentName: json['studentName'] as String? ?? '',
        incidentType: json['incidentType'] as String? ?? '',
        incidentTime: json['incidentTime'] as String? ?? '',
        location: json['location'] as String? ?? '',
        actionTaken: json['actionTaken'] as String? ?? '',
        parentNotified: json['parentNotified'] as bool? ?? false,
        referralStatus: json['referralStatus'] as String? ?? 'NONE',
        status: json['status'] as String? ?? 'ACTIVE',
      );
}

class HospitalReferral {
  const HospitalReferral({
    required this.id,
    required this.studentId,
    required this.studentName,
    required this.hospital,
    required this.reason,
    required this.referralDate,
    required this.outcome,
    required this.status,
    required this.createdBy,
  });

  final String id;
  final String studentId;
  final String studentName;
  final String hospital;
  final String reason;
  final String referralDate;
  final String outcome;
  final String status;
  final String createdBy;

  HospitalReferral copyWith({String? status, String? outcome}) => HospitalReferral(
        id: id,
        studentId: studentId,
        studentName: studentName,
        hospital: hospital,
        reason: reason,
        referralDate: referralDate,
        outcome: outcome ?? this.outcome,
        status: status ?? this.status,
        createdBy: createdBy,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'studentId': studentId,
        'studentName': studentName,
        'hospital': hospital,
        'reason': reason,
        'referralDate': referralDate,
        'outcome': outcome,
        'status': status,
        'createdBy': createdBy,
      };

  factory HospitalReferral.fromJson(Map<String, dynamic> json) => HospitalReferral(
        id: json['id'] as String? ?? '',
        studentId: json['studentId'] as String? ?? '',
        studentName: json['studentName'] as String? ?? '',
        hospital: json['hospital'] as String? ?? '',
        reason: json['reason'] as String? ?? '',
        referralDate: json['referralDate'] as String? ?? '',
        outcome: json['outcome'] as String? ?? '',
        status: json['status'] as String? ?? 'DRAFT',
        createdBy: json['createdBy'] as String? ?? '',
      );
}

class MedicalLeaveRequest {
  const MedicalLeaveRequest({
    required this.id,
    required this.studentId,
    required this.studentName,
    required this.startDate,
    required this.endDate,
    required this.reason,
    required this.recommendedBy,
    required this.status,
  });

  final String id;
  final String studentId;
  final String studentName;
  final String startDate;
  final String endDate;
  final String reason;
  final String recommendedBy;
  final String status;

  MedicalLeaveRequest copyWith({String? status}) => MedicalLeaveRequest(
        id: id,
        studentId: studentId,
        studentName: studentName,
        startDate: startDate,
        endDate: endDate,
        reason: reason,
        recommendedBy: recommendedBy,
        status: status ?? this.status,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'studentId': studentId,
        'studentName': studentName,
        'startDate': startDate,
        'endDate': endDate,
        'reason': reason,
        'recommendedBy': recommendedBy,
        'status': status,
      };

  factory MedicalLeaveRequest.fromJson(Map<String, dynamic> json) => MedicalLeaveRequest(
        id: json['id'] as String? ?? '',
        studentId: json['studentId'] as String? ?? '',
        studentName: json['studentName'] as String? ?? '',
        startDate: json['startDate'] as String? ?? '',
        endDate: json['endDate'] as String? ?? '',
        reason: json['reason'] as String? ?? '',
        recommendedBy: json['recommendedBy'] as String? ?? '',
        status: json['status'] as String? ?? 'DRAFT',
      );
}

class HealthScreening {
  const HealthScreening({
    required this.id,
    required this.studentId,
    required this.studentName,
    required this.classLabel,
    required this.screeningType,
    required this.screeningDate,
    required this.result,
    required this.notes,
  });

  final String id;
  final String studentId;
  final String studentName;
  final String classLabel;
  final String screeningType;
  final String screeningDate;
  final String result;
  final String notes;

  Map<String, dynamic> toJson() => {
        'id': id,
        'studentId': studentId,
        'studentName': studentName,
        'classLabel': classLabel,
        'screeningType': screeningType,
        'screeningDate': screeningDate,
        'result': result,
        'notes': notes,
      };

  factory HealthScreening.fromJson(Map<String, dynamic> json) => HealthScreening(
        id: json['id'] as String? ?? '',
        studentId: json['studentId'] as String? ?? '',
        studentName: json['studentName'] as String? ?? '',
        classLabel: json['classLabel'] as String? ?? '',
        screeningType: json['screeningType'] as String? ?? '',
        screeningDate: json['screeningDate'] as String? ?? '',
        result: json['result'] as String? ?? '',
        notes: json['notes'] as String? ?? '',
      );
}

class ChronicConditionRecord {
  const ChronicConditionRecord({
    required this.id,
    required this.studentId,
    required this.studentName,
    required this.condition,
    required this.treatmentPlan,
    required this.emergencyInstructions,
    required this.medicationSchedule,
    required this.status,
  });

  final String id;
  final String studentId;
  final String studentName;
  final String condition;
  final String treatmentPlan;
  final String emergencyInstructions;
  final String medicationSchedule;
  final String status;

  Map<String, dynamic> toJson() => {
        'id': id,
        'studentId': studentId,
        'studentName': studentName,
        'condition': condition,
        'treatmentPlan': treatmentPlan,
        'emergencyInstructions': emergencyInstructions,
        'medicationSchedule': medicationSchedule,
        'status': status,
      };

  factory ChronicConditionRecord.fromJson(Map<String, dynamic> json) => ChronicConditionRecord(
        id: json['id'] as String? ?? '',
        studentId: json['studentId'] as String? ?? '',
        studentName: json['studentName'] as String? ?? '',
        condition: json['condition'] as String? ?? '',
        treatmentPlan: json['treatmentPlan'] as String? ?? '',
        emergencyInstructions: json['emergencyInstructions'] as String? ?? '',
        medicationSchedule: json['medicationSchedule'] as String? ?? '',
        status: json['status'] as String? ?? 'ACTIVE',
      );
}

class HealthCommunication {
  const HealthCommunication({
    required this.id,
    required this.studentId,
    required this.studentName,
    required this.subject,
    required this.message,
    required this.channel,
    required this.sentDate,
    required this.communicationType,
  });

  final String id;
  final String studentId;
  final String studentName;
  final String subject;
  final String message;
  final String channel;
  final String sentDate;
  final String communicationType;

  Map<String, dynamic> toJson() => {
        'id': id,
        'studentId': studentId,
        'studentName': studentName,
        'subject': subject,
        'message': message,
        'channel': channel,
        'sentDate': sentDate,
        'communicationType': communicationType,
      };

  factory HealthCommunication.fromJson(Map<String, dynamic> json) => HealthCommunication(
        id: json['id'] as String? ?? '',
        studentId: json['studentId'] as String? ?? '',
        studentName: json['studentName'] as String? ?? '',
        subject: json['subject'] as String? ?? '',
        message: json['message'] as String? ?? '',
        channel: json['channel'] as String? ?? 'SMS',
        sentDate: json['sentDate'] as String? ?? '',
        communicationType: json['communicationType'] as String? ?? 'ALERT',
      );
}

class SportsClearance {
  const SportsClearance({
    required this.id,
    required this.studentId,
    required this.studentName,
    required this.activity,
    required this.requestDate,
    required this.clearanceStatus,
    required this.notes,
  });

  final String id;
  final String studentId;
  final String studentName;
  final String activity;
  final String requestDate;
  final String clearanceStatus;
  final String notes;

  SportsClearance copyWith({String? clearanceStatus, String? notes}) => SportsClearance(
        id: id,
        studentId: studentId,
        studentName: studentName,
        activity: activity,
        requestDate: requestDate,
        clearanceStatus: clearanceStatus ?? this.clearanceStatus,
        notes: notes ?? this.notes,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'studentId': studentId,
        'studentName': studentName,
        'activity': activity,
        'requestDate': requestDate,
        'clearanceStatus': clearanceStatus,
        'notes': notes,
      };

  factory SportsClearance.fromJson(Map<String, dynamic> json) => SportsClearance(
        id: json['id'] as String? ?? '',
        studentId: json['studentId'] as String? ?? '',
        studentName: json['studentName'] as String? ?? '',
        activity: json['activity'] as String? ?? '',
        requestDate: json['requestDate'] as String? ?? '',
        clearanceStatus: json['clearanceStatus'] as String? ?? 'PENDING',
        notes: json['notes'] as String? ?? '',
      );
}
