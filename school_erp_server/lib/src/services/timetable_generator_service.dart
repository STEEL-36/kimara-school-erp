import 'package:school_erp_server/src/models/timetable_engine.dart';
import 'package:school_erp_server/src/repositories/timetable_repository.dart';
import 'package:school_erp_server/src/services/timetable_clash_service.dart';

/// Greedy auto-scheduler respecting availability, labs, and weekly period quotas.
class TimetableGeneratorService {
  TimetableGeneratorService(this._repo, {TimetableClashService? clash})
      : _clash = clash ?? TimetableClashService();

  final TimetableRepository _repo;
  final TimetableClashService _clash;

  Future<List<TimetableEntry>> generate({
    required String timetableId,
    required String schoolId,
  }) async {
    final config = await _repo.getConfig(schoolId);
    if (config == null) throw StateError('Configure school timetable settings first');

    final timetable = await _repo.getTimetable(timetableId);
    if (timetable == null) throw StateError('Timetable not found');

    final requirements = await _repo.listRequirements(schoolId, timetableId);
    if (requirements.isEmpty) throw StateError('No subject allocations defined for this timetable');

    final periods = await _repo.listPeriods(timetableId);
    final teachingPeriods = periods.where((p) => p.type == PeriodType.teaching).toList();
    if (teachingPeriods.isEmpty) {
      throw StateError('Define teaching periods on the timetable first');
    }

    final classrooms = await _repo.listClassrooms(schoolId);
    final availability = await _repo.listAvailability(schoolId);
    final existing = await _repo.listEntries(timetableId);
    for (final e in existing) {
      await _repo.deleteEntry(e.id);
    }

    final generated = <TimetableEntry>[];
    final days = config.schoolDays;

    for (final req in requirements) {
      var placed = 0;
      var dayIndex = 0;
      var periodIndex = 0;

      while (placed < req.weeklyPeriods) {
        if (dayIndex >= days.length) dayIndex = 0;
        final day = days[dayIndex];
        final period = teachingPeriods[periodIndex % teachingPeriods.length];

        if (!_teacherAvailable(availability, req.teacherId, day, period.periodNumber)) {
          periodIndex++;
          if (periodIndex >= teachingPeriods.length) {
            periodIndex = 0;
            dayIndex++;
          }
          if (dayIndex >= days.length * 2) break;
          continue;
        }

        final room = _pickRoom(classrooms, req.requiresLab, generated, day, period.periodNumber);
        final entry = TimetableEntry(
          id: 'te-${DateTime.now().microsecondsSinceEpoch}-$placed',
          timetableId: timetableId,
          classId: req.classId,
          classLabel: req.classLabel,
          streamId: req.streamId,
          combinationCode: req.combinationCode,
          subjectId: req.subjectId,
          subjectName: req.subjectName,
          teacherId: req.teacherId,
          teacherName: req.teacherName,
          roomId: room.id,
          roomName: room.name,
          dayOfWeek: day,
          periodId: period.id,
          periodNumber: period.periodNumber,
          createdAt: DateTime.now().toUtc().toIso8601String(),
        );

        final clash = _clash.validateEntry(candidate: entry, existing: generated);
        if (clash == null) {
          generated.add(entry);
          await _repo.saveEntry(entry);
          placed++;
        }

        periodIndex++;
        if (periodIndex >= teachingPeriods.length) {
          periodIndex = 0;
          dayIndex++;
        }
      }
    }

    return generated;
  }

  bool _teacherAvailable(
    List<TeacherAvailability> rows,
    String teacherId,
    String day,
    int periodNumber,
  ) {
    final blocks = rows.where((r) => r.teacherId == teacherId && r.dayOfWeek == day && r.periodNumber == periodNumber);
    if (blocks.isEmpty) return true;
    return blocks.every((r) => r.available);
  }

  Classroom _pickRoom(
    List<Classroom> rooms,
    bool requiresLab,
    List<TimetableEntry> placed,
    String day,
    int periodNumber,
  ) {
    final preferred = requiresLab
        ? rooms.where((r) => r.type == ClassroomType.laboratory || r.type == ClassroomType.computerLab)
        : rooms.where((r) => r.type == ClassroomType.normal);

    for (final room in preferred.isEmpty ? rooms : preferred) {
      final busy = placed.any((e) => e.roomId == room.id && e.dayOfWeek == day && e.periodNumber == periodNumber);
      if (!busy) return room;
    }
    return rooms.first;
  }
}
