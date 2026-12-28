class SubjectTeacherAssignment {
  const SubjectTeacherAssignment({
    required this.subject,
    required this.className,
    required this.streamName,
  });

  final String subject;
  final String className;
  final String streamName;

  Map<String, dynamic> toJson() => {
        'subject': subject,
        'className': className,
        'streamName': streamName,
        'classLabel': '$className $streamName',
      };

  factory SubjectTeacherAssignment.fromJson(Map<String, dynamic> json) => SubjectTeacherAssignment(
        subject: json['subject'] as String? ?? '',
        className: json['className'] as String? ?? '',
        streamName: json['streamName'] as String? ?? '',
      );
}

class TeachingTimetableSlot {
  const TeachingTimetableSlot({
    required this.day,
    required this.period,
    required this.subject,
    required this.className,
    required this.streamName,
    required this.room,
  });

  final String day;
  final String period;
  final String subject;
  final String className;
  final String streamName;
  final String room;

  Map<String, dynamic> toJson() => {
        'day': day,
        'period': period,
        'subject': subject,
        'className': className,
        'streamName': streamName,
        'classLabel': '$className $streamName',
        'room': room,
      };
}

class SchemeOfWorkEntry {
  const SchemeOfWorkEntry({
    required this.id,
    required this.week,
    required this.topic,
    required this.className,
    required this.streamName,
    required this.status,
  });

  final String id;
  final int week;
  final String topic;
  final String className;
  final String streamName;
  final String status;

  Map<String, dynamic> toJson() => {
        'id': id,
        'week': week,
        'topic': topic,
        'className': className,
        'streamName': streamName,
        'status': status,
      };

  factory SchemeOfWorkEntry.fromJson(Map<String, dynamic> json) => SchemeOfWorkEntry(
        id: json['id'] as String? ?? '',
        week: json['week'] as int? ?? 1,
        topic: json['topic'] as String? ?? '',
        className: json['className'] as String? ?? '',
        streamName: json['streamName'] as String? ?? '',
        status: json['status'] as String? ?? 'PLANNED',
      );
}

class LessonPlan {
  const LessonPlan({
    required this.id,
    required this.title,
    required this.className,
    required this.streamName,
    required this.subject,
    required this.objectives,
    required this.activities,
    required this.assessment,
    required this.resources,
    required this.date,
  });

  final String id;
  final String title;
  final String className;
  final String streamName;
  final String subject;
  final String objectives;
  final String activities;
  final String assessment;
  final String resources;
  final String date;

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'className': className,
        'streamName': streamName,
        'subject': subject,
        'objectives': objectives,
        'activities': activities,
        'assessment': assessment,
        'resources': resources,
        'date': date,
      };

  factory LessonPlan.fromJson(Map<String, dynamic> json) => LessonPlan(
        id: json['id'] as String? ?? '',
        title: json['title'] as String? ?? '',
        className: json['className'] as String? ?? '',
        streamName: json['streamName'] as String? ?? '',
        subject: json['subject'] as String? ?? '',
        objectives: json['objectives'] as String? ?? '',
        activities: json['activities'] as String? ?? '',
        assessment: json['assessment'] as String? ?? '',
        resources: json['resources'] as String? ?? '',
        date: json['date'] as String? ?? '',
      );
}

class SyllabusCoverageRecord {
  const SyllabusCoverageRecord({
    required this.id,
    required this.topic,
    required this.className,
    required this.streamName,
    required this.dateCovered,
  });

  final String id;
  final String topic;
  final String className;
  final String streamName;
  final String dateCovered;

  Map<String, dynamic> toJson() => {
        'id': id,
        'topic': topic,
        'className': className,
        'streamName': streamName,
        'dateCovered': dateCovered,
      };

  factory SyllabusCoverageRecord.fromJson(Map<String, dynamic> json) => SyllabusCoverageRecord(
        id: json['id'] as String? ?? '',
        topic: json['topic'] as String? ?? '',
        className: json['className'] as String? ?? '',
        streamName: json['streamName'] as String? ?? '',
        dateCovered: json['dateCovered'] as String? ?? '',
      );
}

class SubjectAssignmentTask {
  const SubjectAssignmentTask({
    required this.id,
    required this.title,
    required this.description,
    required this.className,
    required this.streamName,
    required this.dueDate,
    required this.totalMarks,
    required this.type,
    required this.status,
  });

  final String id;
  final String title;
  final String description;
  final String className;
  final String streamName;
  final String dueDate;
  final int totalMarks;
  final String type;
  final String status;

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'className': className,
        'streamName': streamName,
        'dueDate': dueDate,
        'totalMarks': totalMarks,
        'type': type,
        'status': status,
      };

  factory SubjectAssignmentTask.fromJson(Map<String, dynamic> json) => SubjectAssignmentTask(
        id: json['id'] as String? ?? '',
        title: json['title'] as String? ?? '',
        description: json['description'] as String? ?? '',
        className: json['className'] as String? ?? '',
        streamName: json['streamName'] as String? ?? '',
        dueDate: json['dueDate'] as String? ?? '',
        totalMarks: json['totalMarks'] as int? ?? 0,
        type: json['type'] as String? ?? 'HOMEWORK',
        status: json['status'] as String? ?? 'ACTIVE',
      );
}

class SubjectAssessment {
  const SubjectAssessment({
    required this.id,
    required this.name,
    required this.className,
    required this.streamName,
    required this.type,
    required this.maxMarks,
    required this.weightPercent,
    required this.status,
    this.examinationId = '',
    this.subject = '',
  });

  final String id;
  final String name;
  final String className;
  final String streamName;
  final String type;
  final int maxMarks;
  final double weightPercent;
  final String status;
  final String examinationId;
  final String subject;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'className': className,
        'streamName': streamName,
        'type': type,
        'maxMarks': maxMarks,
        'weightPercent': weightPercent,
        'status': status,
        'examinationId': examinationId,
        'subject': subject,
      };

  factory SubjectAssessment.fromJson(Map<String, dynamic> json) => SubjectAssessment(
        id: json['id'] as String? ?? '',
        name: json['name'] as String? ?? '',
        className: json['className'] as String? ?? '',
        streamName: json['streamName'] as String? ?? '',
        type: json['type'] as String? ?? 'CA',
        maxMarks: json['maxMarks'] as int? ?? 100,
        weightPercent: (json['weightPercent'] as num?)?.toDouble() ?? 0,
        status: json['status'] as String? ?? 'DRAFT',
        examinationId: json['examinationId'] as String? ?? '',
        subject: json['subject'] as String? ?? '',
      );
}

class SubjectMarkEntry {
  const SubjectMarkEntry({
    required this.id,
    required this.assessmentId,
    required this.studentId,
    required this.studentName,
    required this.score,
    required this.maxMarks,
    required this.status,
  });

  final String id;
  final String assessmentId;
  final String studentId;
  final String studentName;
  final double score;
  final int maxMarks;
  final String status;

  Map<String, dynamic> toJson() => {
        'id': id,
        'assessmentId': assessmentId,
        'studentId': studentId,
        'studentName': studentName,
        'score': score,
        'maxMarks': maxMarks,
        'status': status,
      };

  factory SubjectMarkEntry.fromJson(Map<String, dynamic> json) => SubjectMarkEntry(
        id: json['id'] as String? ?? '',
        assessmentId: json['assessmentId'] as String? ?? '',
        studentId: json['studentId'] as String? ?? '',
        studentName: json['studentName'] as String? ?? '',
        score: (json['score'] as num?)?.toDouble() ?? 0,
        maxMarks: json['maxMarks'] as int? ?? 100,
        status: json['status'] as String? ?? 'DRAFT',
      );

  SubjectMarkEntry copyWith({double? score, String? status}) => SubjectMarkEntry(
        id: id,
        assessmentId: assessmentId,
        studentId: studentId,
        studentName: studentName,
        score: score ?? this.score,
        maxMarks: maxMarks,
        status: status ?? this.status,
      );
}

class LearningMaterial {
  const LearningMaterial({
    required this.id,
    required this.title,
    required this.subject,
    required this.className,
    required this.streamName,
    required this.topic,
    required this.fileType,
    required this.uploadedAt,
    this.fileName,
    this.mimeType,
    this.fileContent,
  });

  final String id;
  final String title;
  final String subject;
  final String className;
  final String streamName;
  final String topic;
  final String fileType;
  final String uploadedAt;
  final String? fileName;
  final String? mimeType;
  final String? fileContent;

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'subject': subject,
        'className': className,
        'streamName': streamName,
        'topic': topic,
        'fileType': fileType,
        'uploadedAt': uploadedAt,
        if (fileName != null) 'fileName': fileName,
        if (mimeType != null) 'mimeType': mimeType,
        if (fileContent != null) 'fileContent': fileContent,
      };

  Map<String, dynamic> toSummaryJson() {
    final json = toJson();
    json.remove('fileContent');
    return json;
  }

  factory LearningMaterial.fromJson(Map<String, dynamic> json) => LearningMaterial(
        id: json['id'] as String? ?? '',
        title: json['title'] as String? ?? '',
        subject: json['subject'] as String? ?? '',
        className: json['className'] as String? ?? '',
        streamName: json['streamName'] as String? ?? '',
        topic: json['topic'] as String? ?? '',
        fileType: json['fileType'] as String? ?? 'PDF',
        uploadedAt: json['uploadedAt'] as String? ?? '',
        fileName: json['fileName'] as String?,
        mimeType: json['mimeType'] as String?,
        fileContent: json['fileContent'] as String?,
      );
}

class SubjectRemark {
  const SubjectRemark({
    required this.id,
    required this.studentId,
    required this.studentName,
    required this.remark,
    required this.term,
    required this.status,
  });

  final String id;
  final String studentId;
  final String studentName;
  final String remark;
  final String term;
  final String status;

  Map<String, dynamic> toJson() => {
        'id': id,
        'studentId': studentId,
        'studentName': studentName,
        'remark': remark,
        'term': term,
        'status': status,
      };

  factory SubjectRemark.fromJson(Map<String, dynamic> json) => SubjectRemark(
        id: json['id'] as String? ?? '',
        studentId: json['studentId'] as String? ?? '',
        studentName: json['studentName'] as String? ?? '',
        remark: json['remark'] as String? ?? '',
        term: json['term'] as String? ?? '',
        status: json['status'] as String? ?? 'DRAFT',
      );
}

class SubjectDisciplineReferral {
  const SubjectDisciplineReferral({
    required this.id,
    required this.studentId,
    required this.studentName,
    required this.className,
    required this.streamName,
    required this.subject,
    required this.incidentDate,
    required this.description,
    required this.severity,
    required this.status,
  });

  final String id;
  final String studentId;
  final String studentName;
  final String className;
  final String streamName;
  final String subject;
  final String incidentDate;
  final String description;
  final String severity;
  final String status;

  Map<String, dynamic> toJson() => {
        'id': id,
        'studentId': studentId,
        'studentName': studentName,
        'className': className,
        'streamName': streamName,
        'subject': subject,
        'incidentDate': incidentDate,
        'description': description,
        'severity': severity,
        'status': status,
      };

  factory SubjectDisciplineReferral.fromJson(Map<String, dynamic> json) => SubjectDisciplineReferral(
        id: json['id'] as String? ?? '',
        studentId: json['studentId'] as String? ?? '',
        studentName: json['studentName'] as String? ?? '',
        className: json['className'] as String? ?? '',
        streamName: json['streamName'] as String? ?? '',
        subject: json['subject'] as String? ?? '',
        incidentDate: json['incidentDate'] as String? ?? '',
        description: json['description'] as String? ?? '',
        severity: json['severity'] as String? ?? 'LOW',
        status: json['status'] as String? ?? 'REFERRED',
      );
}

class TeachingDiaryEntry {
  const TeachingDiaryEntry({
    required this.id,
    required this.date,
    required this.period,
    required this.subject,
    required this.className,
    required this.streamName,
    required this.topicTaught,
    required this.notes,
    required this.status,
  });

  final String id;
  final String date;
  final String period;
  final String subject;
  final String className;
  final String streamName;
  final String topicTaught;
  final String notes;
  final String status;

  Map<String, dynamic> toJson() => {
        'id': id,
        'date': date,
        'period': period,
        'subject': subject,
        'className': className,
        'streamName': streamName,
        'topicTaught': topicTaught,
        'notes': notes,
        'status': status,
      };

  factory TeachingDiaryEntry.fromJson(Map<String, dynamic> json) => TeachingDiaryEntry(
        id: json['id'] as String? ?? '',
        date: json['date'] as String? ?? '',
        period: json['period'] as String? ?? '',
        subject: json['subject'] as String? ?? '',
        className: json['className'] as String? ?? '',
        streamName: json['streamName'] as String? ?? '',
        topicTaught: json['topicTaught'] as String? ?? '',
        notes: json['notes'] as String? ?? '',
        status: json['status'] as String? ?? 'LOGGED',
      );
}

class SubjectNotice {
  const SubjectNotice({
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

  factory SubjectNotice.fromJson(Map<String, dynamic> json) => SubjectNotice(
        id: json['id'] as String? ?? '',
        recipientType: json['recipientType'] as String? ?? 'PARENT',
        subject: json['subject'] as String? ?? '',
        message: json['message'] as String? ?? '',
        channel: json['channel'] as String? ?? 'SMS',
        status: json['status'] as String? ?? 'SENT',
        createdAt: json['createdAt'] as String? ?? '',
      );
}
