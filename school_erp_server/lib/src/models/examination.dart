class Examination {
  const Examination({
    required this.id,
    required this.name,
    required this.examType,
    required this.academicYear,
    required this.term,
    required this.className,
    required this.startDate,
    required this.endDate,
    required this.status,
  });

  final String id;
  final String name;
  final String examType;
  final String academicYear;
  final String term;
  final String className;
  final String startDate;
  final String endDate;
  final String status;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'examType': examType,
        'academicYear': academicYear,
        'term': term,
        'className': className,
        'startDate': startDate,
        'endDate': endDate,
        'status': status,
      };

  factory Examination.fromJson(Map<String, dynamic> json) => Examination(
        id: json['id'] as String? ?? '',
        name: json['name'] as String? ?? '',
        examType: json['examType'] as String? ?? 'MIDTERM',
        academicYear: json['academicYear'] as String? ?? '',
        term: json['term'] as String? ?? '',
        className: json['className'] as String? ?? '',
        startDate: json['startDate'] as String? ?? '',
        endDate: json['endDate'] as String? ?? '',
        status: json['status'] as String? ?? 'DRAFT',
      );
}

class ExamScheduleSlot {
  const ExamScheduleSlot({
    required this.id,
    required this.examinationId,
    required this.subject,
    required this.date,
    required this.startTime,
    required this.endTime,
    required this.room,
    required this.invigilator,
  });

  final String id;
  final String examinationId;
  final String subject;
  final String date;
  final String startTime;
  final String endTime;
  final String room;
  final String invigilator;

  Map<String, dynamic> toJson() => {
        'id': id,
        'examinationId': examinationId,
        'subject': subject,
        'date': date,
        'startTime': startTime,
        'endTime': endTime,
        'room': room,
        'invigilator': invigilator,
      };

  factory ExamScheduleSlot.fromJson(Map<String, dynamic> json) => ExamScheduleSlot(
        id: json['id'] as String? ?? '',
        examinationId: json['examinationId'] as String? ?? '',
        subject: json['subject'] as String? ?? '',
        date: json['date'] as String? ?? '',
        startTime: json['startTime'] as String? ?? '',
        endTime: json['endTime'] as String? ?? '',
        room: json['room'] as String? ?? '',
        invigilator: json['invigilator'] as String? ?? '',
      );
}
