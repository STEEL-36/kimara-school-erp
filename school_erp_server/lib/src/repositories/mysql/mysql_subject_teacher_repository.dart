import 'dart:convert';

import 'package:school_erp_server/src/database/mysql_database.dart';
import 'package:school_erp_server/src/models/subject_teacher.dart';
import 'package:school_erp_server/src/repositories/subject_teacher_repository.dart';

/// MySQL-backed subject teacher records + staff assignments + timetable entries.
class MysqlSubjectTeacherRepository implements SubjectTeacherRepository {
  MysqlSubjectTeacherRepository(this._db, this._assignments);

  final MysqlDatabase _db;
  final Future<List<SubjectTeacherAssignment>> Function(String userId) _assignments;

  static const _scheme = 'SCHEME_OF_WORK';
  static const _lessonPlan = 'LESSON_PLAN';
  static const _coverage = 'SYLLABUS_COVERAGE';
  static const _attendance = 'SUBJECT_ATTENDANCE';
  static const _task = 'ASSIGNMENT_TASK';
  static const _assessment = 'ASSESSMENT';
  static const _mark = 'MARK_ENTRY';
  static const _material = 'LEARNING_MATERIAL';
  static const _remark = 'SUBJECT_REMARK';
  static const _notice = 'SUBJECT_NOTICE';
  static const _discipline = 'DISCIPLINE_REFERRAL';
  static const _diary = 'TEACHING_DIARY';

  Future<String?> _schoolIdForUser(String userId) async {
    final conn = await _db.connection();
    final result = await conn.execute(
      'SELECT school_id FROM staff_subject_assignments WHERE user_id = :userId LIMIT 1',
      {'userId': userId},
    );
    if (result.rows.isEmpty) return null;
    return result.rows.first.assoc()['school_id'];
  }

  Future<List<Map<String, dynamic>>> _listPayloads(
    String userId,
    String type, {
    String? refId,
  }) async {
    final schoolId = await _schoolIdForUser(userId);
    if (schoolId == null) return [];
    final conn = await _db.connection();
    var sql = '''
      SELECT id, payload_json, status FROM subject_teacher_records
      WHERE user_id = :userId AND school_id = :schoolId AND record_type = :type
    ''';
    final params = <String, dynamic>{'userId': userId, 'schoolId': schoolId, 'type': type};
    if (refId != null) {
      sql += ' AND ref_id = :refId';
      params['refId'] = refId;
    }
    final result = await conn.execute(sql, params);
    return result.rows.map((r) {
      final d = r.assoc();
      final payload = jsonDecode(d['payload_json']?.toString() ?? '{}') as Map<String, dynamic>;
      return {...payload, 'id': d['id'] ?? payload['id']};
    }).toList();
  }

  Future<void> _upsert(
    String userId,
    String type,
    String id,
    Map<String, dynamic> payload, {
    String? status,
    String? refId,
  }) async {
    final schoolId = await _schoolIdForUser(userId);
    if (schoolId == null) {
      throw StateError('No subject assignment found for user');
    }
    final conn = await _db.connection();
    await conn.execute(
      '''
      INSERT INTO subject_teacher_records (id, school_id, user_id, record_type, status, ref_id, payload_json, created_at, updated_at)
      VALUES (:id, :schoolId, :userId, :type, :status, :refId, :payload, NOW(), NOW())
      ON DUPLICATE KEY UPDATE payload_json = VALUES(payload_json), status = VALUES(status), ref_id = VALUES(ref_id), updated_at = NOW()
      ''',
      {
        'id': id,
        'schoolId': schoolId,
        'userId': userId,
        'type': type,
        'status': status ?? payload['status'],
        'refId': refId,
        'payload': jsonEncode(payload),
      },
    );
  }

  @override
  Future<List<SubjectTeacherAssignment>> getAssignments(String userId) => _assignments(userId);

  @override
  Future<List<TeachingTimetableSlot>> getTimetable(String userId) async {
    final schoolId = await _schoolIdForUser(userId);
    if (schoolId == null) return [];
    final conn = await _db.connection();
    final result = await conn.execute(
      '''
      SELECT e.day_of_week, e.period_number, e.subject_name, e.class_label, e.stream_id, e.room_name
      FROM timetable_entries e
      INNER JOIN timetables t ON t.id = e.timetable_id
      WHERE e.teacher_id = :userId AND t.school_id = :schoolId
      ORDER BY e.day_of_week, e.period_number
      ''',
      {'userId': userId, 'schoolId': schoolId},
    );
    return result.rows.map((r) {
      final d = r.assoc();
      final label = d['class_label'] ?? '';
      final parts = label.toString().trim().split(RegExp(r'\s+'));
      final stream = d['stream_id']?.toString().isNotEmpty == true
          ? d['stream_id']!
          : (parts.length > 1 ? parts.last : '');
      final className = parts.length > 1 ? parts.sublist(0, parts.length - 1).join(' ') : label.toString();
      return TeachingTimetableSlot(
        day: d['day_of_week'] ?? '',
        period: '${d['period_number'] ?? ''}',
        subject: d['subject_name'] ?? '',
        className: className,
        streamName: stream,
        room: d['room_name'] ?? '',
      );
    }).toList();
  }

  @override
  Future<List<SchemeOfWorkEntry>> listScheme(String userId) async {
    final rows = await _listPayloads(userId, _scheme);
    return rows.map(SchemeOfWorkEntry.fromJson).toList();
  }

  @override
  Future<SchemeOfWorkEntry> saveScheme(String userId, SchemeOfWorkEntry entry) async {
    await _upsert(userId, _scheme, entry.id, entry.toJson(), status: entry.status);
    return entry;
  }

  @override
  Future<List<LessonPlan>> listLessonPlans(String userId) async {
    final rows = await _listPayloads(userId, _lessonPlan);
    return rows.map(LessonPlan.fromJson).toList();
  }

  @override
  Future<LessonPlan> saveLessonPlan(String userId, LessonPlan plan) async {
    await _upsert(userId, _lessonPlan, plan.id, plan.toJson());
    return plan;
  }

  @override
  Future<List<SyllabusCoverageRecord>> listCoverage(String userId) async {
    final rows = await _listPayloads(userId, _coverage);
    return rows.map(SyllabusCoverageRecord.fromJson).toList();
  }

  @override
  Future<SyllabusCoverageRecord> saveCoverage(String userId, SyllabusCoverageRecord record) async {
    await _upsert(userId, _coverage, record.id, record.toJson());
    return record;
  }

  String _attRef(String className, String streamName, String date) => '$className|$streamName|$date';

  @override
  Future<Map<String, String>> getSubjectAttendance(String userId, String className, String streamName, String date) async {
    final schoolId = await _schoolIdForUser(userId);
    if (schoolId == null) return {};
    final conn = await _db.connection();
    final result = await conn.execute(
      '''
      SELECT payload_json FROM subject_teacher_records
      WHERE user_id = :userId AND school_id = :schoolId AND record_type = :type AND ref_id = :refId
      LIMIT 1
      ''',
      {'userId': userId, 'schoolId': schoolId, 'type': _attendance, 'refId': _attRef(className, streamName, date)},
    );
    if (result.rows.isEmpty) return {};
    final payload = jsonDecode(result.rows.first.assoc()['payload_json']?.toString() ?? '{}') as Map<String, dynamic>;
    return Map<String, String>.from(payload['marks'] as Map? ?? {});
  }

  @override
  Future<void> saveSubjectAttendance(String userId, String className, String streamName, String date, Map<String, String> marks) async {
    final refId = _attRef(className, streamName, date);
    final id = 'att-$refId'.replaceAll('|', '-');
    await _upsert(
      userId,
      _attendance,
      id,
      {'marks': marks, 'className': className, 'streamName': streamName, 'date': date},
      refId: refId,
    );
  }

  @override
  Future<List<SubjectAssignmentTask>> listAssignments(String userId) async {
    final rows = await _listPayloads(userId, _task);
    return rows.map(SubjectAssignmentTask.fromJson).toList();
  }

  @override
  Future<SubjectAssignmentTask> saveAssignment(String userId, SubjectAssignmentTask task) async {
    await _upsert(userId, _task, task.id, task.toJson(), status: task.status);
    return task;
  }

  @override
  Future<List<SubjectAssessment>> listAssessments(String userId) async {
    final rows = await _listPayloads(userId, _assessment);
    return rows.map(SubjectAssessment.fromJson).toList();
  }

  @override
  Future<SubjectAssessment> saveAssessment(String userId, SubjectAssessment assessment) async {
    await _upsert(userId, _assessment, assessment.id, assessment.toJson(), status: assessment.status);
    return assessment;
  }

  @override
  Future<List<SubjectMarkEntry>> listMarks(String userId, {String? assessmentId}) async {
    final rows = await _listPayloads(userId, _mark, refId: assessmentId);
    if (assessmentId == null) {
      return rows.map(SubjectMarkEntry.fromJson).toList();
    }
    return rows.where((j) => j['assessmentId'] == assessmentId).map(SubjectMarkEntry.fromJson).toList();
  }

  @override
  Future<SubjectMarkEntry> saveMark(String userId, SubjectMarkEntry mark) async {
    if (mark.score < 0) throw StateError('Score cannot be negative');
    if (mark.score > mark.maxMarks) throw StateError('Score exceeds maximum marks');
    final existing = await listMarks(userId, assessmentId: mark.assessmentId);
    for (final row in existing) {
      if (row.id == mark.id && row.status == 'SUBMITTED') {
        throw StateError('Marks are read-only after submission');
      }
    }
    await _upsert(userId, _mark, mark.id, mark.toJson(), status: mark.status, refId: mark.assessmentId);
    return mark;
  }

  @override
  Future<void> submitMarks(String userId, String assessmentId) async {
    final marks = await listMarks(userId, assessmentId: assessmentId);
    for (final mark in marks) {
      await _upsert(
        userId,
        _mark,
        mark.id,
        mark.copyWith(status: 'SUBMITTED').toJson(),
        status: 'SUBMITTED',
        refId: assessmentId,
      );
    }
    final assessments = await listAssessments(userId);
    for (final a in assessments) {
      if (a.id == assessmentId) {
        await saveAssessment(
          userId,
          SubjectAssessment(
            id: a.id,
            name: a.name,
            className: a.className,
            streamName: a.streamName,
            type: a.type,
            maxMarks: a.maxMarks,
            weightPercent: a.weightPercent,
            status: 'SUBMITTED',
            examinationId: a.examinationId,
            subject: a.subject,
          ),
        );
        break;
      }
    }
  }

  @override
  Future<List<LearningMaterial>> listMaterials(String userId) async {
    final rows = await _listPayloads(userId, _material);
    return rows.map(LearningMaterial.fromJson).toList();
  }

  @override
  Future<LearningMaterial> saveMaterial(String userId, LearningMaterial material) async {
    await _upsert(userId, _material, material.id, material.toJson());
    return material;
  }

  @override
  Future<List<SubjectRemark>> listRemarks(String userId) async {
    final rows = await _listPayloads(userId, _remark);
    return rows.map(SubjectRemark.fromJson).toList();
  }

  @override
  Future<SubjectRemark> saveRemark(String userId, SubjectRemark remark) async {
    await _upsert(userId, _remark, remark.id, remark.toJson(), status: remark.status);
    return remark;
  }

  @override
  Future<List<SubjectNotice>> listNotices(String userId) async {
    final rows = await _listPayloads(userId, _notice);
    return rows.map(SubjectNotice.fromJson).toList();
  }

  @override
  Future<SubjectNotice> saveNotice(String userId, SubjectNotice notice) async {
    await _upsert(userId, _notice, notice.id, notice.toJson(), status: notice.status);
    return notice;
  }

  @override
  Future<List<SubjectDisciplineReferral>> listDisciplineReferrals(String userId) async {
    final rows = await _listPayloads(userId, _discipline);
    return rows.map(SubjectDisciplineReferral.fromJson).toList();
  }

  @override
  Future<SubjectDisciplineReferral> saveDisciplineReferral(String userId, SubjectDisciplineReferral referral) async {
    await _upsert(userId, _discipline, referral.id, referral.toJson(), status: referral.status);
    return referral;
  }

  @override
  Future<List<TeachingDiaryEntry>> listDiaryEntries(String userId) async {
    final rows = await _listPayloads(userId, _diary);
    return rows.map(TeachingDiaryEntry.fromJson).toList();
  }

  @override
  Future<TeachingDiaryEntry> saveDiaryEntry(String userId, TeachingDiaryEntry entry) async {
    await _upsert(userId, _diary, entry.id, entry.toJson(), status: entry.status);
    return entry;
  }

  @override
  Future<int> submitRemarksForApproval(String userId) async {
    final remarks = await listRemarks(userId);
    var count = 0;
    for (final remark in remarks) {
      if (remark.status != 'DRAFT') continue;
      await saveRemark(
        userId,
        SubjectRemark(
          id: remark.id,
          studentId: remark.studentId,
          studentName: remark.studentName,
          remark: remark.remark,
          term: remark.term,
          status: 'PENDING_APPROVAL',
        ),
      );
      count++;
    }
    return count;
  }
}
