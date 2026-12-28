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

  Map<String, dynamic> toJson() => {
        'name': name,
        'examType': examType,
        'academicYear': academicYear,
        'term': term,
        'className': className,
        'startDate': startDate,
        'endDate': endDate,
      };
}

class ExamScheduleSlot {
  const ExamScheduleSlot({
    required this.subject,
    required this.date,
    required this.startTime,
    required this.endTime,
    required this.room,
    required this.invigilator,
  });

  final String subject;
  final String date;
  final String startTime;
  final String endTime;
  final String room;
  final String invigilator;

  factory ExamScheduleSlot.fromJson(Map<String, dynamic> json) => ExamScheduleSlot(
        subject: json['subject'] as String? ?? '',
        date: json['date'] as String? ?? '',
        startTime: json['startTime'] as String? ?? '',
        endTime: json['endTime'] as String? ?? '',
        room: json['room'] as String? ?? '',
        invigilator: json['invigilator'] as String? ?? '',
      );
}

abstract final class ExamType {
  static const labels = {
    'WEEKLY_TEST': 'Weekly test',
    'MONTHLY_TEST': 'Monthly test',
    'MIDTERM': 'Midterm',
    'TERMINAL': 'Terminal exam',
    'MOCK': 'Mock exam',
    'ANNUAL': 'Annual exam',
  };
}
