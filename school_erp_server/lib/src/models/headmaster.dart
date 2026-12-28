class HeadmasterApproval {
  const HeadmasterApproval({
    required this.id,
    required this.category,
    required this.title,
    required this.description,
    required this.requestedBy,
    required this.requestDate,
    required this.priority,
    required this.status,
    this.studentName,
  });

  final String id;
  final String category;
  final String title;
  final String description;
  final String requestedBy;
  final String requestDate;
  final String priority;
  final String status;
  final String? studentName;

  HeadmasterApproval copyWith({String? status}) => HeadmasterApproval(
        id: id,
        category: category,
        title: title,
        description: description,
        requestedBy: requestedBy,
        requestDate: requestDate,
        priority: priority,
        status: status ?? this.status,
        studentName: studentName,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'category': category,
        'title': title,
        'description': description,
        'requestedBy': requestedBy,
        'requestDate': requestDate,
        'priority': priority,
        'status': status,
        'studentName': studentName,
      };

  factory HeadmasterApproval.fromJson(Map<String, dynamic> json) => HeadmasterApproval(
        id: json['id'] as String? ?? '',
        category: json['category'] as String? ?? '',
        title: json['title'] as String? ?? '',
        description: json['description'] as String? ?? '',
        requestedBy: json['requestedBy'] as String? ?? '',
        requestDate: json['requestDate'] as String? ?? '',
        priority: json['priority'] as String? ?? 'MEDIUM',
        status: json['status'] as String? ?? 'PENDING',
        studentName: json['studentName'] as String?,
      );
}

class AdmissionApplication {
  const AdmissionApplication({
    required this.id,
    required this.applicantName,
    required this.gender,
    required this.classApplied,
    required this.status,
    required this.documentsStatus,
    required this.source,
    required this.submittedDate,
    this.admissionNumber,
    this.workflowStage,
  });

  final String id;
  final String applicantName;
  final String gender;
  final String classApplied;
  final String status;
  final String documentsStatus;
  final String source;
  final String submittedDate;
  final String? admissionNumber;
  final String? workflowStage;

  AdmissionApplication copyWith({
    String? status,
    String? documentsStatus,
    String? admissionNumber,
    String? workflowStage,
  }) =>
      AdmissionApplication(
        id: id,
        applicantName: applicantName,
        gender: gender,
        classApplied: classApplied,
        status: status ?? this.status,
        documentsStatus: documentsStatus ?? this.documentsStatus,
        source: source,
        submittedDate: submittedDate,
        admissionNumber: admissionNumber ?? this.admissionNumber,
        workflowStage: workflowStage ?? this.workflowStage,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'applicantName': applicantName,
        'gender': gender,
        'classApplied': classApplied,
        'status': status,
        'documentsStatus': documentsStatus,
        'source': source,
        'submittedDate': submittedDate,
        'admissionNumber': admissionNumber,
        'workflowStage': workflowStage,
      };

  factory AdmissionApplication.fromJson(Map<String, dynamic> json) => AdmissionApplication(
        id: json['id'] as String? ?? '',
        applicantName: json['applicantName'] as String? ?? '',
        gender: json['gender'] as String? ?? '',
        classApplied: json['classApplied'] as String? ?? '',
        status: json['status'] as String? ?? 'PENDING',
        documentsStatus: json['documentsStatus'] as String? ?? 'INCOMPLETE',
        source: json['source'] as String? ?? 'PARENT',
        submittedDate: json['submittedDate'] as String? ?? '',
        admissionNumber: json['admissionNumber'] as String?,
        workflowStage: json['workflowStage'] as String?,
      );
}

class HeadmasterStudentRecord {
  const HeadmasterStudentRecord({
    required this.id,
    required this.admissionNo,
    required this.fullName,
    required this.gender,
    required this.className,
    required this.streamName,
    required this.status,
    required this.boardingStatus,
  });

  final String id;
  final String admissionNo;
  final String fullName;
  final String gender;
  final String className;
  final String streamName;
  final String status;
  final String boardingStatus;

  HeadmasterStudentRecord copyWith({String? status, String? className, String? streamName}) =>
      HeadmasterStudentRecord(
        id: id,
        admissionNo: admissionNo,
        fullName: fullName,
        gender: gender,
        className: className ?? this.className,
        streamName: streamName ?? this.streamName,
        status: status ?? this.status,
        boardingStatus: boardingStatus,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'admissionNo': admissionNo,
        'fullName': fullName,
        'gender': gender,
        'className': className,
        'streamName': streamName,
        'status': status,
        'boardingStatus': boardingStatus,
      };

  factory HeadmasterStudentRecord.fromJson(Map<String, dynamic> json) => HeadmasterStudentRecord(
        id: json['id'] as String? ?? '',
        admissionNo: json['admissionNo'] as String? ?? '',
        fullName: json['fullName'] as String? ?? '',
        gender: json['gender'] as String? ?? '',
        className: json['className'] as String? ?? '',
        streamName: json['streamName'] as String? ?? '',
        status: json['status'] as String? ?? 'ACTIVE',
        boardingStatus: json['boardingStatus'] as String? ?? 'DAY',
      );
}

class HeadmasterAuditLog {
  const HeadmasterAuditLog({
    required this.id,
    required this.userName,
    required this.action,
    required this.module,
    required this.timestamp,
    required this.previousValue,
    required this.newValue,
  });

  final String id;
  final String userName;
  final String action;
  final String module;
  final String timestamp;
  final String previousValue;
  final String newValue;

  Map<String, dynamic> toJson() => {
        'id': id,
        'userName': userName,
        'action': action,
        'module': module,
        'timestamp': timestamp,
        'previousValue': previousValue,
        'newValue': newValue,
      };

  factory HeadmasterAuditLog.fromJson(Map<String, dynamic> json) => HeadmasterAuditLog(
        id: json['id'] as String? ?? '',
        userName: json['userName'] as String? ?? '',
        action: json['action'] as String? ?? '',
        module: json['module'] as String? ?? '',
        timestamp: json['timestamp'] as String? ?? '',
        previousValue: json['previousValue'] as String? ?? '',
        newValue: json['newValue'] as String? ?? '',
      );
}
