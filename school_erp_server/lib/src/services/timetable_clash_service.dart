import 'package:school_erp_server/src/models/timetable_engine.dart';

/// Detects teacher, room, class, and combination scheduling clashes.
class TimetableClashService {
  List<TimetableClash> detect({
    required List<TimetableEntry> entries,
    List<ExamTimetableEntry> examEntries = const [],
  }) {
    final clashes = <TimetableClash>[];
    clashes.addAll(_detectEntryClashes(entries));
    clashes.addAll(_detectExamClashes(examEntries));
    return clashes;
  }

  /// Returns null if safe; otherwise clash description.
  TimetableClash? validateEntry({
    required TimetableEntry candidate,
    required List<TimetableEntry> existing,
    String? excludeEntryId,
  }) {
    final others = existing.where((e) => e.id != excludeEntryId && e.id != candidate.id).toList();
    final all = [...others, candidate];
    final clashes = _detectEntryClashes(all);
    for (final c in clashes) {
      if (c.entryIds.contains(candidate.id)) return c;
    }
    return null;
  }

  List<TimetableClash> _detectEntryClashes(List<TimetableEntry> entries) {
    final clashes = <TimetableClash>[];
    for (var i = 0; i < entries.length; i++) {
      for (var j = i + 1; j < entries.length; j++) {
        final a = entries[i];
        final b = entries[j];
        if (a.dayOfWeek != b.dayOfWeek || a.periodNumber != b.periodNumber) continue;

        if (a.teacherId == b.teacherId) {
          clashes.add(TimetableClash(
            type: 'TEACHER_CLASH',
            message:
                '${a.teacherName} double-booked: ${a.classLabel} ${a.subjectName} and ${b.classLabel} ${b.subjectName} on ${a.dayOfWeek} period ${a.periodNumber}',
            entryIds: [a.id, b.id],
            dayOfWeek: a.dayOfWeek,
            periodNumber: a.periodNumber,
          ));
        }

        if (a.roomId == b.roomId) {
          clashes.add(TimetableClash(
            type: 'ROOM_CLASH',
            message:
                '${a.roomName} double-booked on ${a.dayOfWeek} period ${a.periodNumber} (${a.classLabel} vs ${b.classLabel})',
            entryIds: [a.id, b.id],
            dayOfWeek: a.dayOfWeek,
            periodNumber: a.periodNumber,
          ));
        }

        final sameClass = a.classId == b.classId && (a.streamId ?? '') == (b.streamId ?? '');
        if (sameClass) {
          clashes.add(TimetableClash(
            type: 'CLASS_CLASH',
            message:
                '${a.classLabel} has ${a.subjectName} and ${b.subjectName} at the same time on ${a.dayOfWeek} period ${a.periodNumber}',
            entryIds: [a.id, b.id],
            dayOfWeek: a.dayOfWeek,
            periodNumber: a.periodNumber,
          ));
        }

        final comboA = a.combinationCode;
        final comboB = b.combinationCode;
        if (comboA != null &&
            comboB != null &&
            comboA == comboB &&
            a.classId == b.classId &&
            a.subjectId != b.subjectId) {
          clashes.add(TimetableClash(
            type: 'COMBINATION_CLASH',
            message:
                '$comboA students cannot take ${a.subjectName} and ${b.subjectName} simultaneously (${a.dayOfWeek} P${a.periodNumber})',
            entryIds: [a.id, b.id],
            dayOfWeek: a.dayOfWeek,
            periodNumber: a.periodNumber,
          ));
        }
      }
    }
    return clashes;
  }

  List<TimetableClash> _detectExamClashes(List<ExamTimetableEntry> entries) {
    final clashes = <TimetableClash>[];
    for (var i = 0; i < entries.length; i++) {
      for (var j = i + 1; j < entries.length; j++) {
        final a = entries[i];
        final b = entries[j];
        if (a.date != b.date) continue;
        if (a.startTime != b.startTime) continue;

        if (a.classLabel == b.classLabel && a.combinationCode == b.combinationCode) {
          clashes.add(TimetableClash(
            type: 'STUDENT_EXAM_CLASH',
            message: '${a.classLabel} has overlapping exams: ${a.subjectName} and ${b.subjectName}',
            entryIds: [a.id, b.id],
          ));
        }
        if (a.roomId == b.roomId) {
          clashes.add(TimetableClash(
            type: 'EXAM_ROOM_CLASH',
            message: '${a.roomName} double-booked for exams on ${a.date}',
            entryIds: [a.id, b.id],
          ));
        }
        if (a.supervisorId == b.supervisorId) {
          clashes.add(TimetableClash(
            type: 'SUPERVISOR_CLASH',
            message: '${a.supervisorName} supervising two exams at ${a.startTime}',
            entryIds: [a.id, b.id],
          ));
        }
      }
    }
    return clashes;
  }
}
