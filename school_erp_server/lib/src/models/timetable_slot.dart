class TimetableSlot {
  const TimetableSlot({
    required this.id,
    required this.className,
    required this.day,
    required this.period,
    required this.subject,
    required this.teacher,
    required this.room,
    required this.status,
  });

  final String id;
  final String className;
  final String day;
  final int period;
  final String subject;
  final String teacher;
  final String room;
  final String status;

  Map<String, dynamic> toJson() => {
        'id': id,
        'className': className,
        'day': day,
        'period': period,
        'subject': subject,
        'teacher': teacher,
        'room': room,
        'status': status,
      };

  factory TimetableSlot.fromJson(Map<String, dynamic> json) => TimetableSlot(
        id: json['id'] as String? ?? '',
        className: json['className'] as String? ?? '',
        day: json['day'] as String? ?? 'Monday',
        period: (json['period'] as num?)?.toInt() ?? 1,
        subject: json['subject'] as String? ?? '',
        teacher: json['teacher'] as String? ?? '',
        room: json['room'] as String? ?? '',
        status: json['status'] as String? ?? 'DRAFT',
      );

  TimetableSlot copyWith({String? status}) => TimetableSlot(
        id: id,
        className: className,
        day: day,
        period: period,
        subject: subject,
        teacher: teacher,
        room: room,
        status: status ?? this.status,
      );
}

class TimetableConflict {
  const TimetableConflict({
    required this.type,
    required this.message,
    required this.slotIds,
  });

  final String type;
  final String message;
  final List<String> slotIds;

  Map<String, dynamic> toJson() => {
        'type': type,
        'message': message,
        'slotIds': slotIds,
      };
}
