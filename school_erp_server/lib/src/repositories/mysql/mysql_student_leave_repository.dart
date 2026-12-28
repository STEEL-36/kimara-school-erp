import 'package:school_erp_server/src/database/mysql_database.dart';
import 'package:school_erp_server/src/models/medical_leave_review.dart';
import 'package:school_erp_server/src/models/student_leave.dart';
import 'package:school_erp_server/src/repositories/student_leave_repository.dart';

class MysqlStudentLeaveRepository implements StudentLeaveRepository {
  MysqlStudentLeaveRepository(this._db);
  final MysqlDatabase _db;

  @override
  Future<List<StudentLeaveRequest>> listAll({String? schoolId}) async {
    final conn = await _db.connection();
    final result = schoolId != null && schoolId.isNotEmpty
        ? await conn.execute(
            'SELECT * FROM student_leave_requests WHERE school_id = :schoolId ORDER BY created_at DESC',
            {'schoolId': schoolId},
          )
        : await conn.execute('SELECT * FROM student_leave_requests ORDER BY created_at DESC');
    return result.rows.map((r) => _fromRow(r.assoc())).toList();
  }

  @override
  Future<List<StudentLeaveRequest>> listForParent(String parentUserId, {String? schoolId}) async {
    final conn = await _db.connection();
    var sql = 'SELECT * FROM student_leave_requests WHERE parent_user_id = :parentId';
    final params = <String, dynamic>{'parentId': parentUserId};
    if (schoolId != null && schoolId.isNotEmpty) {
      sql += ' AND school_id = :schoolId';
      params['schoolId'] = schoolId;
    }
    final result = await conn.execute(sql, params);
    return result.rows.map((r) => _fromRow(r.assoc())).toList();
  }

  @override
  Future<StudentLeaveRequest?> getById(String id) async {
    final conn = await _db.connection();
    final result = await conn.execute('SELECT * FROM student_leave_requests WHERE id = :id', {'id': id});
    if (result.rows.isEmpty) return null;
    return _fromRow(result.rows.first.assoc());
  }

  @override
  Future<StudentLeaveRequest?> getByWorkflowId(String workflowRequestId) async {
    final conn = await _db.connection();
    final result = await conn.execute(
      'SELECT * FROM student_leave_requests WHERE workflow_request_id = :wf',
      {'wf': workflowRequestId},
    );
    if (result.rows.isEmpty) return null;
    return _fromRow(result.rows.first.assoc());
  }

  @override
  Future<StudentLeaveRequest> save(StudentLeaveRequest request) async {
    final conn = await _db.connection();
    await conn.execute(
      '''
      INSERT INTO student_leave_requests (
        id, school_id, student_id, parent_user_id, leave_mode, reason, details,
        departure_date, return_date, actual_return_date, workflow_request_id, workflow_type,
        gate_pass_number, gate_pass_status, status, current_stage,
        attendance_marked, attendance_status, approved_by, approved_at, exit_recorded_at, created_at
      ) VALUES (
        :id, :schoolId, :studentId, :parentId, :mode, :reason, :details,
        :departure, :returnDate, :actualReturn, :wfId, :wfType,
        :gateNo, :gateStatus, :status, :stage,
        :attMarked, :attStatus, :approvedBy, :approvedAt, :exitAt, :created
      )
      ON DUPLICATE KEY UPDATE
        status = VALUES(status), current_stage = VALUES(current_stage),
        gate_pass_number = VALUES(gate_pass_number), gate_pass_status = VALUES(gate_pass_status),
        actual_return_date = VALUES(actual_return_date), exit_recorded_at = VALUES(exit_recorded_at)
      ''',
      {
        'id': request.id,
        'schoolId': request.schoolId ?? 'sch-1',
        'studentId': request.studentId,
        'parentId': request.parentUserId,
        'mode': request.leaveMode,
        'reason': request.reason,
        'details': request.details,
        'departure': request.departureDate,
        'returnDate': request.returnDate,
        'actualReturn': request.actualReturnDate,
        'wfId': request.workflowRequestId,
        'wfType': request.workflowType,
        'gateNo': request.gatePassNumber,
        'gateStatus': request.gatePassStatus,
        'status': request.status,
        'stage': request.currentStage,
        'attMarked': request.attendanceMarked ? 1 : 0,
        'attStatus': request.attendanceStatus,
        'approvedBy': request.approvedBy,
        'approvedAt': request.approvedAt,
        'exitAt': request.exitRecordedAt,
        'created': request.createdAt ?? DateTime.now().toUtc().toIso8601String(),
      },
    );
    return request;
  }

  @override
  Future<MedicalLeaveReview?> getMedicalReview(String leaveRequestId) async {
    final conn = await _db.connection();
    final result = await conn.execute(
      'SELECT * FROM medical_leave_reviews WHERE leave_request_id = :id',
      {'id': leaveRequestId},
    );
    if (result.rows.isEmpty) return null;
    final d = result.rows.first.assoc();
    return MedicalLeaveReview(
      id: d['id'] ?? '',
      schoolId: d['school_id']?.toString() ?? '',
      leaveRequestId: d['leave_request_id'] ?? '',
      doctorUserId: d['doctor_user_id'] ?? '',
      findings: d['findings'] ?? '',
      recommendation: d['recommendation'] ?? '',
      medicalReportUrl: d['medical_report_url']?.toString() ?? '',
      escalate: (d['escalate'] ?? 0).toString() == '1',
      createdAt: d['created_at']?.toString() ?? '',
    );
  }

  @override
  Future<MedicalLeaveReview> saveMedicalReview(MedicalLeaveReview review) async {
    final conn = await _db.connection();
    await conn.execute(
      '''
      INSERT INTO medical_leave_reviews (
        id, school_id, leave_request_id, doctor_user_id, findings, recommendation, medical_report_url, escalate, created_at
      ) VALUES (
        :id, :schoolId, :leaveId, :doctor, :findings, :rec, :url, :esc, NOW()
      )
      ON DUPLICATE KEY UPDATE findings = VALUES(findings), recommendation = VALUES(recommendation)
      ''',
      {
        'id': review.id,
        'schoolId': 'sch-1',
        'leaveId': review.leaveRequestId,
        'doctor': review.doctorUserId,
        'findings': review.findings,
        'rec': review.recommendation,
        'url': review.medicalReportUrl,
        'esc': review.escalate ? 1 : 0,
      },
    );
    return review;
  }

  @override
  Future<void> addAudit(String schoolId, Map<String, dynamic> entry) async {
    final conn = await _db.connection();
    await conn.execute(
      '''
      INSERT INTO student_leave_audit (id, school_id, leave_id, action, actor_id, detail, created_at)
      VALUES (UUID(), :schoolId, :leaveId, :action, :actor, :detail, NOW())
      ''',
      {
        'schoolId': schoolId,
        'leaveId': entry['leaveId'] ?? entry['leave_id'],
        'action': entry['action'],
        'actor': entry['actorId'] ?? entry['actorUserId'],
        'detail': entry['detail'] ?? '',
      },
    );
  }

  @override
  Future<List<Map<String, dynamic>>> listAudit({String? schoolId, String? leaveId}) async {
    final conn = await _db.connection();
    var sql = 'SELECT * FROM student_leave_audit WHERE 1=1';
    final params = <String, dynamic>{};
    if (schoolId != null) {
      sql += ' AND school_id = :schoolId';
      params['schoolId'] = schoolId;
    }
    if (leaveId != null) {
      sql += ' AND leave_id = :leaveId';
      params['leaveId'] = leaveId;
    }
    final result = await conn.execute(sql, params);
    return result.rows.map((r) => r.assoc()).toList();
  }

  StudentLeaveRequest _fromRow(Map<String, dynamic> d) => StudentLeaveRequest(
        id: d['id'] ?? '',
        schoolId: d['school_id']?.toString(),
        studentId: d['student_id'] ?? '',
        studentName: d['student_name']?.toString() ?? '',
        admissionNumber: d['admission_number']?.toString() ?? '',
        classLabel: d['class_label']?.toString() ?? '',
        parentUserId: d['parent_user_id'] ?? '',
        leaveMode: d['leave_mode'] ?? '',
        reason: d['reason'] ?? '',
        details: d['details'] ?? '',
        departureDate: d['departure_date']?.toString() ?? '',
        returnDate: d['return_date']?.toString() ?? '',
        workflowRequestId: d['workflow_request_id'] ?? '',
        workflowType: d['workflow_type'] ?? '',
        gatePassNumber: d['gate_pass_number']?.toString(),
        gatePassStatus: d['gate_pass_status']?.toString() ?? 'NONE',
        status: d['status'] ?? 'PENDING',
        currentStage: d['current_stage'] ?? '',
        attendanceMarked: (d['attendance_marked'] ?? 0).toString() == '1',
        attendanceStatus: d['attendance_status']?.toString() ?? 'APPROVED_LEAVE',
        createdAt: d['created_at']?.toString(),
        actualReturnDate: d['actual_return_date']?.toString(),
        approvedBy: d['approved_by']?.toString(),
        approvedAt: d['approved_at']?.toString(),
        exitRecordedAt: d['exit_recorded_at']?.toString(),
      );
}
