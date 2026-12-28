import 'dart:convert';

import 'package:school_erp_server/src/database/mysql_database.dart';
import 'package:school_erp_server/src/models/timetable_engine.dart';
import 'package:school_erp_server/src/repositories/timetable_repository.dart';

class MysqlTimetableRepository implements TimetableRepository {
  MysqlTimetableRepository(this._db);
  final MysqlDatabase _db;

  @override
  Future<TimetableConfig?> getConfig(String schoolId) async {
    final conn = await _db.connection();
    final result = await conn.execute(
      'SELECT * FROM timetable_config WHERE school_id = :schoolId',
      {'schoolId': schoolId},
    );
    if (result.rows.isEmpty) return null;
    final d = result.rows.first.assoc();
    final days = jsonDecode(d['school_days']?.toString() ?? '[]') as List;
    final breaks = jsonDecode(d['break_after_periods']?.toString() ?? '[2]') as List;
    return TimetableConfig(
      schoolId: schoolId,
      schoolDays: days.map((e) => e.toString()).toList(),
      periodsPerDay: int.tryParse('${d['periods_per_day']}') ?? 8,
      periodDurationMinutes: int.tryParse('${d['period_duration_minutes']}') ?? 40,
      breakAfterPeriods: breaks.map((e) => int.tryParse('$e') ?? 0).toList(),
      lunchAfterPeriod: int.tryParse('${d['lunch_after_period']}') ?? 4,
      assemblyPeriod: int.tryParse('${d['assembly_period']}') ?? 1,
      includeSaturday: (d['include_saturday'] ?? 0).toString() == '1',
    );
  }

  @override
  Future<TimetableConfig> saveConfig(TimetableConfig config) async {
    final conn = await _db.connection();
    await conn.execute(
      '''
      INSERT INTO timetable_config (
        school_id, school_days, periods_per_day, period_duration_minutes,
        break_after_periods, lunch_after_period, assembly_period, include_saturday
      ) VALUES (
        :schoolId, :days, :ppd, :dur, :breaks, :lunch, :assembly, :sat
      )
      ON DUPLICATE KEY UPDATE
        school_days = VALUES(school_days), periods_per_day = VALUES(periods_per_day),
        period_duration_minutes = VALUES(period_duration_minutes),
        break_after_periods = VALUES(break_after_periods), lunch_after_period = VALUES(lunch_after_period),
        assembly_period = VALUES(assembly_period), include_saturday = VALUES(include_saturday)
      ''',
      {
        'schoolId': config.schoolId,
        'days': jsonEncode(config.schoolDays),
        'ppd': config.periodsPerDay,
        'dur': config.periodDurationMinutes,
        'breaks': jsonEncode(config.breakAfterPeriods),
        'lunch': config.lunchAfterPeriod,
        'assembly': config.assemblyPeriod,
        'sat': config.includeSaturday ? 1 : 0,
      },
    );
    return config;
  }

  @override
  Future<List<Classroom>> listClassrooms(String schoolId) async {
    final conn = await _db.connection();
    final result = await conn.execute(
      'SELECT * FROM classrooms WHERE school_id = :schoolId',
      {'schoolId': schoolId},
    );
    return result.rows.map((r) {
      final d = r.assoc();
      return Classroom(
        id: d['id'] ?? '',
        schoolId: d['school_id'] ?? '',
        name: d['name'] ?? '',
        type: ClassroomType.fromRaw(d['type']),
        capacity: int.tryParse('${d['capacity']}') ?? 0,
      );
    }).toList();
  }

  @override
  Future<Classroom> saveClassroom(Classroom room) async {
    final conn = await _db.connection();
    await conn.execute(
      '''
      INSERT INTO classrooms (id, school_id, name, type, capacity)
      VALUES (:id, :schoolId, :name, :type, :cap)
      ON DUPLICATE KEY UPDATE name = VALUES(name), type = VALUES(type), capacity = VALUES(capacity)
      ''',
      {'id': room.id, 'schoolId': room.schoolId, 'name': room.name, 'type': room.type.wire, 'cap': room.capacity},
    );
    return room;
  }

  @override
  Future<List<Timetable>> listTimetables(String schoolId, {String? status}) async {
    final conn = await _db.connection();
    var sql = 'SELECT * FROM timetables WHERE school_id = :schoolId';
    final params = <String, dynamic>{'schoolId': schoolId};
    if (status != null) {
      sql += ' AND status = :status';
      params['status'] = status;
    }
    final result = await conn.execute(sql, params);
    return result.rows.map((r) {
      final d = r.assoc();
      return Timetable(
        id: d['id'] ?? '',
        schoolId: d['school_id'] ?? '',
        academicYearId: d['academic_year_id'] ?? '',
        termId: d['term_id'] ?? '',
        name: d['name'] ?? '',
        status: TimetableStatus.fromRaw(d['status']),
        combinationCode: d['combination_code']?.toString(),
        classId: d['class_id']?.toString(),
        streamId: d['stream_id']?.toString(),
        publishedAt: d['published_at']?.toString(),
        createdAt: d['created_at']?.toString(),
      );
    }).toList();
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
    final conn = await _db.connection();
    await conn.execute(
      '''
      INSERT INTO timetable_audit (school_id, actor_user_id, actor_role, action, detail, metadata_json, created_at)
      VALUES (:schoolId, :userId, :role, :action, :detail, :meta, NOW())
      ''',
      {
        'schoolId': schoolId,
        'userId': actorUserId,
        'role': actorRole,
        'action': action,
        'detail': detail,
        'meta': metadata == null ? null : jsonEncode(metadata),
      },
    );
  }

  @override
  Future<List<Map<String, dynamic>>> listAudit(String schoolId, {int limit = 100}) async {
    final conn = await _db.connection();
    final result = await conn.execute(
      'SELECT * FROM timetable_audit WHERE school_id = :schoolId ORDER BY created_at DESC LIMIT :limit',
      {'schoolId': schoolId, 'limit': limit},
    );
    return result.rows.map((r) {
      final d = r.assoc();
      return {
        'schoolId': d['school_id'],
        'actorUserId': d['actor_user_id'],
        'actorRole': d['actor_role'],
        'action': d['action'],
        'detail': d['detail'],
        'metadata': d['metadata'] == null ? <String, dynamic>{} : jsonDecode(d['metadata'].toString()),
        'createdAt': d['created_at']?.toString(),
      };
    }).toList();
  }

  @override
  Future<Timetable?> getTimetable(String id) async {
    final conn = await _db.connection();
    final result = await conn.execute('SELECT * FROM timetables WHERE id = :id', {'id': id});
    if (result.rows.isEmpty) return null;
    final d = result.rows.first.assoc();
    return Timetable(
      id: d['id'] ?? '',
      schoolId: d['school_id'] ?? '',
      academicYearId: d['academic_year_id'] ?? '',
      termId: d['term_id'] ?? '',
      name: d['name'] ?? '',
      status: TimetableStatus.fromRaw(d['status']),
      combinationCode: d['combination_code']?.toString(),
      classId: d['class_id']?.toString(),
      streamId: d['stream_id']?.toString(),
      publishedAt: d['published_at']?.toString(),
      createdAt: d['created_at']?.toString(),
    );
  }

  @override
  Future<Timetable> saveTimetable(Timetable timetable) async {
    final conn = await _db.connection();
    await conn.execute(
      '''
      INSERT INTO timetables (id, school_id, academic_year_id, term_id, name, status, combination_code, class_id, stream_id, published_at, created_at, updated_at)
      VALUES (:id, :schoolId, :yearId, :termId, :name, :status, :combo, :classId, :streamId, :published, NOW(), NOW())
      ON DUPLICATE KEY UPDATE name = VALUES(name), status = VALUES(status), updated_at = NOW(), published_at = VALUES(published_at)
      ''',
      {
        'id': timetable.id,
        'schoolId': timetable.schoolId,
        'yearId': timetable.academicYearId,
        'termId': timetable.termId,
        'name': timetable.name,
        'status': timetable.status.wire,
        'combo': timetable.combinationCode,
        'classId': timetable.classId,
        'streamId': timetable.streamId,
        'published': timetable.publishedAt,
      },
    );
    return timetable;
  }

  TimetablePeriod _periodFromRow(Map<String, String?> d) => TimetablePeriod(
        id: d['id'] ?? '',
        timetableId: d['timetable_id'] ?? '',
        periodNumber: int.tryParse('${d['period_number']}') ?? 0,
        startTime: d['start_time'] ?? '',
        endTime: d['end_time'] ?? '',
        type: PeriodType.fromRaw(d['type']),
      );

  @override
  Future<List<TimetablePeriod>> listPeriods(String timetableId) async {
    final conn = await _db.connection();
    final result = await conn.execute(
      'SELECT * FROM timetable_periods WHERE timetable_id = :tid ORDER BY period_number',
      {'tid': timetableId},
    );
    return result.rows.map((r) => _periodFromRow(r.assoc())).toList();
  }

  @override
  Future<TimetablePeriod> savePeriod(TimetablePeriod period) async {
    final conn = await _db.connection();
    await conn.execute(
      '''
      INSERT INTO timetable_periods (id, timetable_id, period_number, start_time, end_time, type)
      VALUES (:id, :tid, :num, :start, :end, :type)
      ON DUPLICATE KEY UPDATE start_time = VALUES(start_time), end_time = VALUES(end_time), type = VALUES(type)
      ''',
      {
        'id': period.id,
        'tid': period.timetableId,
        'num': period.periodNumber,
        'start': period.startTime,
        'end': period.endTime,
        'type': period.type.wire,
      },
    );
    return period;
  }

  TimetableEntry _entryFromRow(Map<String, String?> d) => TimetableEntry(
        id: d['id'] ?? '',
        timetableId: d['timetable_id'] ?? '',
        classId: d['class_id'] ?? '',
        classLabel: d['class_label'] ?? '',
        streamId: d['stream_id']?.toString(),
        combinationCode: d['combination_code']?.toString(),
        subjectId: d['subject_id'] ?? '',
        subjectName: d['subject_name'] ?? '',
        teacherId: d['teacher_id'] ?? '',
        teacherName: d['teacher_name'] ?? '',
        roomId: d['room_id'] ?? '',
        roomName: d['room_name'] ?? '',
        dayOfWeek: d['day_of_week'] ?? '',
        periodId: d['period_id'] ?? '',
        periodNumber: int.tryParse('${d['period_number']}') ?? 0,
        createdAt: d['created_at']?.toString(),
        updatedAt: d['updated_at']?.toString(),
      );

  @override
  Future<List<TimetableEntry>> listEntries(String timetableId) async {
    final conn = await _db.connection();
    final result = await conn.execute(
      'SELECT * FROM timetable_entries WHERE timetable_id = :tid',
      {'tid': timetableId},
    );
    return result.rows.map((r) => _entryFromRow(r.assoc())).toList();
  }

  @override
  Future<TimetableEntry?> getEntry(String id) async {
    final conn = await _db.connection();
    final result = await conn.execute('SELECT * FROM timetable_entries WHERE id = :id', {'id': id});
    if (result.rows.isEmpty) return null;
    return _entryFromRow(result.rows.first.assoc());
  }

  @override
  Future<TimetableEntry> saveEntry(TimetableEntry entry) async {
    final conn = await _db.connection();
    await conn.execute(
      '''
      INSERT INTO timetable_entries (
        id, timetable_id, class_id, class_label, stream_id, combination_code,
        subject_id, subject_name, teacher_id, teacher_name, room_id, room_name,
        day_of_week, period_id, period_number, created_at, updated_at
      ) VALUES (
        :id, :tid, :classId, :classLabel, :streamId, :combo,
        :subjectId, :subjectName, :teacherId, :teacherName, :roomId, :roomName,
        :day, :periodId, :periodNum, NOW(), NOW()
      )
      ON DUPLICATE KEY UPDATE teacher_id = VALUES(teacher_id), teacher_name = VALUES(teacher_name),
        room_id = VALUES(room_id), room_name = VALUES(room_name), updated_at = NOW()
      ''',
      {
        'id': entry.id,
        'tid': entry.timetableId,
        'classId': entry.classId,
        'classLabel': entry.classLabel,
        'streamId': entry.streamId,
        'combo': entry.combinationCode,
        'subjectId': entry.subjectId,
        'subjectName': entry.subjectName,
        'teacherId': entry.teacherId,
        'teacherName': entry.teacherName,
        'roomId': entry.roomId,
        'roomName': entry.roomName,
        'day': entry.dayOfWeek,
        'periodId': entry.periodId,
        'periodNum': entry.periodNumber,
      },
    );
    return entry;
  }

  @override
  Future<bool> deleteEntry(String id) async {
    final conn = await _db.connection();
    final result = await conn.execute('DELETE FROM timetable_entries WHERE id = :id', {'id': id});
    return result.affectedRows.toInt() > 0;
  }

  @override
  Future<List<TimetableEntry>> listEntriesForSchool(String schoolId, {String? status}) async {
    final timetables = await listTimetables(schoolId, status: status);
    final entries = <TimetableEntry>[];
    for (final t in timetables) {
      entries.addAll(await listEntries(t.id));
    }
    return entries;
  }

  @override
  Future<List<TeacherAvailability>> listAvailability(String schoolId, {String? teacherId}) async {
    final conn = await _db.connection();
    var sql = 'SELECT * FROM teacher_availability WHERE school_id = :schoolId';
    final params = <String, dynamic>{'schoolId': schoolId};
    if (teacherId != null) {
      sql += ' AND teacher_id = :teacherId';
      params['teacherId'] = teacherId;
    }
    final result = await conn.execute(sql, params);
    return result.rows.map((r) {
      final d = r.assoc();
      return TeacherAvailability(
        id: d['id'] ?? '',
        schoolId: d['school_id'] ?? '',
        teacherId: d['teacher_id'] ?? '',
        teacherName: d['teacher_name'] ?? d['teacher_id'] ?? '',
        dayOfWeek: d['day_of_week'] ?? '',
        periodNumber: int.tryParse('${d['period_number']}') ?? 0,
        available: (d['available'] ?? 1).toString() == '1',
      );
    }).toList();
  }

  @override
  Future<TeacherAvailability> saveAvailability(TeacherAvailability row) async {
    final conn = await _db.connection();
    await conn.execute(
      '''
      INSERT INTO teacher_availability (id, school_id, teacher_id, day_of_week, period_number, available)
      VALUES (:id, :schoolId, :teacherId, :day, :period, :avail)
      ON DUPLICATE KEY UPDATE available = VALUES(available)
      ''',
      {
        'id': row.id,
        'schoolId': row.schoolId,
        'teacherId': row.teacherId,
        'day': row.dayOfWeek,
        'period': row.periodNumber,
        'avail': row.available ? 1 : 0,
      },
    );
    return row;
  }

  @override
  Future<List<TimetableSubstitution>> listSubstitutions(String schoolId, {String? date}) async {
    final conn = await _db.connection();
    var sql = 'SELECT * FROM timetable_substitutions WHERE school_id = :schoolId';
    final params = <String, dynamic>{'schoolId': schoolId};
    if (date != null) {
      sql += ' AND substitute_date = :date';
      params['date'] = date;
    }
    final result = await conn.execute(sql, params);
    return result.rows.map((r) {
      final d = r.assoc();
      return TimetableSubstitution(
        id: d['id'] ?? '',
        schoolId: d['school_id'] ?? '',
        timetableId: d['timetable_id'] ?? '',
        entryId: d['entry_id'] ?? '',
        originalTeacherId: d['original_teacher_id'] ?? '',
        substituteTeacherId: d['substitute_teacher_id'] ?? '',
        substituteTeacherName: d['substitute_teacher_id'] ?? '',
        date: d['substitute_date']?.toString() ?? '',
        reason: d['reason'] ?? '',
        status: d['status'] ?? 'ACTIVE',
        createdAt: d['created_at']?.toString(),
      );
    }).toList();
  }

  @override
  Future<TimetableSubstitution> saveSubstitution(TimetableSubstitution sub) async {
    final conn = await _db.connection();
    await conn.execute(
      '''
      INSERT INTO timetable_substitutions (
        id, school_id, timetable_id, entry_id, original_teacher_id, substitute_teacher_id,
        substitute_date, reason, status, created_at
      ) VALUES (:id, :schoolId, :tid, :entryId, :orig, :sub, :date, :reason, :status, NOW())
      ON DUPLICATE KEY UPDATE substitute_teacher_id = VALUES(substitute_teacher_id), status = VALUES(status)
      ''',
      {
        'id': sub.id,
        'schoolId': sub.schoolId,
        'tid': sub.timetableId,
        'entryId': sub.entryId,
        'orig': sub.originalTeacherId,
        'sub': sub.substituteTeacherId,
        'date': sub.date,
        'reason': sub.reason,
        'status': sub.status,
      },
    );
    return sub;
  }

  @override
  Future<List<ExamTimetableEntry>> listExamEntries(String schoolId, {String? examinationId}) async {
    final conn = await _db.connection();
    var sql = 'SELECT * FROM exam_timetable_entries WHERE school_id = :schoolId';
    final params = <String, dynamic>{'schoolId': schoolId};
    if (examinationId != null) {
      sql += ' AND examination_id = :examId';
      params['examId'] = examinationId;
    }
    final result = await conn.execute(sql, params);
    return result.rows.map((r) {
      final d = r.assoc();
      return ExamTimetableEntry(
        id: d['id'] ?? '',
        schoolId: d['school_id'] ?? '',
        examinationId: d['examination_id'] ?? '',
        classLabel: d['class_label'] ?? '',
        combinationCode: d['combination_code']?.toString(),
        subjectName: d['subject_name'] ?? '',
        date: d['exam_date']?.toString() ?? '',
        startTime: d['start_time'] ?? '',
        endTime: d['end_time'] ?? '',
        roomId: d['room_id'] ?? '',
        roomName: d['room_id'] ?? '',
        supervisorId: d['supervisor_id'] ?? '',
        supervisorName: d['supervisor_id'] ?? '',
      );
    }).toList();
  }

  @override
  Future<ExamTimetableEntry> saveExamEntry(ExamTimetableEntry entry) async {
    final conn = await _db.connection();
    await conn.execute(
      '''
      INSERT INTO exam_timetable_entries (
        id, school_id, examination_id, class_label, combination_code, subject_name,
        exam_date, start_time, end_time, room_id, supervisor_id
      ) VALUES (
        :id, :schoolId, :examId, :classLabel, :combo, :subject,
        :date, :start, :end, :room, :supervisor
      )
      ON DUPLICATE KEY UPDATE start_time = VALUES(start_time), end_time = VALUES(end_time)
      ''',
      {
        'id': entry.id,
        'schoolId': entry.schoolId,
        'examId': entry.examinationId,
        'classLabel': entry.classLabel,
        'combo': entry.combinationCode,
        'subject': entry.subjectName,
        'date': entry.date,
        'start': entry.startTime,
        'end': entry.endTime,
        'room': entry.roomId,
        'supervisor': entry.supervisorId,
      },
    );
    return entry;
  }

  @override
  Future<List<SubjectPeriodRequirement>> listRequirements(String schoolId, String timetableId) async {
    final conn = await _db.connection();
    final result = await conn.execute(
      'SELECT * FROM timetable_subject_requirements WHERE school_id = :schoolId AND timetable_id = :tid',
      {'schoolId': schoolId, 'tid': timetableId},
    );
    return result.rows.map((r) {
      final d = r.assoc();
      return SubjectPeriodRequirement(
        classId: d['class_id'] ?? '',
        classLabel: d['class_label'] ?? '',
        streamId: d['stream_id']?.toString(),
        combinationCode: d['combination_code']?.toString(),
        subjectId: d['subject_id'] ?? '',
        subjectName: d['subject_name'] ?? '',
        teacherId: d['teacher_id'] ?? '',
        teacherName: d['teacher_name'] ?? '',
        weeklyPeriods: int.tryParse('${d['weekly_periods']}') ?? 0,
        requiresLab: (d['requires_lab'] ?? 0).toString() == '1',
      );
    }).toList();
  }

  @override
  Future<SubjectPeriodRequirement> saveRequirement({
    required String schoolId,
    required String timetableId,
    required SubjectPeriodRequirement requirement,
  }) async {
    final conn = await _db.connection();
    final id = 'req-${DateTime.now().microsecondsSinceEpoch}';
    await conn.execute(
      '''
      DELETE FROM timetable_subject_requirements
      WHERE school_id = :schoolId AND timetable_id = :tid
        AND class_id = :classId AND COALESCE(stream_id,'') = COALESCE(:streamId,'')
        AND subject_id = :subjectId
      ''',
      {
        'schoolId': schoolId,
        'tid': timetableId,
        'classId': requirement.classId,
        'streamId': requirement.streamId,
        'subjectId': requirement.subjectId,
      },
    );
    await conn.execute(
      '''
      INSERT INTO timetable_subject_requirements
        (id, timetable_id, school_id, class_id, class_label, stream_id, combination_code,
         subject_id, subject_name, teacher_id, teacher_name, weekly_periods, requires_lab)
      VALUES (:id, :tid, :schoolId, :classId, :classLabel, :streamId, :combo,
              :subjectId, :subjectName, :teacherId, :teacherName, :periods, :lab)
      ''',
      {
        'id': id,
        'tid': timetableId,
        'schoolId': schoolId,
        'classId': requirement.classId,
        'classLabel': requirement.classLabel,
        'streamId': requirement.streamId,
        'combo': requirement.combinationCode,
        'subjectId': requirement.subjectId,
        'subjectName': requirement.subjectName,
        'teacherId': requirement.teacherId,
        'teacherName': requirement.teacherName,
        'periods': requirement.weeklyPeriods,
        'lab': requirement.requiresLab ? 1 : 0,
      },
    );
    return requirement;
  }
}
