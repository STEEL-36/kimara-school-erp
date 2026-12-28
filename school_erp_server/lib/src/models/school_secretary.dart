class CorrespondenceRecord {
  const CorrespondenceRecord({
    required this.id,
    required this.direction,
    required this.receivedDate,
    required this.sentDate,
    required this.sender,
    required this.recipient,
    required this.subject,
    required this.assignedOfficer,
    required this.approvalStatus,
    required this.category,
  });

  final String id;
  final String direction;
  final String receivedDate;
  final String sentDate;
  final String sender;
  final String recipient;
  final String subject;
  final String assignedOfficer;
  final String approvalStatus;
  final String category;

  Map<String, dynamic> toJson() => {
        'id': id,
        'direction': direction,
        'receivedDate': receivedDate,
        'sentDate': sentDate,
        'sender': sender,
        'recipient': recipient,
        'subject': subject,
        'assignedOfficer': assignedOfficer,
        'approvalStatus': approvalStatus,
        'category': category,
      };

  factory CorrespondenceRecord.fromJson(Map<String, dynamic> json) => CorrespondenceRecord(
        id: json['id'] as String? ?? '',
        direction: json['direction'] as String? ?? 'INCOMING',
        receivedDate: json['receivedDate'] as String? ?? '',
        sentDate: json['sentDate'] as String? ?? '',
        sender: json['sender'] as String? ?? '',
        recipient: json['recipient'] as String? ?? '',
        subject: json['subject'] as String? ?? '',
        assignedOfficer: json['assignedOfficer'] as String? ?? '',
        approvalStatus: json['approvalStatus'] as String? ?? 'PENDING',
        category: json['category'] as String? ?? 'LETTER',
      );
}

class MeetingRecord {
  const MeetingRecord({
    required this.id,
    required this.title,
    required this.meetingType,
    required this.scheduledDate,
    required this.scheduledTime,
    required this.location,
    required this.agenda,
    required this.status,
    required this.attendees,
  });

  final String id;
  final String title;
  final String meetingType;
  final String scheduledDate;
  final String scheduledTime;
  final String location;
  final String agenda;
  final String status;
  final List<String> attendees;

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'meetingType': meetingType,
        'scheduledDate': scheduledDate,
        'scheduledTime': scheduledTime,
        'location': location,
        'agenda': agenda,
        'status': status,
        'attendees': attendees,
      };

  factory MeetingRecord.fromJson(Map<String, dynamic> json) => MeetingRecord(
        id: json['id'] as String? ?? '',
        title: json['title'] as String? ?? '',
        meetingType: json['meetingType'] as String? ?? 'ADMINISTRATIVE',
        scheduledDate: json['scheduledDate'] as String? ?? '',
        scheduledTime: json['scheduledTime'] as String? ?? '',
        location: json['location'] as String? ?? '',
        agenda: json['agenda'] as String? ?? '',
        status: json['status'] as String? ?? 'SCHEDULED',
        attendees: (json['attendees'] as List<dynamic>? ?? []).cast<String>(),
      );
}

class OfficeVisitor {
  const OfficeVisitor({
    required this.id,
    required this.visitorName,
    required this.purpose,
    required this.personVisiting,
    required this.timeIn,
    required this.timeOut,
    required this.status,
  });

  final String id;
  final String visitorName;
  final String purpose;
  final String personVisiting;
  final String timeIn;
  final String timeOut;
  final String status;

  OfficeVisitor copyWith({String? timeOut, String? status}) => OfficeVisitor(
        id: id,
        visitorName: visitorName,
        purpose: purpose,
        personVisiting: personVisiting,
        timeIn: timeIn,
        timeOut: timeOut ?? this.timeOut,
        status: status ?? this.status,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'visitorName': visitorName,
        'purpose': purpose,
        'personVisiting': personVisiting,
        'timeIn': timeIn,
        'timeOut': timeOut,
        'status': status,
      };

  factory OfficeVisitor.fromJson(Map<String, dynamic> json) => OfficeVisitor(
        id: json['id'] as String? ?? '',
        visitorName: json['visitorName'] as String? ?? '',
        purpose: json['purpose'] as String? ?? '',
        personVisiting: json['personVisiting'] as String? ?? '',
        timeIn: json['timeIn'] as String? ?? '',
        timeOut: json['timeOut'] as String? ?? '',
        status: json['status'] as String? ?? 'ON_PREMISES',
      );
}

class AdminDocument {
  const AdminDocument({
    required this.id,
    required this.documentName,
    required this.documentType,
    required this.ownerType,
    required this.ownerName,
    required this.uploadDate,
    required this.status,
  });

  final String id;
  final String documentName;
  final String documentType;
  final String ownerType;
  final String ownerName;
  final String uploadDate;
  final String status;

  Map<String, dynamic> toJson() => {
        'id': id,
        'documentName': documentName,
        'documentType': documentType,
        'ownerType': ownerType,
        'ownerName': ownerName,
        'uploadDate': uploadDate,
        'status': status,
      };

  factory AdminDocument.fromJson(Map<String, dynamic> json) => AdminDocument(
        id: json['id'] as String? ?? '',
        documentName: json['documentName'] as String? ?? '',
        documentType: json['documentType'] as String? ?? '',
        ownerType: json['ownerType'] as String? ?? 'STUDENT',
        ownerName: json['ownerName'] as String? ?? '',
        uploadDate: json['uploadDate'] as String? ?? '',
        status: json['status'] as String? ?? 'PENDING',
      );
}

class CertificateRequest {
  const CertificateRequest({
    required this.id,
    required this.requestType,
    required this.studentName,
    required this.className,
    required this.requestDate,
    required this.approvalStatus,
    required this.purpose,
  });

  final String id;
  final String requestType;
  final String studentName;
  final String className;
  final String requestDate;
  final String approvalStatus;
  final String purpose;

  CertificateRequest copyWith({String? approvalStatus}) => CertificateRequest(
        id: id,
        requestType: requestType,
        studentName: studentName,
        className: className,
        requestDate: requestDate,
        approvalStatus: approvalStatus ?? this.approvalStatus,
        purpose: purpose,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'requestType': requestType,
        'studentName': studentName,
        'className': className,
        'requestDate': requestDate,
        'approvalStatus': approvalStatus,
        'purpose': purpose,
      };

  factory CertificateRequest.fromJson(Map<String, dynamic> json) => CertificateRequest(
        id: json['id'] as String? ?? '',
        requestType: json['requestType'] as String? ?? '',
        studentName: json['studentName'] as String? ?? '',
        className: json['className'] as String? ?? '',
        requestDate: json['requestDate'] as String? ?? '',
        approvalStatus: json['approvalStatus'] as String? ?? 'PENDING',
        purpose: json['purpose'] as String? ?? '',
      );
}

class StaffAdminRecord {
  const StaffAdminRecord({
    required this.id,
    required this.fullName,
    required this.department,
    required this.contactPhone,
    required this.employmentStatus,
    required this.fileStatus,
  });

  final String id;
  final String fullName;
  final String department;
  final String contactPhone;
  final String employmentStatus;
  final String fileStatus;

  Map<String, dynamic> toJson() => {
        'id': id,
        'fullName': fullName,
        'department': department,
        'contactPhone': contactPhone,
        'employmentStatus': employmentStatus,
        'fileStatus': fileStatus,
      };

  factory StaffAdminRecord.fromJson(Map<String, dynamic> json) => StaffAdminRecord(
        id: json['id'] as String? ?? '',
        fullName: json['fullName'] as String? ?? '',
        department: json['department'] as String? ?? '',
        contactPhone: json['contactPhone'] as String? ?? '',
        employmentStatus: json['employmentStatus'] as String? ?? 'ACTIVE',
        fileStatus: json['fileStatus'] as String? ?? 'COMPLETE',
      );
}

class OfficeCommunication {
  const OfficeCommunication({
    required this.id,
    required this.channel,
    required this.direction,
    required this.sender,
    required this.recipient,
    required this.subject,
    required this.message,
    required this.sentDate,
    required this.status,
  });

  final String id;
  final String channel;
  final String direction;
  final String sender;
  final String recipient;
  final String subject;
  final String message;
  final String sentDate;
  final String status;

  Map<String, dynamic> toJson() => {
        'id': id,
        'channel': channel,
        'direction': direction,
        'sender': sender,
        'recipient': recipient,
        'subject': subject,
        'message': message,
        'sentDate': sentDate,
        'status': status,
      };

  factory OfficeCommunication.fromJson(Map<String, dynamic> json) => OfficeCommunication(
        id: json['id'] as String? ?? '',
        channel: json['channel'] as String? ?? 'EMAIL',
        direction: json['direction'] as String? ?? 'INCOMING',
        sender: json['sender'] as String? ?? '',
        recipient: json['recipient'] as String? ?? '',
        subject: json['subject'] as String? ?? '',
        message: json['message'] as String? ?? '',
        sentDate: json['sentDate'] as String? ?? '',
        status: json['status'] as String? ?? 'UNREAD',
      );
}

class AdmissionRequest {
  const AdmissionRequest({
    required this.id,
    required this.applicantName,
    required this.classApplied,
    required this.submittedDate,
    required this.documentsStatus,
    required this.status,
  });

  final String id;
  final String applicantName;
  final String classApplied;
  final String submittedDate;
  final String documentsStatus;
  final String status;

  Map<String, dynamic> toJson() => {
        'id': id,
        'applicantName': applicantName,
        'classApplied': classApplied,
        'submittedDate': submittedDate,
        'documentsStatus': documentsStatus,
        'status': status,
      };

  factory AdmissionRequest.fromJson(Map<String, dynamic> json) => AdmissionRequest(
        id: json['id'] as String? ?? '',
        applicantName: json['applicantName'] as String? ?? '',
        classApplied: json['classApplied'] as String? ?? '',
        submittedDate: json['submittedDate'] as String? ?? '',
        documentsStatus: json['documentsStatus'] as String? ?? 'INCOMPLETE',
        status: json['status'] as String? ?? 'PENDING',
      );
}

class StudentAdminProfile {
  const StudentAdminProfile({
    required this.id,
    required this.fullName,
    required this.admissionNumber,
    required this.className,
    required this.parentName,
    required this.parentPhone,
    required this.attendanceSummary,
    required this.transferStatus,
  });

  final String id;
  final String fullName;
  final String admissionNumber;
  final String className;
  final String parentName;
  final String parentPhone;
  final String attendanceSummary;
  final String transferStatus;

  StudentAdminProfile copyWith({String? parentPhone, String? parentName}) => StudentAdminProfile(
        id: id,
        fullName: fullName,
        admissionNumber: admissionNumber,
        className: className,
        parentName: parentName ?? this.parentName,
        parentPhone: parentPhone ?? this.parentPhone,
        attendanceSummary: attendanceSummary,
        transferStatus: transferStatus,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'fullName': fullName,
        'admissionNumber': admissionNumber,
        'className': className,
        'parentName': parentName,
        'parentPhone': parentPhone,
        'attendanceSummary': attendanceSummary,
        'transferStatus': transferStatus,
      };

  factory StudentAdminProfile.fromJson(Map<String, dynamic> json) => StudentAdminProfile(
        id: json['id'] as String? ?? '',
        fullName: json['fullName'] as String? ?? '',
        admissionNumber: json['admissionNumber'] as String? ?? '',
        className: json['className'] as String? ?? '',
        parentName: json['parentName'] as String? ?? '',
        parentPhone: json['parentPhone'] as String? ?? '',
        attendanceSummary: json['attendanceSummary'] as String? ?? '',
        transferStatus: json['transferStatus'] as String? ?? 'NONE',
      );
}

class TransferRequest {
  const TransferRequest({
    required this.id,
    required this.studentName,
    required this.className,
    required this.requestDate,
    required this.destinationSchool,
    required this.status,
  });

  final String id;
  final String studentName;
  final String className;
  final String requestDate;
  final String destinationSchool;
  final String status;

  TransferRequest copyWith({String? status}) => TransferRequest(
        id: id,
        studentName: studentName,
        className: className,
        requestDate: requestDate,
        destinationSchool: destinationSchool,
        status: status ?? this.status,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'studentName': studentName,
        'className': className,
        'requestDate': requestDate,
        'destinationSchool': destinationSchool,
        'status': status,
      };

  factory TransferRequest.fromJson(Map<String, dynamic> json) => TransferRequest(
        id: json['id'] as String? ?? '',
        studentName: json['studentName'] as String? ?? '',
        className: json['className'] as String? ?? '',
        requestDate: json['requestDate'] as String? ?? '',
        destinationSchool: json['destinationSchool'] as String? ?? '',
        status: json['status'] as String? ?? 'PENDING',
      );
}
