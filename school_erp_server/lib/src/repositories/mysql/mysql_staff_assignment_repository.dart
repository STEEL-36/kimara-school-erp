import 'package:school_erp_server/src/database/mysql_database.dart';
import 'package:school_erp_server/src/models/academic_unit.dart';
import 'package:school_erp_server/src/models/class_teacher.dart';
import 'package:school_erp_server/src/models/subject_teacher.dart';

/// MySQL lookup for staff class/subject assignments (operational records use catalog).
class MysqlStaffAssignmentLookup {
  MysqlStaffAssignmentLookup(this._db);
  final MysqlDatabase _db;

  Future<ClassTeacherAssignment?> classAssignment(String userId) async {
    final conn = await _db.connection();
    final result = await conn.execute(
      'SELECT * FROM staff_class_assignments WHERE user_id = :userId LIMIT 1',
      {'userId': userId},
    );
    if (result.rows.isEmpty) return null;
    final d = result.rows.first.assoc();
    return ClassTeacherAssignment(
      userId: d['user_id'] ?? '',
      teacherName: d['teacher_name'] ?? '',
      className: d['class_name'] ?? '',
      streamName: d['stream_name'] ?? '',
    );
  }

  Future<void> upsertClassAssignment({
    required String userId,
    required String schoolId,
    required String teacherName,
    required String className,
    required String streamName,
  }) async {
    final conn = await _db.connection();
    final unit = AcademicUnitCode.fromClassName(className).code;
    try {
      await conn.execute(
        '''
        INSERT INTO staff_class_assignments (user_id, school_id, academic_unit, teacher_name, class_name, stream_name)
        VALUES (:userId, :schoolId, :unit, :teacherName, :className, :streamName)
        ON DUPLICATE KEY UPDATE
          teacher_name = VALUES(teacher_name),
          class_name = VALUES(class_name),
          stream_name = VALUES(stream_name),
          academic_unit = VALUES(academic_unit)
        ''',
        {
          'userId': userId,
          'schoolId': schoolId,
          'unit': unit,
          'teacherName': teacherName,
          'className': className,
          'streamName': streamName,
        },
      );
    } on Object {
      await conn.execute(
        '''
        INSERT INTO staff_class_assignments (user_id, school_id, teacher_name, class_name, stream_name)
        VALUES (:userId, :schoolId, :teacherName, :className, :streamName)
        ON DUPLICATE KEY UPDATE
          teacher_name = VALUES(teacher_name),
          class_name = VALUES(class_name),
          stream_name = VALUES(stream_name)
        ''',
        {
          'userId': userId,
          'schoolId': schoolId,
          'teacherName': teacherName,
          'className': className,
          'streamName': streamName,
        },
      );
    }
  }

  /// Stable id within CHAR(36) for staff_subject_assignments.
  static String subjectAssignmentId({
    required String userId,
    required String schoolId,
    required String className,
    required String streamName,
    required String subject,
  }) {
    final composite = '$userId|$schoolId|$className|$streamName|$subject';
    var hash = 0;
    for (final unit in composite.codeUnits) {
      hash = (hash * 31 + unit) & 0x7fffffff;
    }
    return 'ssa-${hash.toRadixString(36).padLeft(12, '0')}';
  }

  Future<void> upsertSubjectAssignment({
    required String userId,
    required String schoolId,
    required String teacherName,
    required String className,
    required String streamName,
    required String subject,
  }) async {
    final conn = await _db.connection();
    final id = subjectAssignmentId(
      userId: userId,
      schoolId: schoolId,
      className: className,
      streamName: streamName,
      subject: subject,
    );
    final unit = AcademicUnitCode.fromClassName(className).code;
    try {
      await conn.execute(
        '''
        INSERT INTO staff_subject_assignments (id, user_id, school_id, academic_unit, teacher_name, class_name, stream_name, subject)
        VALUES (:id, :userId, :schoolId, :unit, :teacherName, :className, :streamName, :subject)
        ON DUPLICATE KEY UPDATE
          teacher_name = VALUES(teacher_name),
          class_name = VALUES(class_name),
          stream_name = VALUES(stream_name),
          subject = VALUES(subject),
          academic_unit = VALUES(academic_unit)
        ''',
        {
          'id': id,
          'userId': userId,
          'schoolId': schoolId,
          'unit': unit,
          'teacherName': teacherName,
          'className': className,
          'streamName': streamName,
          'subject': subject,
        },
      );
    } on Object {
      await conn.execute(
        '''
        INSERT INTO staff_subject_assignments (id, user_id, school_id, teacher_name, class_name, stream_name, subject)
        VALUES (:id, :userId, :schoolId, :teacherName, :className, :streamName, :subject)
        ON DUPLICATE KEY UPDATE
          teacher_name = VALUES(teacher_name),
          class_name = VALUES(class_name),
          stream_name = VALUES(stream_name),
          subject = VALUES(subject)
        ''',
        {
          'id': id,
          'userId': userId,
          'schoolId': schoolId,
          'teacherName': teacherName,
          'className': className,
          'streamName': streamName,
          'subject': subject,
        },
      );
    }
  }

  Future<List<SubjectTeacherAssignment>> subjectAssignments(String userId) async {
    final conn = await _db.connection();
    final result = await conn.execute(
      'SELECT * FROM staff_subject_assignments WHERE user_id = :userId',
      {'userId': userId},
    );
    return result.rows.map((r) {
      final d = r.assoc();
      return SubjectTeacherAssignment(
        subject: d['subject'] ?? '',
        className: d['class_name'] ?? '',
        streamName: d['stream_name'] ?? '',
      );
    }).toList();
  }
}
