import 'package:school_erp_server/src/database/mysql_database.dart';
import 'package:school_erp_server/src/models/teacher_qualification.dart';
import 'package:dotenv/dotenv.dart';
import 'package:school_erp_server/src/config/security_config.dart';

abstract class TeacherQualificationRepository {
  Future<List<TeacherSubjectQualification>> listByTeacher(String schoolId, String teacherId);
  Future<TeacherSubjectQualification> add(TeacherSubjectQualification row);
  Future<bool> remove(String schoolId, String id);
  Future<void> logAllocationAudit({
    required String schoolId,
    required String actorUserId,
    required String action,
    String? allocationId,
    String? teacherId,
    String? subjectName,
    String? className,
    String? streamName,
    Map<String, dynamic>? details,
  });
  Future<void> upsertWorkloadSummary({
    required String schoolId,
    required String teacherId,
    required String academicYear,
    required String term,
    required int weeklyPeriods,
    required int classCount,
    required int streamCount,
    required int allocationCount,
    required String status,
  });
}

class InMemoryTeacherQualificationRepository implements TeacherQualificationRepository {
  static final _rows = <TeacherSubjectQualification>[];
  static final _audit = <Map<String, dynamic>>[];

  @override
  Future<List<TeacherSubjectQualification>> listByTeacher(String schoolId, String teacherId) async {
    return _rows.where((r) => r.schoolId == schoolId && r.teacherId == teacherId).toList();
  }

  @override
  Future<TeacherSubjectQualification> add(TeacherSubjectQualification row) async {
    _rows.removeWhere((r) => r.schoolId == row.schoolId && r.teacherId == row.teacherId && r.subjectId == row.subjectId);
    _rows.add(row);
    return row;
  }

  @override
  Future<bool> remove(String schoolId, String id) async {
    final before = _rows.length;
    _rows.removeWhere((r) => r.schoolId == schoolId && r.id == id);
    return _rows.length < before;
  }

  @override
  Future<void> logAllocationAudit({
    required String schoolId,
    required String actorUserId,
    required String action,
    String? allocationId,
    String? teacherId,
    String? subjectName,
    String? className,
    String? streamName,
    Map<String, dynamic>? details,
  }) async {
    _audit.add({
      'id': 'aa-${DateTime.now().microsecondsSinceEpoch}',
      'schoolId': schoolId,
      'actorUserId': actorUserId,
      'action': action,
      'allocationId': allocationId,
      'teacherId': teacherId,
      'subjectName': subjectName,
      'className': className,
      'streamName': streamName,
      'details': details,
      'createdAt': DateTime.now().toUtc().toIso8601String(),
    });
  }

  @override
  Future<void> upsertWorkloadSummary({
    required String schoolId,
    required String teacherId,
    required String academicYear,
    required String term,
    required int weeklyPeriods,
    required int classCount,
    required int streamCount,
    required int allocationCount,
    required String status,
  }) async {}
}

class MysqlTeacherQualificationRepository implements TeacherQualificationRepository {
  MysqlTeacherQualificationRepository(this._env);
  final DotEnv _env;

  @override
  Future<List<TeacherSubjectQualification>> listByTeacher(String schoolId, String teacherId) async {
    final conn = await MysqlDatabase.shared(_env).connection();
    final result = await conn.execute(
      '''
      SELECT id, school_id, teacher_id, subject_id, subject_name, level, is_primary_subject, created_at
      FROM teacher_subject_qualifications
      WHERE school_id = :schoolId AND teacher_id = :teacherId
      ORDER BY is_primary_subject DESC, subject_name
      ''',
      {'schoolId': schoolId, 'teacherId': teacherId},
    );
    return [
      for (final row in result.rows)
        TeacherSubjectQualification.fromJson({
          'id': row.assoc()['id'],
          'schoolId': row.assoc()['school_id'],
          'teacherId': row.assoc()['teacher_id'],
          'subjectId': row.assoc()['subject_id'],
          'subjectName': row.assoc()['subject_name'],
          'level': row.assoc()['level'],
          'isPrimarySubject': row.assoc()['is_primary_subject'],
          'createdAt': row.assoc()['created_at']?.toString(),
        }),
    ];
  }

  @override
  Future<TeacherSubjectQualification> add(TeacherSubjectQualification row) async {
    final conn = await MysqlDatabase.shared(_env).connection();
    await conn.execute(
      '''
      INSERT INTO teacher_subject_qualifications
        (id, school_id, teacher_id, subject_id, subject_name, level, is_primary_subject, created_at)
      VALUES (:id, :schoolId, :teacherId, :subjectId, :subjectName, :level, :isPrimary, NOW())
      ON DUPLICATE KEY UPDATE subject_name = :subjectName, level = :level, is_primary_subject = :isPrimary
      ''',
      {
        'id': row.id,
        'schoolId': row.schoolId,
        'teacherId': row.teacherId,
        'subjectId': row.subjectId,
        'subjectName': row.subjectName,
        'level': row.level,
        'isPrimary': row.isPrimarySubject ? 1 : 0,
      },
    );
    return row;
  }

  @override
  Future<bool> remove(String schoolId, String id) async {
    final conn = await MysqlDatabase.shared(_env).connection();
    final result = await conn.execute(
      'DELETE FROM teacher_subject_qualifications WHERE school_id = :schoolId AND id = :id',
      {'schoolId': schoolId, 'id': id},
    );
    return result.affectedRows.toInt() > 0;
  }

  @override
  Future<void> logAllocationAudit({
    required String schoolId,
    required String actorUserId,
    required String action,
    String? allocationId,
    String? teacherId,
    String? subjectName,
    String? className,
    String? streamName,
    Map<String, dynamic>? details,
  }) async {
    final conn = await MysqlDatabase.shared(_env).connection();
    await conn.execute(
      '''
      INSERT INTO allocation_audit
        (id, school_id, actor_user_id, action, allocation_id, teacher_id, subject_name, class_name, stream_name, details_json, created_at)
      VALUES (:id, :schoolId, :actor, :action, :allocId, :teacherId, :subject, :className, :stream, :details, NOW())
      ''',
      {
        'id': 'aa-${DateTime.now().microsecondsSinceEpoch}',
        'schoolId': schoolId,
        'actor': actorUserId,
        'action': action,
        'allocId': allocationId,
        'teacherId': teacherId,
        'subject': subjectName,
        'className': className,
        'stream': streamName,
        'details': details == null ? null : details.toString(),
      },
    );
  }

  @override
  Future<void> upsertWorkloadSummary({
    required String schoolId,
    required String teacherId,
    required String academicYear,
    required String term,
    required int weeklyPeriods,
    required int classCount,
    required int streamCount,
    required int allocationCount,
    required String status,
  }) async {
    if (!SecurityConfig.useMysql(_env)) return;
    final conn = await MysqlDatabase.shared(_env).connection();
    await conn.execute(
      '''
      INSERT INTO teacher_workload_summary
        (school_id, teacher_id, academic_year, term, weekly_periods, class_count, stream_count, allocation_count, status, updated_at)
      VALUES (:schoolId, :teacherId, :year, :term, :periods, :classes, :streams, :count, :status, NOW())
      ON DUPLICATE KEY UPDATE
        weekly_periods = :periods, class_count = :classes, stream_count = :streams,
        allocation_count = :count, status = :status, updated_at = NOW()
      ''',
      {
        'schoolId': schoolId,
        'teacherId': teacherId,
        'year': academicYear,
        'term': term,
        'periods': weeklyPeriods,
        'classes': classCount,
        'streams': streamCount,
        'count': allocationCount,
        'status': status,
      },
    );
  }
}

TeacherQualificationRepository buildTeacherQualificationRepository(DotEnv env) {
  if (SecurityConfig.useMysql(env)) {
    return MysqlTeacherQualificationRepository(env);
  }
  return InMemoryTeacherQualificationRepository();
}
