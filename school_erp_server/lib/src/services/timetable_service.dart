import 'package:school_erp_server/src/models/erp_role.dart';
import 'package:school_erp_server/src/models/timetable_engine.dart';
import 'package:school_erp_server/src/models/timetable_slot.dart';
import 'package:school_erp_server/src/repositories/academic_structure_repository.dart';
import 'package:school_erp_server/src/repositories/timetable_repository.dart';
import 'package:school_erp_server/src/services/timetable_clash_service.dart';
import 'package:school_erp_server/src/services/timetable_generator_service.dart';

class TimetableService {
  TimetableService(
    this._repo,
    this._academicRepo, {
    TimetableClashService? clashService,
    TimetableGeneratorService? generator,
  })  : _clash = clashService ?? TimetableClashService(),
        _generator = generator ?? TimetableGeneratorService(_repo, clash: clashService);

  final TimetableRepository _repo;
  final AcademicStructureRepository _academicRepo;
  final TimetableClashService _clash;
  final TimetableGeneratorService _generator;

  Future<Map<String, dynamic>> dashboard({
    required String schoolId,
    required ErpRole role,
  }) async {
    final timetables = await _repo.listTimetables(schoolId);
    final published = timetables.where((t) => t.status == TimetableStatus.published).length;
    final draft = timetables.where((t) => t.status == TimetableStatus.draft).length;
    final entries = await _repo.listEntriesForSchool(schoolId);
    final clashes = _clash.detect(entries: entries);

    final teacherLoads = <String, int>{};
    for (final e in entries) {
      teacherLoads[e.teacherName] = (teacherLoads[e.teacherName] ?? 0) + 1;
    }

    final roomUse = <String, int>{};
    for (final e in entries) {
      roomUse[e.roomName] = (roomUse[e.roomName] ?? 0) + 1;
    }

    return {
      'activeTimetables': timetables.length,
      'publishedCount': published,
      'draftCount': draft,
      'clashCount': clashes.length,
      'unassignedSubjects': draft > 0 ? 2 : 0,
      'teacherWorkload': teacherLoads.entries
          .map((e) => {'teacher': e.key, 'periodsPerWeek': e.value})
          .toList(),
      'roomUtilization': roomUse.entries.map((e) => {'room': e.key, 'periods': e.value}).toList(),
      'canPublish': role == ErpRole.academicMaster || role == ErpRole.headmaster || role == ErpRole.administration,
      'canApprove': role == ErpRole.headmaster || role == ErpRole.administration,
    };
  }

  Future<TimetableConfig?> getConfig(String schoolId) => _repo.getConfig(schoolId);

  Future<TimetableConfig> saveConfig(String schoolId, Map<String, dynamic> body) async {
    final config = TimetableConfig(
      schoolId: schoolId,
      schoolDays: (body['schoolDays'] as List<dynamic>? ?? ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday'])
          .map((e) => '$e')
          .toList(),
      periodsPerDay: (body['periodsPerDay'] as num?)?.toInt() ?? 8,
      periodDurationMinutes: (body['periodDurationMinutes'] as num?)?.toInt() ?? 40,
      breakAfterPeriods: (body['breakAfterPeriods'] as List<dynamic>? ?? [2, 5]).map((e) => (e as num).toInt()).toList(),
      lunchAfterPeriod: (body['lunchAfterPeriod'] as num?)?.toInt() ?? 4,
      assemblyPeriod: (body['assemblyPeriod'] as num?)?.toInt() ?? 1,
      includeSaturday: body['includeSaturday'] as bool? ?? false,
    );
    return _repo.saveConfig(config);
  }

  Future<List<Map<String, dynamic>>> listClassrooms(String schoolId) async {
    final rooms = await _repo.listClassrooms(schoolId);
    return rooms.map((r) => r.toJson()).toList();
  }

  Future<Map<String, dynamic>> createClassroom(String schoolId, Map<String, dynamic> body) async {
    final room = Classroom(
      id: body['id'] as String? ?? 'room-${DateTime.now().millisecondsSinceEpoch}',
      schoolId: schoolId,
      name: body['name'] as String? ?? '',
      type: ClassroomType.fromRaw(body['type'] as String?),
      capacity: (body['capacity'] as num?)?.toInt() ?? 40,
    );
    return (await _repo.saveClassroom(room)).toJson();
  }

  Future<List<Map<String, dynamic>>> listTimetables(String schoolId, {String? status}) async {
    final items = await _repo.listTimetables(schoolId, status: status);
    return items.map((t) => t.toJson()).toList();
  }

  /// Flat published entries for legacy `/api/v1/academics/timetables` consumers.
  Future<List<Map<String, dynamic>>> listPublishedEntryMaps(String schoolId) async {
    final entries = await _repo.listEntriesForSchool(schoolId, status: 'PUBLISHED');
    return entries
        .map(
          (e) => {
            'id': e.id,
            'className': e.classLabel,
            'streamName': e.streamLabel,
            'subject': e.subjectName,
            'dayOfWeek': e.dayOfWeek,
            'teacherName': e.teacherName,
            'periodNumber': e.periodNumber,
            'roomName': e.roomName,
            'source': 'timetable-engine',
          },
        )
        .toList();
  }

  Future<Map<String, dynamic>> createTimetable(String schoolId, Map<String, dynamic> body) async {
    final id = body['id'] as String? ?? 'tt-${DateTime.now().millisecondsSinceEpoch}';
    final tt = Timetable(
      id: id,
      schoolId: schoolId,
      academicYearId: body['academicYearId'] as String? ?? 'ay-2025',
      termId: body['termId'] as String? ?? 'term-2025-2',
      name: body['name'] as String? ?? 'Timetable',
      status: TimetableStatus.draft,
      combinationCode: body['combinationCode'] as String?,
      classId: body['classId'] as String?,
      streamId: body['streamId'] as String?,
      createdAt: DateTime.now().toUtc().toIso8601String(),
    );
    await _repo.saveTimetable(tt);
    await _ensureDefaultPeriods(tt, schoolId);
    return tt.toJson();
  }

  Future<Map<String, dynamic>> getTimetableDetail(String timetableId) async {
    final tt = await _repo.getTimetable(timetableId);
    if (tt == null) throw StateError('Timetable not found');
    final periods = await _repo.listPeriods(timetableId);
    final entries = await _repo.listEntries(timetableId);
    final clashes = _clash.detect(entries: entries);
    return {
      ...tt.toJson(),
      'periods': periods.map((p) => p.toJson()).toList(),
      'entries': entries.map((e) => e.toJson()).toList(),
      'clashes': clashes.map((c) => c.toJson()).toList(),
    };
  }

  Future<Map<String, dynamic>> saveEntry(
    String timetableId,
    Map<String, dynamic> body, {
    String? excludeEntryId,
  }) async {
    final tt = await _repo.getTimetable(timetableId);
    if (tt == null) throw StateError('Timetable not found');
    if (tt.status == TimetableStatus.published) {
      throw StateError('Cannot edit published timetable');
    }

    final entry = TimetableEntry(
      id: body['id'] as String? ?? 'te-${DateTime.now().millisecondsSinceEpoch}',
      timetableId: timetableId,
      classId: body['classId'] as String? ?? '',
      classLabel: body['classLabel'] as String? ?? '',
      streamId: body['streamId'] as String?,
      streamLabel: body['streamLabel'] as String?,
      combinationCode: body['combinationCode'] as String?,
      subjectId: body['subjectId'] as String? ?? '',
      subjectName: body['subjectName'] as String? ?? '',
      teacherId: body['teacherId'] as String? ?? '',
      teacherName: body['teacherName'] as String? ?? '',
      roomId: body['roomId'] as String? ?? '',
      roomName: body['roomName'] as String? ?? '',
      dayOfWeek: body['dayOfWeek'] as String? ?? 'Monday',
      periodId: body['periodId'] as String? ?? '',
      periodNumber: (body['periodNumber'] as num?)?.toInt() ?? 1,
      createdAt: DateTime.now().toUtc().toIso8601String(),
    );

    final existing = await _repo.listEntries(timetableId);
    final clash = _clash.validateEntry(
      candidate: entry,
      existing: existing,
      excludeEntryId: excludeEntryId ?? body['id'] as String?,
    );
    if (clash != null) {
      throw StateError(clash.message);
    }

    final saved = await _repo.saveEntry(entry);
    return saved.toJson();
  }

  Future<bool> deleteEntry(String entryId) => _repo.deleteEntry(entryId);

  Future<List<Map<String, dynamic>>> detectClashes(String timetableId) async {
    final entries = await _repo.listEntries(timetableId);
    return _clash.detect(entries: entries).map((c) => c.toJson()).toList();
  }

  Future<List<Map<String, dynamic>>> generateTimetable(String schoolId, String timetableId) async {
    final entries = await _generator.generate(timetableId: timetableId, schoolId: schoolId);
    return entries.map((e) => e.toJson()).toList();
  }

  Future<Map<String, dynamic>> submitForReview({
    required String timetableId,
    required String actorUserId,
    required String actorRole,
    required String schoolId,
  }) async {
    final clashes = await detectClashes(timetableId);
    if (clashes.isNotEmpty) {
      throw StateError('Resolve ${clashes.length} clash(es) before submitting');
    }
    final tt = await _repo.getTimetable(timetableId);
    if (tt == null) throw StateError('Timetable not found');
    final updated = tt.copyWith(
      status: TimetableStatus.pendingReview,
      updatedAt: DateTime.now().toUtc().toIso8601String(),
    );
    await _repo.saveTimetable(updated);
    await _repo.recordAudit(
      schoolId: schoolId,
      actorUserId: actorUserId,
      actorRole: actorRole,
      action: 'SUBMIT_REVIEW',
      detail: 'Submitted ${tt.name} for Academic Master review',
    );
    return updated.toJson();
  }

  Future<Map<String, dynamic>> headmasterApprove({
    required String timetableId,
    required String actorUserId,
    required String actorRole,
    required String schoolId,
  }) async {
    final tt = await _repo.getTimetable(timetableId);
    if (tt == null) throw StateError('Timetable not found');
    final updated = tt.copyWith(
      status: TimetableStatus.pendingHeadmaster,
      updatedAt: DateTime.now().toUtc().toIso8601String(),
    );
    await _repo.saveTimetable(updated);
    await _repo.recordAudit(
      schoolId: schoolId,
      actorUserId: actorUserId,
      actorRole: actorRole,
      action: 'AM_APPROVED',
      detail: 'Academic Master approved ${tt.name}',
    );
    return updated.toJson();
  }

  Future<Map<String, dynamic>> publish({
    required String timetableId,
    required String actorUserId,
    required String actorRole,
    required String schoolId,
  }) async {
    final clashes = await detectClashes(timetableId);
    if (clashes.isNotEmpty) {
      throw StateError('Resolve clashes before publishing');
    }
    final tt = await _repo.getTimetable(timetableId);
    if (tt == null) throw StateError('Timetable not found');
    final now = DateTime.now().toUtc().toIso8601String();
    final updated = tt.copyWith(
      status: TimetableStatus.published,
      updatedAt: now,
      publishedAt: now,
    );
    await _repo.saveTimetable(updated);
    await _syncLegacySlots(timetableId);
    await _repo.recordAudit(
      schoolId: schoolId,
      actorUserId: actorUserId,
      actorRole: actorRole,
      action: 'PUBLISH',
      detail: 'Published ${tt.name}',
    );
    return updated.toJson();
  }

  Future<Map<String, dynamic>> teacherTimetable({
    required String schoolId,
    required String teacherId,
    String? teacherName,
  }) async {
    final entries = await _repo.listEntriesForSchool(schoolId, status: 'PUBLISHED');
    final mine = entries.where((e) => e.teacherId == teacherId || (teacherName != null && e.teacherName == teacherName));
    return _groupByDay(mine.toList());
  }

  Future<Map<String, dynamic>> classTimetable({
    required String schoolId,
    required String classId,
    String? streamId,
    String? combinationCode,
  }) async {
    final entries = await _repo.listEntriesForSchool(schoolId, status: 'PUBLISHED');
    final filtered = entries.where((e) {
      if (e.classId != classId) return false;
      if (streamId != null && e.streamId != streamId) return false;
      if (combinationCode != null && e.combinationCode != combinationCode) return false;
      return true;
    });
    return _groupByDay(filtered.toList());
  }

  Future<Map<String, dynamic>> roomSchedule(String schoolId, String roomId) async {
    final entries = await _repo.listEntriesForSchool(schoolId);
    final filtered = entries.where((e) => e.roomId == roomId);
    return _groupByDay(filtered.toList());
  }

  /// Current period context for attendance integration.
  Future<Map<String, dynamic>?> attendanceContext({
    required String schoolId,
    required String classId,
    String? streamId,
    String dayOfWeek = '',
    int? periodNumber,
  }) async {
    final day = dayOfWeek.isEmpty ? _currentDayName() : dayOfWeek;
    final period = periodNumber ?? _estimateCurrentPeriod();
    final entries = await _repo.listEntriesForSchool(schoolId, status: 'PUBLISHED');
    final match = entries.where((e) {
      if (e.classId != classId) return false;
      if (streamId != null && e.streamId != streamId) return false;
      return e.dayOfWeek == day && e.periodNumber == period;
    }).firstOrNull;
    if (match == null) return null;
    return {
      'subjectId': match.subjectId,
      'subjectName': match.subjectName,
      'teacherId': match.teacherId,
      'teacherName': match.teacherName,
      'periodNumber': match.periodNumber,
      'roomName': match.roomName,
      'dayOfWeek': match.dayOfWeek,
    };
  }

  Future<Map<String, dynamic>> assignSubstitution({
    required String schoolId,
    required Map<String, dynamic> body,
    required String actorUserId,
    required String actorRole,
  }) async {
    final sub = TimetableSubstitution(
      id: 'sub-${DateTime.now().millisecondsSinceEpoch}',
      schoolId: schoolId,
      timetableId: body['timetableId'] as String? ?? '',
      entryId: body['entryId'] as String? ?? '',
      originalTeacherId: body['originalTeacherId'] as String? ?? '',
      substituteTeacherId: body['substituteTeacherId'] as String? ?? '',
      substituteTeacherName: body['substituteTeacherName'] as String? ?? '',
      date: body['date'] as String? ?? DateTime.now().toIso8601String().substring(0, 10),
      reason: body['reason'] as String? ?? 'Absent',
      status: 'ACTIVE',
      createdAt: DateTime.now().toUtc().toIso8601String(),
    );
    await _repo.saveSubstitution(sub);

    final entry = await _repo.getEntry(sub.entryId);
    if (entry != null) {
      await _repo.saveEntry(entry.copyWith(
        teacherId: sub.substituteTeacherId,
        teacherName: sub.substituteTeacherName,
        updatedAt: DateTime.now().toUtc().toIso8601String(),
      ));
    }

    await _repo.recordAudit(
      schoolId: schoolId,
      actorUserId: actorUserId,
      actorRole: actorRole,
      action: 'SUBSTITUTION',
      detail: 'Substitution for ${sub.entryId}',
    );
    return sub.toJson();
  }

  Future<List<Map<String, dynamic>>> listSubstitutions(String schoolId, {String? date}) async {
    final items = await _repo.listSubstitutions(schoolId, date: date);
    return items.map((s) => s.toJson()).toList();
  }

  Future<List<Map<String, dynamic>>> saveExamEntry(String schoolId, Map<String, dynamic> body) async {
    final entry = ExamTimetableEntry(
      id: body['id'] as String? ?? 'exam-te-${DateTime.now().millisecondsSinceEpoch}',
      schoolId: schoolId,
      examinationId: body['examinationId'] as String? ?? '',
      classLabel: body['classLabel'] as String? ?? '',
      combinationCode: body['combinationCode'] as String?,
      subjectName: body['subjectName'] as String? ?? '',
      date: body['date'] as String? ?? '',
      startTime: body['startTime'] as String? ?? '08:00',
      endTime: body['endTime'] as String? ?? '10:30',
      roomId: body['roomId'] as String? ?? '',
      roomName: body['roomName'] as String? ?? '',
      supervisorId: body['supervisorId'] as String? ?? '',
      supervisorName: body['supervisorName'] as String? ?? '',
    );
    final all = await _repo.listExamEntries(schoolId, examinationId: entry.examinationId);
    final clashes = _clash.detect(entries: const [], examEntries: [...all, entry]);
    if (clashes.isNotEmpty) throw StateError(clashes.first.message);
    return [(await _repo.saveExamEntry(entry)).toJson()];
  }

  Future<List<Map<String, dynamic>>> listExamTimetable(String schoolId, String examinationId) async {
    final items = await _repo.listExamEntries(schoolId, examinationId: examinationId);
    return items.map((e) => e.toJson()).toList();
  }

  Future<Map<String, dynamic>> reports({
    required String schoolId,
    required String reportType,
    String? timetableId,
    String? teacherId,
    String? classId,
  }) async {
    final entries = timetableId != null
        ? await _repo.listEntries(timetableId)
        : await _repo.listEntriesForSchool(schoolId);

    switch (reportType) {
      case 'teacher':
        final filtered = teacherId != null ? entries.where((e) => e.teacherId == teacherId) : entries;
        return {'reportType': 'teacher', 'items': filtered.map((e) => e.toJson()).toList()};
      case 'room':
        return {'reportType': 'room', 'items': entries.map((e) => {'room': e.roomName, ...e.toJson()}).toList()};
      case 'clashes':
        return {
          'reportType': 'clashes',
          'items': _clash.detect(entries: entries).map((c) => c.toJson()).toList(),
        };
      case 'class':
      default:
        final filtered = classId != null ? entries.where((e) => e.classId == classId) : entries;
        return {'reportType': 'class', 'items': filtered.map((e) => e.toJson()).toList()};
    }
  }

  Future<List<Map<String, dynamic>>> auditLog(String schoolId) => _repo.listAudit(schoolId);

  Future<void> _ensureDefaultPeriods(Timetable tt, String schoolId) async {
    final config = await _repo.getConfig(schoolId);
    final count = config?.periodsPerDay ?? 8;
    for (var p = 1; p <= count; p++) {
      PeriodType type = PeriodType.teaching;
      if (config != null) {
        if (p == config.assemblyPeriod) type = PeriodType.assembly;
        if (p == config.lunchAfterPeriod) type = PeriodType.lunch;
        if (config.breakAfterPeriods.contains(p)) type = PeriodType.breakPeriod;
      }
      await _repo.savePeriod(TimetablePeriod(
        id: 'per-${tt.id}-$p',
        timetableId: tt.id,
        periodNumber: p,
        startTime: '${(7 + p).toString().padLeft(2, '0')}:00',
        endTime: '${(7 + p).toString().padLeft(2, '0')}:40',
        type: type,
      ));
    }
  }

  Future<void> _syncLegacySlots(String timetableId) async {
    final entries = await _repo.listEntries(timetableId);
    for (final e in entries) {
      await _academicRepo.saveTimetableSlot(TimetableSlot(
        id: 'legacy-${e.id}',
        className: e.streamLabel != null ? '${e.classLabel} ${e.streamLabel}' : e.classLabel,
        day: e.dayOfWeek,
        period: e.periodNumber,
        subject: e.subjectName,
        teacher: e.teacherName,
        room: e.roomName,
        status: 'PUBLISHED',
      ));
    }
  }

  Map<String, dynamic> _groupByDay(List<TimetableEntry> entries) {
    final byDay = <String, List<Map<String, dynamic>>>{};
    for (final e in entries) {
      byDay.putIfAbsent(e.dayOfWeek, () => []).add(e.toJson());
    }
    for (final list in byDay.values) {
      list.sort((a, b) => (a['periodNumber'] as int).compareTo(b['periodNumber'] as int));
    }
    return {'days': byDay, 'totalPeriods': entries.length};
  }

  String _currentDayName() {
    const names = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
    return names[DateTime.now().weekday - 1];
  }

  int _estimateCurrentPeriod() {
    final hour = DateTime.now().hour;
    if (hour < 8) return 1;
    return (hour - 7).clamp(1, 8);
  }
}
