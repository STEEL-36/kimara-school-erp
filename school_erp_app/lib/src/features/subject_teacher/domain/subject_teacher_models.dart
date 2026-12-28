class SubjectAssignment {
  const SubjectAssignment({
    required this.subject,
    required this.className,
    required this.streamName,
    required this.classLabel,
  });

  final String subject;
  final String className;
  final String streamName;
  final String classLabel;

  String get key => '$subject|$className|$streamName';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SubjectAssignment &&
          subject == other.subject &&
          className == other.className &&
          streamName == other.streamName;

  @override
  int get hashCode => Object.hash(subject, className, streamName);

  factory SubjectAssignment.fromJson(Map<String, dynamic> json) => SubjectAssignment(
        subject: json['subject'] as String? ?? '',
        className: json['className'] as String? ?? '',
        streamName: json['streamName'] as String? ?? '',
        classLabel: json['classLabel'] as String? ?? '',
      );
}

class TimetableSlot {
  const TimetableSlot({
    required this.day,
    required this.period,
    required this.subject,
    required this.classLabel,
    required this.room,
  });

  final String day;
  final String period;
  final String subject;
  final String classLabel;
  final String room;

  factory TimetableSlot.fromJson(Map<String, dynamic> json) => TimetableSlot(
        day: json['day'] as String? ?? '',
        period: json['period'] as String? ?? '',
        subject: json['subject'] as String? ?? '',
        classLabel: json['classLabel'] as String? ?? '',
        room: json['room'] as String? ?? '',
      );
}

class SubjectStudent {
  const SubjectStudent({
    required this.id,
    required this.fullName,
    required this.admissionNo,
    required this.className,
    required this.streamName,
  });

  final String id;
  final String fullName;
  final String admissionNo;
  final String className;
  final String streamName;

  factory SubjectStudent.fromJson(Map<String, dynamic> json) => SubjectStudent(
        id: json['id'] as String? ?? '',
        fullName: json['fullName'] as String? ?? '',
        admissionNo: json['admissionNo'] as String? ?? '',
        className: json['className'] as String? ?? '',
        streamName: json['streamName'] as String? ?? '',
      );
}

class SchemeEntry {
  const SchemeEntry({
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

  factory SchemeEntry.fromJson(Map<String, dynamic> json) => SchemeEntry(
        id: json['id'] as String? ?? '',
        week: json['week'] as int? ?? 1,
        topic: json['topic'] as String? ?? '',
        className: json['className'] as String? ?? '',
        streamName: json['streamName'] as String? ?? '',
        status: json['status'] as String? ?? 'PLANNED',
      );
}

class LessonPlanEntry {
  const LessonPlanEntry({
    required this.id,
    required this.title,
    required this.className,
    required this.streamName,
    required this.date,
    required this.objectives,
  });

  final String id;
  final String title;
  final String className;
  final String streamName;
  final String date;
  final String objectives;

  factory LessonPlanEntry.fromJson(Map<String, dynamic> json) => LessonPlanEntry(
        id: json['id'] as String? ?? '',
        title: json['title'] as String? ?? '',
        className: json['className'] as String? ?? '',
        streamName: json['streamName'] as String? ?? '',
        date: json['date'] as String? ?? '',
        objectives: json['objectives'] as String? ?? '',
      );
}

class AssessmentEntry {
  const AssessmentEntry({
    required this.id,
    required this.name,
    required this.className,
    required this.streamName,
    required this.type,
    required this.maxMarks,
    required this.weightPercent,
    required this.status,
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
  final String subject;

  bool matchesAssignment(SubjectAssignment assignment) =>
      className == assignment.className &&
      streamName == assignment.streamName &&
      (subject.isEmpty || subject == assignment.subject);

  factory AssessmentEntry.fromJson(Map<String, dynamic> json) => AssessmentEntry(
        id: json['id'] as String? ?? '',
        name: json['name'] as String? ?? '',
        className: json['className'] as String? ?? '',
        streamName: json['streamName'] as String? ?? '',
        type: json['type'] as String? ?? '',
        maxMarks: json['maxMarks'] as int? ?? 100,
        weightPercent: (json['weightPercent'] as num?)?.toDouble() ?? 0,
        status: json['status'] as String? ?? 'OPEN',
        subject: json['subject'] as String? ?? '',
      );
}

class MarkEntry {
  const MarkEntry({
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

  factory MarkEntry.fromJson(Map<String, dynamic> json) => MarkEntry(
        id: json['id'] as String? ?? '',
        assessmentId: json['assessmentId'] as String? ?? '',
        studentId: json['studentId'] as String? ?? '',
        studentName: json['studentName'] as String? ?? '',
        score: (json['score'] as num?)?.toDouble() ?? 0,
        maxMarks: json['maxMarks'] as int? ?? 100,
        status: json['status'] as String? ?? 'DRAFT',
      );
}

class HomeworkTask {
  const HomeworkTask({
    required this.id,
    required this.title,
    required this.className,
    required this.streamName,
    required this.dueDate,
    required this.totalMarks,
    required this.type,
  });

  final String id;
  final String title;
  final String className;
  final String streamName;
  final String dueDate;
  final int totalMarks;
  final String type;

  factory HomeworkTask.fromJson(Map<String, dynamic> json) => HomeworkTask(
        id: json['id'] as String? ?? '',
        title: json['title'] as String? ?? '',
        className: json['className'] as String? ?? '',
        streamName: json['streamName'] as String? ?? '',
        dueDate: json['dueDate'] as String? ?? '',
        totalMarks: json['totalMarks'] as int? ?? 0,
        type: json['type'] as String? ?? 'HOMEWORK',
      );
}

class MaterialEntry {
  const MaterialEntry({
    required this.id,
    required this.title,
    required this.topic,
    required this.fileType,
    required this.className,
    required this.streamName,
    this.subject = '',
    this.fileName,
    this.uploadedAt,
  });

  final String id;
  final String title;
  final String topic;
  final String fileType;
  final String className;
  final String streamName;
  final String subject;
  final String? fileName;
  final String? uploadedAt;

  bool get hasFile => fileName != null && fileName!.isNotEmpty;

  factory MaterialEntry.fromJson(Map<String, dynamic> json) => MaterialEntry(
        id: json['id'] as String? ?? '',
        title: json['title'] as String? ?? '',
        topic: json['topic'] as String? ?? '',
        fileType: json['fileType'] as String? ?? 'PDF',
        className: json['className'] as String? ?? '',
        streamName: json['streamName'] as String? ?? '',
        subject: json['subject'] as String? ?? '',
        fileName: json['fileName'] as String?,
        uploadedAt: json['uploadedAt'] as String?,
      );
}

class DisciplineReferralEntry {
  const DisciplineReferralEntry({
    required this.id,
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
  final String studentName;
  final String className;
  final String streamName;
  final String subject;
  final String incidentDate;
  final String description;
  final String severity;
  final String status;

  factory DisciplineReferralEntry.fromJson(Map<String, dynamic> json) => DisciplineReferralEntry(
        id: json['id'] as String? ?? '',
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

class SubjectNoticeEntry {
  const SubjectNoticeEntry({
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

  factory SubjectNoticeEntry.fromJson(Map<String, dynamic> json) => SubjectNoticeEntry(
        id: json['id'] as String? ?? '',
        recipientType: json['recipientType'] as String? ?? 'PARENT',
        subject: json['subject'] as String? ?? '',
        message: json['message'] as String? ?? '',
        channel: json['channel'] as String? ?? 'SMS',
        status: json['status'] as String? ?? 'SENT',
        createdAt: json['createdAt'] as String? ?? '',
      );
}

class StudentLeaveEntry {
  const StudentLeaveEntry({
    required this.id,
    required this.studentName,
    required this.classLabel,
    required this.reason,
    required this.departureDate,
    required this.returnDate,
    required this.status,
  });

  final String id;
  final String studentName;
  final String classLabel;
  final String reason;
  final String departureDate;
  final String returnDate;
  final String status;

  factory StudentLeaveEntry.fromJson(Map<String, dynamic> json) => StudentLeaveEntry(
        id: json['id'] as String? ?? '',
        studentName: json['studentName'] as String? ?? '',
        classLabel: json['classLabel'] as String? ?? '',
        reason: json['reason'] as String? ?? '',
        departureDate: json['departureDate'] as String? ?? '',
        returnDate: json['returnDate'] as String? ?? '',
        status: json['status'] as String? ?? '',
      );
}

class SubjectRemarkEntry {
  const SubjectRemarkEntry({
    required this.id,
    required this.studentName,
    required this.remark,
    required this.term,
    required this.status,
  });

  final String id;
  final String studentName;
  final String remark;
  final String term;
  final String status;

  factory SubjectRemarkEntry.fromJson(Map<String, dynamic> json) => SubjectRemarkEntry(
        id: json['id'] as String? ?? '',
        studentName: json['studentName'] as String? ?? '',
        remark: json['remark'] as String? ?? '',
        term: json['term'] as String? ?? '',
        status: json['status'] as String? ?? 'DRAFT',
      );
}
