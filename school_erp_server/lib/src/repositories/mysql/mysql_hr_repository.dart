import 'dart:convert';

import 'package:school_erp_server/src/database/mysql_database.dart';
import 'package:school_erp_server/src/models/employee_profile.dart';
import 'package:school_erp_server/src/models/hr_models.dart';
import 'package:school_erp_server/src/repositories/hr_repository.dart';

/// MySQL HR repository — all queries scoped by `school_id`.
class MysqlHrRepository implements HrRepository {
  MysqlHrRepository(this._db);
  final MysqlDatabase _db;

  @override
  Future<List<Department>> listDepartments(String schoolId) async {
    final conn = await _db.connection();
    final result = await conn.execute(
      'SELECT id, school_id, name, code FROM hr_departments WHERE school_id = :schoolId',
      {'schoolId': schoolId},
    );
    return result.rows
        .map((r) {
          final d = r.assoc();
          return Department(id: d['id'] ?? '', schoolId: d['school_id'] ?? '', name: d['name'] ?? '', code: d['code'] ?? '');
        })
        .toList();
  }

  @override
  Future<Department> saveDepartment(Department dept) async {
    final conn = await _db.connection();
    await conn.execute(
      'INSERT INTO hr_departments (id, school_id, name, code) VALUES (:id, :schoolId, :name, :code) ON DUPLICATE KEY UPDATE name = VALUES(name), code = VALUES(code)',
      {'id': dept.id, 'schoolId': dept.schoolId, 'name': dept.name, 'code': dept.code},
    );
    return dept;
  }

  @override
  Future<List<Employee>> listEmployees(String schoolId, {String? status, String? departmentId}) async {
    final conn = await _db.connection();
    var sql = 'SELECT * FROM hr_employees WHERE school_id = :schoolId';
    final params = <String, dynamic>{'schoolId': schoolId};
    if (status != null) {
      sql += ' AND status = :status';
      params['status'] = status;
    }
    if (departmentId != null) {
      sql += ' AND department_id = :dept';
      params['dept'] = departmentId;
    }
    final result = await conn.execute(sql, params);
    return result.rows.map((r) => _employeeFromRow(r.assoc())).toList();
  }

  @override
  Future<Employee?> getEmployee(String id) async {
    final conn = await _db.connection();
    final result = await conn.execute('SELECT * FROM hr_employees WHERE id = :id', {'id': id});
    if (result.rows.isEmpty) return null;
    return _employeeFromRow(result.rows.first.assoc());
  }

  @override
  Future<Employee?> getEmployeeByUserId(String userId) async {
    final conn = await _db.connection();
    final result = await conn.execute('SELECT * FROM hr_employees WHERE user_id = :userId', {'userId': userId});
    if (result.rows.isEmpty) return null;
    return _employeeFromRow(result.rows.first.assoc());
  }

  @override
  Future<Employee> saveEmployee(Employee employee) async {
    final conn = await _db.connection();
    final profileMap = employee.profile.toJson();
    final profilePhoto = employee.profilePhoto ?? employee.profile.passportPhotoUrl;
    await conn.execute(
      '''
      INSERT INTO hr_employees (
        id, school_id, employee_number, first_name, middle_name, last_name, gender, date_of_birth,
        phone, email, address, national_id, tin_number, nssf_number, pension_number,
        department_id, role_id, employment_type, hire_date, status, user_id, basic_salary,
        profile_json, emergency_contact, profile_photo, created_at, updated_at
      ) VALUES (
        :id, :schoolId, :empNo, :first, :middle, :last, :gender, :dob,
        :phone, :email, :address, :nid, :tin, :nssf, :pension,
        :dept, :role, :empType, :hire, :status, :userId, :salary,
        :profileJson, :emergencyContact, :profilePhoto, NOW(), NOW()
      )
      ON DUPLICATE KEY UPDATE
        employee_number = VALUES(employee_number),
        first_name = VALUES(first_name),
        middle_name = VALUES(middle_name),
        last_name = VALUES(last_name),
        gender = VALUES(gender),
        date_of_birth = VALUES(date_of_birth),
        phone = VALUES(phone),
        email = VALUES(email),
        address = VALUES(address),
        national_id = VALUES(national_id),
        tin_number = VALUES(tin_number),
        nssf_number = VALUES(nssf_number),
        pension_number = VALUES(pension_number),
        department_id = VALUES(department_id),
        role_id = VALUES(role_id),
        employment_type = VALUES(employment_type),
        hire_date = VALUES(hire_date),
        status = VALUES(status),
        user_id = VALUES(user_id),
        basic_salary = VALUES(basic_salary),
        profile_json = VALUES(profile_json),
        emergency_contact = VALUES(emergency_contact),
        profile_photo = VALUES(profile_photo),
        updated_at = NOW()
      ''',
      {
        'id': employee.id,
        'schoolId': employee.schoolId,
        'empNo': employee.employeeNumber,
        'first': employee.firstName,
        'middle': employee.middleName,
        'last': employee.lastName,
        'gender': employee.gender,
        'dob': employee.dateOfBirth.isEmpty ? null : employee.dateOfBirth,
        'phone': employee.phone,
        'email': employee.email,
        'address': employee.address,
        'nid': employee.nationalId.isEmpty ? null : employee.nationalId,
        'tin': employee.tinNumber,
        'nssf': employee.nssfNumber,
        'pension': employee.pensionNumber,
        'dept': employee.departmentId,
        'role': employee.roleId,
        'empType': employee.employmentType.wire,
        'hire': employee.hireDate,
        'status': employee.status.wire,
        'userId': employee.userId,
        'salary': employee.basicSalary?.toStringAsFixed(2),
        'profileJson': profileMap.isEmpty ? null : jsonEncode(profileMap),
        'emergencyContact': employee.emergencyContact,
        'profilePhoto': profilePhoto,
      },
    );
    return employee;
  }

  @override
  Future<List<StaffLeaveRequest>> listLeaveRequests(String schoolId, {String? status, String? employeeId}) async {
    final conn = await _db.connection();
    var sql = 'SELECT * FROM hr_leave_requests WHERE school_id = :schoolId';
    final params = <String, dynamic>{'schoolId': schoolId};
    if (status != null) {
      sql += ' AND status = :status';
      params['status'] = status;
    }
    if (employeeId != null) {
      sql += ' AND employee_id = :emp';
      params['emp'] = employeeId;
    }
    final result = await conn.execute(sql, params);
    return result.rows.map((r) {
      final d = r.assoc();
      return StaffLeaveRequest(
        id: d['id'] ?? '',
        schoolId: d['school_id'] ?? '',
        employeeId: d['employee_id'] ?? '',
        leaveType: StaffLeaveType.fromRaw(d['leave_type']),
        startDate: d['start_date']?.toString() ?? '',
        endDate: d['end_date']?.toString() ?? '',
        days: int.tryParse('${d['days']}') ?? 0,
        reason: d['reason'] ?? '',
        status: d['status'] ?? 'PENDING',
        currentStage: d['current_stage'] ?? '',
        workflowRequestId: d['workflow_request_id']?.toString(),
      );
    }).toList();
  }

  @override
  Future<List<PayrollRun>> listPayrollRuns(String schoolId) async {
    final conn = await _db.connection();
    final result = await conn.execute(
      'SELECT * FROM hr_payroll_runs WHERE school_id = :schoolId ORDER BY created_at DESC',
      {'schoolId': schoolId},
    );
    return result.rows.map((r) {
      final d = r.assoc();
      return PayrollRun(
        id: d['id'] ?? '',
        schoolId: d['school_id'] ?? '',
        periodLabel: d['period_label'] ?? '',
        periodStart: d['period_start']?.toString() ?? '',
        periodEnd: d['period_end']?.toString() ?? '',
        status: d['status'] ?? 'DRAFT',
        totalGross: double.tryParse('${d['total_gross']}') ?? 0,
        totalNet: double.tryParse('${d['total_net']}') ?? 0,
        employeeCount: int.tryParse('${d['employee_count']}') ?? 0,
        processedAt: d['processed_at']?.toString(),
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
      INSERT INTO hr_audit (id, school_id, actor_user_id, actor_role, action, detail, metadata, created_at)
      VALUES (UUID(), :schoolId, :userId, :role, :action, :detail, :meta, NOW())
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
      'SELECT * FROM hr_audit WHERE school_id = :schoolId ORDER BY created_at DESC LIMIT :limit',
      {'schoolId': schoolId, 'limit': limit},
    );
    return result.rows.map((r) => r.assoc()).toList();
  }

  Employee _employeeFromRow(Map<String, dynamic> d) {
    final profile = EmployeeProfile.fromJson(_parseJsonColumn(d['profile_json']));
    final profilePhoto = d['profile_photo']?.toString() ?? profile.passportPhotoUrl;
    return Employee(
        id: d['id'] ?? '',
        schoolId: d['school_id'] ?? '',
        employeeNumber: d['employee_number'] ?? '',
        firstName: d['first_name'] ?? '',
        middleName: d['middle_name']?.toString(),
        lastName: d['last_name'] ?? '',
        gender: d['gender'] ?? '',
        dateOfBirth: d['date_of_birth']?.toString() ?? '',
        phone: d['phone'] ?? '',
        email: d['email'] ?? '',
        address: d['address'] ?? '',
        nationalId: d['national_id']?.toString() ?? '',
        tinNumber: d['tin_number']?.toString(),
        nssfNumber: d['nssf_number']?.toString(),
        pensionNumber: d['pension_number']?.toString(),
        departmentId: d['department_id'] ?? '',
        roleId: d['role_id'] ?? '',
        employmentType: EmploymentType.fromRaw(d['employment_type'] as String?),
        hireDate: d['hire_date']?.toString() ?? '',
        status: EmployeeStatus.fromRaw(d['status'] as String?),
        userId: d['user_id']?.toString(),
        basicSalary: double.tryParse('${d['basic_salary']}'),
        profilePhoto: profilePhoto,
        emergencyContact: d['emergency_contact']?.toString(),
        profile: profile,
        createdAt: d['created_at']?.toString(),
        updatedAt: d['updated_at']?.toString(),
      );
  }

  Map<String, dynamic>? _parseJsonColumn(Object? raw) {
    if (raw == null) return null;
    if (raw is Map<String, dynamic>) return raw;
    if (raw is Map) return Map<String, dynamic>.from(raw);
    if (raw is String && raw.isNotEmpty) {
      try {
        final decoded = jsonDecode(raw);
        if (decoded is Map) return Map<String, dynamic>.from(decoded);
      } catch (_) {}
    }
    return null;
  }

  @override
  Future<Map<String, String>> mapPassportPhotoDocumentIds(String schoolId) async {
    final conn = await _db.connection();
    final result = await conn.execute(
      '''
      SELECT d.employee_id, d.id
      FROM hr_staff_documents d
      INNER JOIN (
        SELECT employee_id, MAX(uploaded_at) AS max_uploaded
        FROM hr_staff_documents
        WHERE school_id = :schoolId AND document_type = 'PASSPORT_PHOTO'
        GROUP BY employee_id
      ) latest ON d.employee_id = latest.employee_id AND d.uploaded_at = latest.max_uploaded
      WHERE d.school_id = :schoolId AND d.document_type = 'PASSPORT_PHOTO'
      ''',
      {'schoolId': schoolId},
    );
    final map = <String, String>{};
    for (final row in result.rows) {
      final d = row.assoc();
      final employeeId = d['employee_id']?.toString() ?? '';
      final documentId = d['id']?.toString() ?? '';
      if (employeeId.isNotEmpty && documentId.isNotEmpty) {
        map[employeeId] = documentId;
      }
    }
    return map;
  }

  @override
  Future<List<StaffDocument>> listDocuments(String employeeId) async {
    final conn = await _db.connection();
    final result = await conn.execute(
      '''
      SELECT id, school_id, employee_id, document_type, file_name, mime_type, file_url, version, uploaded_at
      FROM hr_staff_documents WHERE employee_id = :emp ORDER BY uploaded_at DESC
      ''',
      {'emp': employeeId},
    );
    return result.rows.map((r) {
      final d = r.assoc();
      return StaffDocument(
        id: d['id'] ?? '',
        schoolId: d['school_id'] ?? '',
        employeeId: d['employee_id'] ?? '',
        documentType: d['document_type'] ?? '',
        fileName: d['file_name'] ?? '',
        fileUrl: d['file_url'] ?? '',
        version: int.tryParse('${d['version']}') ?? 1,
        uploadedAt: d['uploaded_at']?.toString() ?? '',
        mimeType: d['mime_type']?.toString(),
      );
    }).toList();
  }

  @override
  Future<StaffDocument?> getDocument(String id) async {
    final conn = await _db.connection();
    final result = await conn.execute(
      'SELECT * FROM hr_staff_documents WHERE id = :id LIMIT 1',
      {'id': id},
    );
    if (result.rows.isEmpty) return null;
    final d = result.rows.first.assoc();
    return StaffDocument(
      id: d['id'] ?? '',
      schoolId: d['school_id'] ?? '',
      employeeId: d['employee_id'] ?? '',
      documentType: d['document_type'] ?? '',
      fileName: d['file_name'] ?? '',
      fileUrl: d['file_url'] ?? '',
      version: int.tryParse('${d['version']}') ?? 1,
      uploadedAt: d['uploaded_at']?.toString() ?? '',
      mimeType: d['mime_type']?.toString(),
      fileContent: d['file_content']?.toString(),
    );
  }

  @override
  Future<StaffDocument> saveDocument(StaffDocument doc) async {
    final conn = await _db.connection();
    await conn.execute(
      '''
      INSERT INTO hr_staff_documents (id, school_id, employee_id, document_type, file_name, mime_type, file_url, file_content, version, uploaded_at)
      VALUES (:id, :schoolId, :emp, :type, :name, :mime, :url, :content, :ver, NOW())
      ON DUPLICATE KEY UPDATE
        file_name = VALUES(file_name),
        mime_type = VALUES(mime_type),
        file_url = VALUES(file_url),
        file_content = VALUES(file_content),
        version = VALUES(version),
        uploaded_at = NOW()
      ''',
      {
        'id': doc.id,
        'schoolId': doc.schoolId,
        'emp': doc.employeeId,
        'type': doc.documentType,
        'name': doc.fileName,
        'mime': doc.mimeType,
        'url': doc.fileUrl,
        'content': doc.fileContent,
        'ver': doc.version,
      },
    );
    return doc;
  }

  @override
  Future<List<StaffAttendanceRecord>> listAttendance(String schoolId, {String? employeeId, String? date}) async {
    final conn = await _db.connection();
    var sql = 'SELECT * FROM hr_staff_attendance WHERE school_id = :schoolId';
    final params = <String, dynamic>{'schoolId': schoolId};
    if (employeeId != null) {
      sql += ' AND employee_id = :emp';
      params['emp'] = employeeId;
    }
    if (date != null) {
      sql += ' AND attendance_date = :date';
      params['date'] = date;
    }
    final result = await conn.execute(sql, params);
    return result.rows.map((r) {
      final d = r.assoc();
      return StaffAttendanceRecord(
        id: d['id'] ?? '',
        schoolId: d['school_id'] ?? '',
        employeeId: d['employee_id'] ?? '',
        date: d['attendance_date']?.toString() ?? '',
        checkIn: d['check_in']?.toString(),
        checkOut: d['check_out']?.toString(),
        status: d['status'] ?? 'PRESENT',
        source: d['source']?.toString(),
      );
    }).toList();
  }

  @override
  Future<StaffAttendanceRecord> saveAttendance(StaffAttendanceRecord record) async {
    final conn = await _db.connection();
    await conn.execute(
      '''
      INSERT INTO hr_staff_attendance (id, school_id, employee_id, attendance_date, check_in, check_out, status, source)
      VALUES (:id, :schoolId, :emp, :date, :in, :out, :status, :source)
      ON DUPLICATE KEY UPDATE check_in = VALUES(check_in), check_out = VALUES(check_out), status = VALUES(status)
      ''',
      {
        'id': record.id,
        'schoolId': record.schoolId,
        'emp': record.employeeId,
        'date': record.date,
        'in': record.checkIn,
        'out': record.checkOut,
        'status': record.status,
        'source': record.source,
      },
    );
    return record;
  }

  @override
  Future<StaffLeaveRequest?> getLeaveRequest(String id) async {
    final conn = await _db.connection();
    final result = await conn.execute('SELECT * FROM hr_leave_requests WHERE id = :id', {'id': id});
    if (result.rows.isEmpty) return null;
    final d = result.rows.first.assoc();
    return StaffLeaveRequest(
      id: d['id'] ?? '',
      schoolId: d['school_id'] ?? '',
      employeeId: d['employee_id'] ?? '',
      leaveType: StaffLeaveType.fromRaw(d['leave_type']),
      startDate: d['start_date']?.toString() ?? '',
      endDate: d['end_date']?.toString() ?? '',
      days: int.tryParse('${d['days']}') ?? 0,
      reason: d['reason'] ?? '',
      status: d['status'] ?? 'PENDING',
      currentStage: d['current_stage'] ?? '',
      workflowRequestId: d['workflow_request_id']?.toString(),
    );
  }

  @override
  Future<StaffLeaveRequest> saveLeaveRequest(StaffLeaveRequest request) async {
    final conn = await _db.connection();
    await conn.execute(
      '''
      INSERT INTO hr_leave_requests (
        id, school_id, employee_id, leave_type, start_date, end_date, days, reason, status, current_stage, workflow_request_id, created_at
      ) VALUES (
        :id, :schoolId, :emp, :type, :start, :end, :days, :reason, :status, :stage, :wf, NOW()
      )
      ON DUPLICATE KEY UPDATE status = VALUES(status), current_stage = VALUES(current_stage)
      ''',
      {
        'id': request.id,
        'schoolId': request.schoolId,
        'emp': request.employeeId,
        'type': request.leaveType.wire,
        'start': request.startDate,
        'end': request.endDate,
        'days': request.days,
        'reason': request.reason,
        'status': request.status,
        'stage': request.currentStage,
        'wf': request.workflowRequestId,
      },
    );
    return request;
  }

  @override
  Future<List<StaffLoan>> listLoans(String schoolId, {String? employeeId, String? status}) async {
    final conn = await _db.connection();
    var sql = 'SELECT * FROM hr_staff_loans WHERE school_id = :schoolId';
    final params = <String, dynamic>{'schoolId': schoolId};
    if (employeeId != null) {
      sql += ' AND employee_id = :emp';
      params['emp'] = employeeId;
    }
    if (status != null) {
      sql += ' AND status = :status';
      params['status'] = status;
    }
    final result = await conn.execute(sql, params);
    return result.rows.map((r) {
      final d = r.assoc();
      return StaffLoan(
        id: d['id'] ?? '',
        schoolId: d['school_id'] ?? '',
        employeeId: d['employee_id'] ?? '',
        loanType: d['loan_type'] ?? '',
        amount: double.tryParse('${d['amount']}') ?? 0,
        balance: double.tryParse('${d['balance']}') ?? 0,
        monthlyDeduction: double.tryParse('${d['monthly_deduction']}') ?? 0,
        startDate: d['start_date']?.toString() ?? '',
        status: d['status'] ?? 'ACTIVE',
      );
    }).toList();
  }

  @override
  Future<StaffLoan> saveLoan(StaffLoan loan) async {
    final conn = await _db.connection();
    await conn.execute(
      '''
      INSERT INTO hr_staff_loans (id, school_id, employee_id, loan_type, amount, balance, monthly_deduction, start_date, status)
      VALUES (:id, :schoolId, :emp, :type, :amount, :balance, :deduction, :start, :status)
      ON DUPLICATE KEY UPDATE balance = VALUES(balance), status = VALUES(status)
      ''',
      {
        'id': loan.id,
        'schoolId': loan.schoolId,
        'emp': loan.employeeId,
        'type': loan.loanType,
        'amount': loan.amount.toStringAsFixed(2),
        'balance': loan.balance.toStringAsFixed(2),
        'deduction': loan.monthlyDeduction.toStringAsFixed(2),
        'start': loan.startDate,
        'status': loan.status,
      },
    );
    return loan;
  }

  @override
  Future<PayrollRun> savePayrollRun(PayrollRun run) async {
    final conn = await _db.connection();
    await conn.execute(
      '''
      INSERT INTO hr_payroll_runs (
        id, school_id, period_label, period_start, period_end, status, total_gross, total_net, employee_count, processed_at, created_at
      ) VALUES (
        :id, :schoolId, :label, :start, :end, :status, :gross, :net, :count, :processed, NOW()
      )
      ON DUPLICATE KEY UPDATE status = VALUES(status), total_gross = VALUES(total_gross), total_net = VALUES(total_net)
      ''',
      {
        'id': run.id,
        'schoolId': run.schoolId,
        'label': run.periodLabel,
        'start': run.periodStart,
        'end': run.periodEnd,
        'status': run.status,
        'gross': run.totalGross.toStringAsFixed(2),
        'net': run.totalNet.toStringAsFixed(2),
        'count': run.employeeCount,
        'processed': run.processedAt,
      },
    );
    return run;
  }

  Payslip _payslipFromRow(Map<String, String?> d, {String? employeeName, String? employeeNumber}) {
    final earnings = jsonDecode(d['earnings']?.toString() ?? '{}') as Map<String, dynamic>;
    final deductions = jsonDecode(d['deductions']?.toString() ?? '{}') as Map<String, dynamic>;
    return Payslip(
      id: d['id'] ?? '',
      schoolId: d['school_id'] ?? '',
      payrollRunId: d['payroll_run_id'] ?? '',
      employeeId: d['employee_id'] ?? '',
      employeeName: employeeName ?? '',
      employeeNumber: employeeNumber ?? '',
      earnings: earnings.map((k, v) => MapEntry(k, (v as num).toDouble())),
      deductions: deductions.map((k, v) => MapEntry(k, (v as num).toDouble())),
      grossSalary: double.tryParse('${d['gross_salary']}') ?? 0,
      netSalary: double.tryParse('${d['net_salary']}') ?? 0,
      periodLabel: d['period_label'] ?? '',
    );
  }

  @override
  Future<List<Payslip>> listPayslips(String payrollRunId) async {
    final conn = await _db.connection();
    final result = await conn.execute(
      '''
      SELECT p.*, e.first_name, e.last_name, e.employee_number
      FROM hr_payslips p
      JOIN hr_employees e ON e.id = p.employee_id
      WHERE p.payroll_run_id = :runId
      ''',
      {'runId': payrollRunId},
    );
    return result.rows.map((r) {
      final d = r.assoc();
      final name = '${d['first_name']} ${d['last_name']}'.trim();
      return _payslipFromRow(d, employeeName: name, employeeNumber: d['employee_number']);
    }).toList();
  }

  @override
  Future<List<Payslip>> listPayslipsForEmployee(String employeeId) async {
    final conn = await _db.connection();
    final result = await conn.execute(
      '''
      SELECT p.*, e.first_name, e.last_name, e.employee_number
      FROM hr_payslips p
      JOIN hr_employees e ON e.id = p.employee_id
      WHERE p.employee_id = :emp
      ORDER BY p.period_label DESC
      ''',
      {'emp': employeeId},
    );
    return result.rows.map((r) {
      final d = r.assoc();
      return _payslipFromRow(d, employeeName: '${d['first_name']} ${d['last_name']}'.trim(), employeeNumber: d['employee_number']);
    }).toList();
  }

  @override
  Future<Payslip?> getPayslip(String id) async {
    final conn = await _db.connection();
    final result = await conn.execute(
      '''
      SELECT p.*, e.first_name, e.last_name, e.employee_number FROM hr_payslips p
      JOIN hr_employees e ON e.id = p.employee_id WHERE p.id = :id
      ''',
      {'id': id},
    );
    if (result.rows.isEmpty) return null;
    final d = result.rows.first.assoc();
    return _payslipFromRow(d, employeeName: '${d['first_name']} ${d['last_name']}'.trim(), employeeNumber: d['employee_number']);
  }

  @override
  Future<Payslip> savePayslip(Payslip slip) async {
    final conn = await _db.connection();
    await conn.execute(
      '''
      INSERT INTO hr_payslips (id, school_id, payroll_run_id, employee_id, earnings, deductions, gross_salary, net_salary, period_label)
      VALUES (:id, :schoolId, :runId, :emp, :earnings, :deductions, :gross, :net, :label)
      ON DUPLICATE KEY UPDATE earnings = VALUES(earnings), deductions = VALUES(deductions), gross_salary = VALUES(gross_salary), net_salary = VALUES(net_salary)
      ''',
      {
        'id': slip.id,
        'schoolId': slip.schoolId,
        'runId': slip.payrollRunId,
        'emp': slip.employeeId,
        'earnings': jsonEncode(slip.earnings),
        'deductions': jsonEncode(slip.deductions),
        'gross': slip.grossSalary.toStringAsFixed(2),
        'net': slip.netSalary.toStringAsFixed(2),
        'label': slip.periodLabel,
      },
    );
    return slip;
  }

  @override
  Future<List<PerformanceReview>> listReviews(String schoolId, {String? employeeId}) async {
    final conn = await _db.connection();
    var sql = 'SELECT * FROM hr_performance_reviews WHERE school_id = :schoolId';
    final params = <String, dynamic>{'schoolId': schoolId};
    if (employeeId != null) {
      sql += ' AND employee_id = :emp';
      params['emp'] = employeeId;
    }
    final result = await conn.execute(sql, params);
    return result.rows.map((r) {
      final d = r.assoc();
      return PerformanceReview(
        id: d['id'] ?? '',
        schoolId: d['school_id'] ?? '',
        employeeId: d['employee_id'] ?? '',
        reviewPeriod: d['review_period'] ?? '',
        overallRating: double.tryParse('${d['overall_rating']}') ?? 0,
        comments: d['comments'] ?? '',
        reviewerId: d['reviewer_id'] ?? '',
        status: d['status'] ?? 'DRAFT',
        metrics: _parseJsonColumn(d['metrics_json']),
      );
    }).toList();
  }

  @override
  Future<PerformanceReview> saveReview(PerformanceReview review) async {
    final conn = await _db.connection();
    await conn.execute(
      '''
      INSERT INTO hr_performance_reviews (id, school_id, employee_id, review_period, overall_rating, comments, reviewer_id, status, metrics_json)
      VALUES (:id, :schoolId, :emp, :period, :rating, :comments, :reviewer, :status, :metrics)
      ON DUPLICATE KEY UPDATE overall_rating = VALUES(overall_rating), status = VALUES(status), comments = VALUES(comments)
      ''',
      {
        'id': review.id,
        'schoolId': review.schoolId,
        'emp': review.employeeId,
        'period': review.reviewPeriod,
        'rating': review.overallRating.toStringAsFixed(2),
        'comments': review.comments,
        'reviewer': review.reviewerId,
        'status': review.status,
        'metrics': review.metrics == null ? null : jsonEncode(review.metrics),
      },
    );
    return review;
  }

  @override
  Future<List<DisciplinaryRecord>> listDisciplinary(String schoolId, {String? employeeId}) async {
    final conn = await _db.connection();
    var sql = 'SELECT * FROM hr_disciplinary_records WHERE school_id = :schoolId';
    final params = <String, dynamic>{'schoolId': schoolId};
    if (employeeId != null) {
      sql += ' AND employee_id = :emp';
      params['emp'] = employeeId;
    }
    final result = await conn.execute(sql, params);
    return result.rows.map((r) {
      final d = r.assoc();
      return DisciplinaryRecord(
        id: d['id'] ?? '',
        schoolId: d['school_id'] ?? '',
        employeeId: d['employee_id'] ?? '',
        actionType: d['incident_type'] ?? '',
        description: d['description'] ?? '',
        date: d['incident_date']?.toString() ?? '',
        status: d['status'] ?? 'OPEN',
      );
    }).toList();
  }

  @override
  Future<DisciplinaryRecord> saveDisciplinary(DisciplinaryRecord record) async {
    final conn = await _db.connection();
    await conn.execute(
      '''
      INSERT INTO hr_disciplinary_records (id, school_id, employee_id, incident_date, incident_type, description, action_taken, status)
      VALUES (:id, :schoolId, :emp, :date, :type, :desc, :action, :status)
      ON DUPLICATE KEY UPDATE description = VALUES(description), status = VALUES(status)
      ''',
      {
        'id': record.id,
        'schoolId': record.schoolId,
        'emp': record.employeeId,
        'date': record.date,
        'type': record.actionType,
        'desc': record.description,
        'action': record.description,
        'status': record.status,
      },
    );
    return record;
  }

  @override
  Future<List<PromotionTransfer>> listPromotions(String schoolId, {String? employeeId}) async {
    final conn = await _db.connection();
    var sql = 'SELECT * FROM hr_promotion_transfers WHERE school_id = :schoolId';
    final params = <String, dynamic>{'schoolId': schoolId};
    if (employeeId != null) {
      sql += ' AND employee_id = :emp';
      params['emp'] = employeeId;
    }
    final result = await conn.execute(sql, params);
    return result.rows.map((r) {
      final d = r.assoc();
      return PromotionTransfer(
        id: d['id'] ?? '',
        schoolId: d['school_id'] ?? '',
        employeeId: d['employee_id'] ?? '',
        changeType: 'PROMOTION',
        fromRole: d['from_role'] ?? '',
        toRole: d['to_role'] ?? '',
        fromDepartment: '',
        toDepartment: '',
        effectiveDate: d['effective_date']?.toString() ?? '',
        reason: d['status'] ?? '',
      );
    }).toList();
  }

  @override
  Future<PromotionTransfer> savePromotion(PromotionTransfer record) async {
    final conn = await _db.connection();
    await conn.execute(
      '''
      INSERT INTO hr_promotion_transfers (id, school_id, employee_id, from_role, to_role, effective_date, status)
      VALUES (:id, :schoolId, :emp, :from, :to, :date, :status)
      ON DUPLICATE KEY UPDATE to_role = VALUES(to_role), status = VALUES(status)
      ''',
      {
        'id': record.id,
        'schoolId': record.schoolId,
        'emp': record.employeeId,
        'from': record.fromRole,
        'to': record.toRole,
        'date': record.effectiveDate,
        'status': record.changeType,
      },
    );
    return record;
  }

  @override
  Future<List<TrainingRecord>> listTraining(String schoolId, {String? employeeId}) async {
    final conn = await _db.connection();
    var sql = 'SELECT * FROM hr_training_records WHERE school_id = :schoolId';
    final params = <String, dynamic>{'schoolId': schoolId};
    if (employeeId != null) {
      sql += ' AND employee_id = :emp';
      params['emp'] = employeeId;
    }
    final result = await conn.execute(sql, params);
    return result.rows.map((r) {
      final d = r.assoc();
      return TrainingRecord(
        id: d['id'] ?? '',
        schoolId: d['school_id'] ?? '',
        employeeId: d['employee_id'] ?? '',
        title: d['training_name'] ?? '',
        trainingType: d['provider'] ?? '',
        startDate: d['start_date']?.toString() ?? '',
        endDate: d['end_date']?.toString() ?? '',
        status: d['status'] ?? 'PLANNED',
      );
    }).toList();
  }

  @override
  Future<TrainingRecord> saveTraining(TrainingRecord record) async {
    final conn = await _db.connection();
    await conn.execute(
      '''
      INSERT INTO hr_training_records (id, school_id, employee_id, training_name, provider, start_date, end_date, status)
      VALUES (:id, :schoolId, :emp, :name, :provider, :start, :end, :status)
      ON DUPLICATE KEY UPDATE status = VALUES(status)
      ''',
      {
        'id': record.id,
        'schoolId': record.schoolId,
        'emp': record.employeeId,
        'name': record.title,
        'provider': record.trainingType,
        'start': record.startDate,
        'end': record.endDate,
        'status': record.status,
      },
    );
    return record;
  }
}
