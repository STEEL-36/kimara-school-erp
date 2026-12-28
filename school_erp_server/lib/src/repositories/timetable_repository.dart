import 'package:school_erp_server/src/models/timetable_engine.dart';

abstract class TimetableRepository {
  Future<TimetableConfig?> getConfig(String schoolId);
  Future<TimetableConfig> saveConfig(TimetableConfig config);

  Future<List<Classroom>> listClassrooms(String schoolId);
  Future<Classroom> saveClassroom(Classroom room);

  Future<List<Timetable>> listTimetables(String schoolId, {String? status});
  Future<Timetable?> getTimetable(String id);
  Future<Timetable> saveTimetable(Timetable timetable);

  Future<List<TimetablePeriod>> listPeriods(String timetableId);
  Future<TimetablePeriod> savePeriod(TimetablePeriod period);

  Future<List<TimetableEntry>> listEntries(String timetableId);
  Future<TimetableEntry?> getEntry(String id);
  Future<TimetableEntry> saveEntry(TimetableEntry entry);
  Future<bool> deleteEntry(String id);
  Future<List<TimetableEntry>> listEntriesForSchool(String schoolId, {String? status});

  Future<List<TeacherAvailability>> listAvailability(String schoolId, {String? teacherId});
  Future<TeacherAvailability> saveAvailability(TeacherAvailability row);

  Future<List<TimetableSubstitution>> listSubstitutions(String schoolId, {String? date});
  Future<TimetableSubstitution> saveSubstitution(TimetableSubstitution sub);

  Future<List<ExamTimetableEntry>> listExamEntries(String schoolId, {String? examinationId});
  Future<ExamTimetableEntry> saveExamEntry(ExamTimetableEntry entry);

  Future<List<SubjectPeriodRequirement>> listRequirements(String schoolId, String timetableId);
  Future<SubjectPeriodRequirement> saveRequirement({
    required String schoolId,
    required String timetableId,
    required SubjectPeriodRequirement requirement,
  });

  Future<void> recordAudit({
    required String schoolId,
    required String actorUserId,
    required String actorRole,
    required String action,
    required String detail,
    Map<String, dynamic>? metadata,
  });

  Future<List<Map<String, dynamic>>> listAudit(String schoolId, {int limit = 100});
}

class InMemoryTimetableRepository implements TimetableRepository {
  static final shared = InMemoryTimetableRepository._();
  InMemoryTimetableRepository._();
  factory InMemoryTimetableRepository.test() => InMemoryTimetableRepository._();

  final _configs = <String, TimetableConfig>{};
  final _classrooms = <String, Classroom>{};
  final _timetables = <String, Timetable>{};
  final _periods = <String, TimetablePeriod>{};
  final _entries = <String, TimetableEntry>{};
  final _availability = <String, TeacherAvailability>{};
  final _substitutions = <String, TimetableSubstitution>{};
  final _examEntries = <String, ExamTimetableEntry>{};
  final _requirements = <String, List<SubjectPeriodRequirement>>{};
  final _audit = <Map<String, dynamic>>[];

  static void seedDemo() {
    final repo = shared;
    if (repo._timetables.isNotEmpty) return;
    const schoolId = 'sch-1';

    repo._configs[schoolId] = const TimetableConfig(
      schoolId: schoolId,
      schoolDays: ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday'],
      periodsPerDay: 8,
      periodDurationMinutes: 40,
      breakAfterPeriods: [2, 5],
      lunchAfterPeriod: 4,
      assemblyPeriod: 1,
    );

    for (final r in [
      ('room-1', 'Room 12', ClassroomType.normal, 45),
      ('room-2', 'Science Lab', ClassroomType.laboratory, 30),
      ('room-3', 'Computer Lab', ClassroomType.computerLab, 25),
      ('room-4', 'Main Hall', ClassroomType.hall, 200),
    ]) {
      repo._classrooms[r.$1] = Classroom(id: r.$1, schoolId: schoolId, name: r.$2, type: r.$3, capacity: r.$4);
    }

    final tt = Timetable(
      id: 'tt-form3a-2025',
      schoolId: schoolId,
      academicYearId: 'ay-2025',
      termId: 'term-2025-2',
      name: 'Form III A — Term II 2025',
      status: TimetableStatus.draft,
      classId: 'cls-form3',
      streamId: 'stream-a',
      createdAt: DateTime.now().toUtc().toIso8601String(),
    );
    repo._timetables[tt.id] = tt;

    for (var p = 1; p <= 8; p++) {
      final period = TimetablePeriod(
        id: 'per-${tt.id}-$p',
        timetableId: tt.id,
        periodNumber: p,
        startTime: '${(7 + p).toString().padLeft(2, '0')}:00',
        endTime: '${(7 + p).toString().padLeft(2, '0')}:40',
        type: p == 1
            ? PeriodType.assembly
            : p == 4
                ? PeriodType.lunch
                : PeriodType.teaching,
      );
      repo._periods[period.id] = period;
    }

    repo._requirements[tt.id] = [
      const SubjectPeriodRequirement(
        classId: 'cls-form3',
        classLabel: 'Form III A',
        streamId: 'stream-a',
        subjectId: 'sub-math',
        subjectName: 'Mathematics',
        teacherId: 'tch-1',
        teacherName: 'Mr. Mwangi',
        weeklyPeriods: 5,
      ),
      const SubjectPeriodRequirement(
        classId: 'cls-form3',
        classLabel: 'Form III A',
        streamId: 'stream-a',
        subjectId: 'sub-phy',
        subjectName: 'Physics',
        teacherId: 'tch-2',
        teacherName: 'Ms. Njau',
        weeklyPeriods: 4,
        requiresLab: true,
      ),
      const SubjectPeriodRequirement(
        classId: 'cls-form3',
        classLabel: 'Form III A',
        streamId: 'stream-a',
        subjectId: 'sub-chem',
        subjectName: 'Chemistry',
        teacherId: 'tch-3',
        teacherName: 'Dr. Kimaro',
        weeklyPeriods: 4,
        requiresLab: true,
      ),
    ];

    final pcm = Timetable(
      id: 'tt-pcm-2025',
      schoolId: schoolId,
      academicYearId: 'ay-2025',
      termId: 'term-2025-2',
      name: 'Form V PCM Combination',
      status: TimetableStatus.draft,
      combinationCode: 'PCM',
      createdAt: DateTime.now().toUtc().toIso8601String(),
    );
    repo._timetables[pcm.id] = pcm;
    repo._requirements[pcm.id] = [
      const SubjectPeriodRequirement(
        classId: 'cls-form5',
        classLabel: 'Form V',
        combinationCode: 'PCM',
        subjectId: 'sub-phy',
        subjectName: 'Physics',
        teacherId: 'tch-2',
        teacherName: 'Ms. Njau',
        weeklyPeriods: 6,
        requiresLab: true,
      ),
      const SubjectPeriodRequirement(
        classId: 'cls-form5',
        classLabel: 'Form V',
        combinationCode: 'PCM',
        subjectId: 'sub-chem',
        subjectName: 'Chemistry',
        teacherId: 'tch-3',
        teacherName: 'Dr. Kimaro',
        weeklyPeriods: 6,
        requiresLab: true,
      ),
      const SubjectPeriodRequirement(
        classId: 'cls-form5',
        classLabel: 'Form V',
        combinationCode: 'PCM',
        subjectId: 'sub-math',
        subjectName: 'Advanced Mathematics',
        teacherId: 'tch-1',
        teacherName: 'Mr. Mwangi',
        weeklyPeriods: 8,
      ),
    ];
  }

  @override
  Future<TimetableConfig?> getConfig(String schoolId) async => _configs[schoolId];

  @override
  Future<TimetableConfig> saveConfig(TimetableConfig config) async {
    _configs[config.schoolId] = config;
    return config;
  }

  @override
  Future<List<Classroom>> listClassrooms(String schoolId) async =>
      _classrooms.values.where((c) => c.schoolId == schoolId).toList();

  @override
  Future<Classroom> saveClassroom(Classroom room) async {
    _classrooms[room.id] = room;
    return room;
  }

  @override
  Future<List<Timetable>> listTimetables(String schoolId, {String? status}) async {
    return _timetables.values.where((t) {
      if (t.schoolId != schoolId) return false;
      if (status != null && t.status.wire != status) return false;
      return true;
    }).toList();
  }

  @override
  Future<Timetable?> getTimetable(String id) async => _timetables[id];

  @override
  Future<Timetable> saveTimetable(Timetable timetable) async {
    _timetables[timetable.id] = timetable;
    return timetable;
  }

  @override
  Future<List<TimetablePeriod>> listPeriods(String timetableId) async =>
      _periods.values.where((p) => p.timetableId == timetableId).toList()
        ..sort((a, b) => a.periodNumber.compareTo(b.periodNumber));

  @override
  Future<TimetablePeriod> savePeriod(TimetablePeriod period) async {
    _periods[period.id] = period;
    return period;
  }

  @override
  Future<List<TimetableEntry>> listEntries(String timetableId) async =>
      _entries.values.where((e) => e.timetableId == timetableId).toList();

  @override
  Future<TimetableEntry?> getEntry(String id) async => _entries[id];

  @override
  Future<TimetableEntry> saveEntry(TimetableEntry entry) async {
    _entries[entry.id] = entry;
    return entry;
  }

  @override
  Future<bool> deleteEntry(String id) async => _entries.remove(id) != null;

  @override
  Future<List<TimetableEntry>> listEntriesForSchool(String schoolId, {String? status}) async {
    final ttIds = _timetables.values
        .where((t) => t.schoolId == schoolId && (status == null || t.status.wire == status))
        .map((t) => t.id)
        .toSet();
    return _entries.values.where((e) => ttIds.contains(e.timetableId)).toList();
  }

  @override
  Future<List<TeacherAvailability>> listAvailability(String schoolId, {String? teacherId}) async {
    return _availability.values.where((a) {
      if (a.schoolId != schoolId) return false;
      if (teacherId != null && a.teacherId != teacherId) return false;
      return true;
    }).toList();
  }

  @override
  Future<TeacherAvailability> saveAvailability(TeacherAvailability row) async {
    _availability[row.id] = row;
    return row;
  }

  @override
  Future<List<TimetableSubstitution>> listSubstitutions(String schoolId, {String? date}) async {
    return _substitutions.values.where((s) {
      if (s.schoolId != schoolId) return false;
      if (date != null && s.date != date) return false;
      return true;
    }).toList();
  }

  @override
  Future<TimetableSubstitution> saveSubstitution(TimetableSubstitution sub) async {
    _substitutions[sub.id] = sub;
    return sub;
  }

  @override
  Future<List<ExamTimetableEntry>> listExamEntries(String schoolId, {String? examinationId}) async {
    return _examEntries.values.where((e) {
      if (e.schoolId != schoolId) return false;
      if (examinationId != null && e.examinationId != examinationId) return false;
      return true;
    }).toList();
  }

  @override
  Future<ExamTimetableEntry> saveExamEntry(ExamTimetableEntry entry) async {
    _examEntries[entry.id] = entry;
    return entry;
  }

  @override
  Future<List<SubjectPeriodRequirement>> listRequirements(String schoolId, String timetableId) async =>
      _requirements[timetableId] ?? [];

  @override
  Future<SubjectPeriodRequirement> saveRequirement({
    required String schoolId,
    required String timetableId,
    required SubjectPeriodRequirement requirement,
  }) async {
    final list = _requirements.putIfAbsent(timetableId, () => []);
    list.removeWhere((r) =>
        r.classId == requirement.classId &&
        (r.streamId ?? '') == (requirement.streamId ?? '') &&
        r.subjectId == requirement.subjectId);
    list.add(requirement);
    return requirement;
  }

  @override
  Future<void> recordAudit({
    required String schoolId,
    required String actorUserId,
    required String actorRole,
    required String action,
    required String detail,
    Map<String, dynamic>? metadata,
  }) async {
    _audit.insert(0, {
      'schoolId': schoolId,
      'actorUserId': actorUserId,
      'actorRole': actorRole,
      'action': action,
      'detail': detail,
      'metadata': metadata ?? {},
      'createdAt': DateTime.now().toUtc().toIso8601String(),
    });
  }

  @override
  Future<List<Map<String, dynamic>>> listAudit(String schoolId, {int limit = 100}) async =>
      _audit.where((e) => e['schoolId'] == schoolId).take(limit).toList();
}
