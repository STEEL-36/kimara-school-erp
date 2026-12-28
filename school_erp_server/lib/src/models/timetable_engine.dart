/// Production timetable engine entities.

enum TimetableStatus {
  draft,
  pendingReview,
  pendingHeadmaster,
  published,
  archived;

  static TimetableStatus fromRaw(String? v) {
    switch (v?.toUpperCase()) {
      case 'PENDING_REVIEW':
      case 'UNDER_REVIEW':
        return TimetableStatus.pendingReview;
      case 'PENDING_HEADMASTER':
        return TimetableStatus.pendingHeadmaster;
      case 'PUBLISHED':
        return TimetableStatus.published;
      case 'ARCHIVED':
        return TimetableStatus.archived;
      default:
        return TimetableStatus.draft;
    }
  }

  String get wire => name == 'pendingReview'
      ? 'PENDING_REVIEW'
      : name == 'pendingHeadmaster'
          ? 'PENDING_HEADMASTER'
          : name.toUpperCase();
}

enum PeriodType {
  teaching,
  breakPeriod,
  lunch,
  assembly,
  games,
  prep,
  study;

  static PeriodType fromRaw(String? v) {
    switch (v?.toLowerCase()) {
      case 'break':
        return PeriodType.breakPeriod;
      case 'lunch':
        return PeriodType.lunch;
      case 'assembly':
        return PeriodType.assembly;
      case 'games':
        return PeriodType.games;
      case 'prep':
        return PeriodType.prep;
      case 'study':
        return PeriodType.study;
      default:
        return PeriodType.teaching;
    }
  }

  String get wire {
    if (this == PeriodType.breakPeriod) return 'break';
    return name;
  }
}

enum ClassroomType {
  normal,
  laboratory,
  computerLab,
  library,
  hall;

  static ClassroomType fromRaw(String? v) {
    switch (v?.toLowerCase()) {
      case 'laboratory':
      case 'lab':
        return ClassroomType.laboratory;
      case 'computerlab':
      case 'computer_lab':
        return ClassroomType.computerLab;
      case 'library':
        return ClassroomType.library;
      case 'hall':
        return ClassroomType.hall;
      default:
        return ClassroomType.normal;
    }
  }

  String get wire {
    switch (this) {
      case ClassroomType.computerLab:
        return 'computerLab';
      case ClassroomType.laboratory:
        return 'laboratory';
      case ClassroomType.library:
        return 'library';
      case ClassroomType.hall:
        return 'hall';
      default:
        return 'normal';
    }
  }
}

class Timetable {
  const Timetable({
    required this.id,
    required this.schoolId,
    required this.academicYearId,
    required this.termId,
    required this.name,
    required this.status,
    this.combinationCode,
    this.classId,
    this.streamId,
    this.createdAt,
    this.updatedAt,
    this.publishedAt,
  });

  final String id;
  final String schoolId;
  final String academicYearId;
  final String termId;
  final String name;
  final TimetableStatus status;
  final String? combinationCode;
  final String? classId;
  final String? streamId;
  final String? createdAt;
  final String? updatedAt;
  final String? publishedAt;

  Map<String, dynamic> toJson() => {
        'id': id,
        'schoolId': schoolId,
        'academicYearId': academicYearId,
        'termId': termId,
        'name': name,
        'status': status.wire,
        if (combinationCode != null) 'combinationCode': combinationCode,
        if (classId != null) 'classId': classId,
        if (streamId != null) 'streamId': streamId,
        if (createdAt != null) 'createdAt': createdAt,
        if (updatedAt != null) 'updatedAt': updatedAt,
        if (publishedAt != null) 'publishedAt': publishedAt,
      };

  Timetable copyWith({TimetableStatus? status, String? updatedAt, String? publishedAt}) => Timetable(
        id: id,
        schoolId: schoolId,
        academicYearId: academicYearId,
        termId: termId,
        name: name,
        status: status ?? this.status,
        combinationCode: combinationCode,
        classId: classId,
        streamId: streamId,
        createdAt: createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        publishedAt: publishedAt ?? this.publishedAt,
      );
}

class TimetableConfig {
  const TimetableConfig({
    required this.schoolId,
    required this.schoolDays,
    required this.periodsPerDay,
    required this.periodDurationMinutes,
    this.breakAfterPeriods = const [2],
    this.lunchAfterPeriod = 4,
    this.assemblyPeriod = 1,
    this.includeSaturday = false,
  });

  final String schoolId;
  final List<String> schoolDays;
  final int periodsPerDay;
  final int periodDurationMinutes;
  final List<int> breakAfterPeriods;
  final int lunchAfterPeriod;
  final int assemblyPeriod;
  final bool includeSaturday;

  Map<String, dynamic> toJson() => {
        'schoolId': schoolId,
        'schoolDays': schoolDays,
        'periodsPerDay': periodsPerDay,
        'periodDurationMinutes': periodDurationMinutes,
        'breakAfterPeriods': breakAfterPeriods,
        'lunchAfterPeriod': lunchAfterPeriod,
        'assemblyPeriod': assemblyPeriod,
        'includeSaturday': includeSaturday,
      };
}

class TimetablePeriod {
  const TimetablePeriod({
    required this.id,
    required this.timetableId,
    required this.periodNumber,
    required this.startTime,
    required this.endTime,
    required this.type,
  });

  final String id;
  final String timetableId;
  final int periodNumber;
  final String startTime;
  final String endTime;
  final PeriodType type;

  Map<String, dynamic> toJson() => {
        'id': id,
        'timetableId': timetableId,
        'periodNumber': periodNumber,
        'startTime': startTime,
        'endTime': endTime,
        'type': type.wire,
      };
}

class Classroom {
  const Classroom({
    required this.id,
    required this.schoolId,
    required this.name,
    required this.type,
    required this.capacity,
  });

  final String id;
  final String schoolId;
  final String name;
  final ClassroomType type;
  final int capacity;

  Map<String, dynamic> toJson() => {
        'id': id,
        'schoolId': schoolId,
        'name': name,
        'type': type.wire,
        'capacity': capacity,
      };
}

class TimetableEntry {
  const TimetableEntry({
    required this.id,
    required this.timetableId,
    required this.classId,
    required this.classLabel,
    this.streamId,
    this.streamLabel,
    this.combinationCode,
    required this.subjectId,
    required this.subjectName,
    required this.teacherId,
    required this.teacherName,
    required this.roomId,
    required this.roomName,
    required this.dayOfWeek,
    required this.periodId,
    required this.periodNumber,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String timetableId;
  final String classId;
  final String classLabel;
  final String? streamId;
  final String? streamLabel;
  final String? combinationCode;
  final String subjectId;
  final String subjectName;
  final String teacherId;
  final String teacherName;
  final String roomId;
  final String roomName;
  final String dayOfWeek;
  final String periodId;
  final int periodNumber;
  final String? createdAt;
  final String? updatedAt;

  Map<String, dynamic> toJson() => {
        'id': id,
        'timetableId': timetableId,
        'classId': classId,
        'classLabel': classLabel,
        if (streamId != null) 'streamId': streamId,
        if (streamLabel != null) 'streamLabel': streamLabel,
        if (combinationCode != null) 'combinationCode': combinationCode,
        'subjectId': subjectId,
        'subjectName': subjectName,
        'teacherId': teacherId,
        'teacherName': teacherName,
        'roomId': roomId,
        'roomName': roomName,
        'dayOfWeek': dayOfWeek,
        'periodId': periodId,
        'periodNumber': periodNumber,
        if (createdAt != null) 'createdAt': createdAt,
        if (updatedAt != null) 'updatedAt': updatedAt,
      };

  TimetableEntry copyWith({
    String? teacherId,
    String? teacherName,
    String? roomId,
    String? roomName,
    String? updatedAt,
  }) =>
      TimetableEntry(
        id: id,
        timetableId: timetableId,
        classId: classId,
        classLabel: classLabel,
        streamId: streamId,
        streamLabel: streamLabel,
        combinationCode: combinationCode,
        subjectId: subjectId,
        subjectName: subjectName,
        teacherId: teacherId ?? this.teacherId,
        teacherName: teacherName ?? this.teacherName,
        roomId: roomId ?? this.roomId,
        roomName: roomName ?? this.roomName,
        dayOfWeek: dayOfWeek,
        periodId: periodId,
        periodNumber: periodNumber,
        createdAt: createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );
}

class TeacherAvailability {
  const TeacherAvailability({
    required this.id,
    required this.schoolId,
    required this.teacherId,
    required this.teacherName,
    required this.dayOfWeek,
    required this.periodNumber,
    required this.available,
  });

  final String id;
  final String schoolId;
  final String teacherId;
  final String teacherName;
  final String dayOfWeek;
  final int periodNumber;
  final bool available;

  Map<String, dynamic> toJson() => {
        'id': id,
        'schoolId': schoolId,
        'teacherId': teacherId,
        'teacherName': teacherName,
        'dayOfWeek': dayOfWeek,
        'periodNumber': periodNumber,
        'available': available,
      };
}

class TimetableSubstitution {
  const TimetableSubstitution({
    required this.id,
    required this.schoolId,
    required this.timetableId,
    required this.entryId,
    required this.originalTeacherId,
    required this.substituteTeacherId,
    required this.substituteTeacherName,
    required this.date,
    required this.reason,
    required this.status,
    this.createdAt,
  });

  final String id;
  final String schoolId;
  final String timetableId;
  final String entryId;
  final String originalTeacherId;
  final String substituteTeacherId;
  final String substituteTeacherName;
  final String date;
  final String reason;
  final String status;
  final String? createdAt;

  Map<String, dynamic> toJson() => {
        'id': id,
        'schoolId': schoolId,
        'timetableId': timetableId,
        'entryId': entryId,
        'originalTeacherId': originalTeacherId,
        'substituteTeacherId': substituteTeacherId,
        'substituteTeacherName': substituteTeacherName,
        'date': date,
        'reason': reason,
        'status': status,
        if (createdAt != null) 'createdAt': createdAt,
      };
}

class ExamTimetableEntry {
  const ExamTimetableEntry({
    required this.id,
    required this.schoolId,
    required this.examinationId,
    required this.classLabel,
    this.combinationCode,
    required this.subjectName,
    required this.date,
    required this.startTime,
    required this.endTime,
    required this.roomId,
    required this.roomName,
    required this.supervisorId,
    required this.supervisorName,
  });

  final String id;
  final String schoolId;
  final String examinationId;
  final String classLabel;
  final String? combinationCode;
  final String subjectName;
  final String date;
  final String startTime;
  final String endTime;
  final String roomId;
  final String roomName;
  final String supervisorId;
  final String supervisorName;

  Map<String, dynamic> toJson() => {
        'id': id,
        'schoolId': schoolId,
        'examinationId': examinationId,
        'classLabel': classLabel,
        if (combinationCode != null) 'combinationCode': combinationCode,
        'subjectName': subjectName,
        'date': date,
        'startTime': startTime,
        'endTime': endTime,
        'roomId': roomId,
        'roomName': roomName,
        'supervisorId': supervisorId,
        'supervisorName': supervisorName,
      };
}

class TimetableClash {
  const TimetableClash({
    required this.type,
    required this.message,
    required this.entryIds,
    this.dayOfWeek,
    this.periodNumber,
  });

  final String type;
  final String message;
  final List<String> entryIds;
  final String? dayOfWeek;
  final int? periodNumber;

  Map<String, dynamic> toJson() => {
        'type': type,
        'message': message,
        'entryIds': entryIds,
        if (dayOfWeek != null) 'dayOfWeek': dayOfWeek,
        if (periodNumber != null) 'periodNumber': periodNumber,
      };
}

/// Subject allocation for auto-generation.
class SubjectPeriodRequirement {
  const SubjectPeriodRequirement({
    required this.classId,
    required this.classLabel,
    this.streamId,
    this.combinationCode,
    required this.subjectId,
    required this.subjectName,
    required this.teacherId,
    required this.teacherName,
    required this.weeklyPeriods,
    this.requiresLab = false,
  });

  final String classId;
  final String classLabel;
  final String? streamId;
  final String? combinationCode;
  final String subjectId;
  final String subjectName;
  final String teacherId;
  final String teacherName;
  final int weeklyPeriods;
  final bool requiresLab;
}
