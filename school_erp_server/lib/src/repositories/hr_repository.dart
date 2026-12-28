import 'package:school_erp_server/src/models/hr_models.dart';

abstract class HrRepository {
  Future<List<Department>> listDepartments(String schoolId);
  Future<Department> saveDepartment(Department dept);

  Future<List<Employee>> listEmployees(String schoolId, {String? status, String? departmentId});
  Future<Employee?> getEmployee(String id);
  Future<Employee?> getEmployeeByUserId(String userId);
  Future<Employee> saveEmployee(Employee employee);

  Future<List<StaffDocument>> listDocuments(String employeeId);
  Future<Map<String, String>> mapPassportPhotoDocumentIds(String schoolId);
  Future<StaffDocument?> getDocument(String id);
  Future<StaffDocument> saveDocument(StaffDocument doc);

  Future<List<StaffAttendanceRecord>> listAttendance(String schoolId, {String? employeeId, String? date});
  Future<StaffAttendanceRecord> saveAttendance(StaffAttendanceRecord record);

  Future<List<StaffLeaveRequest>> listLeaveRequests(String schoolId, {String? status, String? employeeId});
  Future<StaffLeaveRequest?> getLeaveRequest(String id);
  Future<StaffLeaveRequest> saveLeaveRequest(StaffLeaveRequest request);

  Future<List<StaffLoan>> listLoans(String schoolId, {String? employeeId, String? status});
  Future<StaffLoan> saveLoan(StaffLoan loan);

  Future<List<PayrollRun>> listPayrollRuns(String schoolId);
  Future<PayrollRun> savePayrollRun(PayrollRun run);
  Future<List<Payslip>> listPayslips(String payrollRunId);
  Future<List<Payslip>> listPayslipsForEmployee(String employeeId);
  Future<Payslip?> getPayslip(String id);
  Future<Payslip> savePayslip(Payslip slip);

  Future<List<PerformanceReview>> listReviews(String schoolId, {String? employeeId});
  Future<PerformanceReview> saveReview(PerformanceReview review);

  Future<List<DisciplinaryRecord>> listDisciplinary(String schoolId, {String? employeeId});
  Future<DisciplinaryRecord> saveDisciplinary(DisciplinaryRecord record);

  Future<List<PromotionTransfer>> listPromotions(String schoolId, {String? employeeId});
  Future<PromotionTransfer> savePromotion(PromotionTransfer record);

  Future<List<TrainingRecord>> listTraining(String schoolId, {String? employeeId});
  Future<TrainingRecord> saveTraining(TrainingRecord record);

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

class InMemoryHrRepository implements HrRepository {
  static final shared = InMemoryHrRepository._();
  InMemoryHrRepository._();
  factory InMemoryHrRepository.test() => InMemoryHrRepository._();

  final _departments = <String, Department>{};
  final _employees = <String, Employee>{};
  final _documents = <String, StaffDocument>{};
  final _attendance = <String, StaffAttendanceRecord>{};
  final _leave = <String, StaffLeaveRequest>{};
  final _loans = <String, StaffLoan>{};
  final _payrollRuns = <String, PayrollRun>{};
  final _payslips = <String, Payslip>{};
  final _reviews = <String, PerformanceReview>{};
  final _disciplinary = <String, DisciplinaryRecord>{};
  final _promotions = <String, PromotionTransfer>{};
  final _training = <String, TrainingRecord>{};
  final _audit = <Map<String, dynamic>>[];

  static void seedDemo([InMemoryHrRepository? target]) {
    final repo = target ?? shared;
    if (repo._employees.isNotEmpty) return;
    const schoolId = 'sch-1';

    for (final d in [
      ('dept-admin', 'Administration', 'ADMIN'),
      ('dept-acad', 'Academics', 'ACAD'),
      ('dept-fin', 'Finance', 'FIN'),
      ('dept-sec', 'Security', 'SEC'),
      ('dept-hostel', 'Boarding', 'BOARD'),
      ('dept-health', 'Health', 'HEALTH'),
      ('dept-transport', 'Transport', 'TRANS'),
      ('dept-kitchen', 'Kitchen', 'KIT'),
      ('dept-ict', 'ICT', 'ICT'),
    ]) {
      repo._departments[d.$1] = Department(id: d.$1, schoolId: schoolId, name: d.$2, code: d.$3);
    }

    final staff = [
      ('emp-hm', 'EMP-001', 'Grace', 'Mwangi', 'headmaster', 'dept-admin', 2500000, 'demo-headmaster'),
      ('emp-am', 'EMP-002', 'John', 'Kimaro', 'academicMaster', 'dept-acad', 2200000, 'demo-academic'),
      ('emp-ct', 'EMP-003', 'Mary', 'Ndege', 'classTeacher', 'dept-acad', 1200000, 'demo-teacher'),
      ('emp-acc', 'EMP-004', 'Peter', 'Otieno', 'accountsStaff', 'dept-fin', 1500000, 'demo-accounts'),
      ('emp-doc', 'EMP-005', 'Sarah', 'Mollel', 'schoolDoctor', 'dept-health', 1800000, 'demo-health'),
      ('emp-sec', 'EMP-006', 'James', 'Kassim', 'headSecurity', 'dept-sec', 1400000, 'demo-security'),
    ];

    for (final s in staff.indexed) {
      final index = s.$1 + 1;
      final employee = s.$2;
      repo._employees[employee.$1] = Employee(
        id: employee.$1,
        schoolId: schoolId,
        userId: employee.$8,
        employeeNumber: employee.$2,
        firstName: employee.$3,
        lastName: employee.$4,
        gender: 'FEMALE',
        dateOfBirth: '1985-03-15',
        phone: '+255712000000',
        email: '${employee.$3.toLowerCase()}@schoolerp.com',
        address: 'Dar es Salaam',
        nationalId: '19850315-00001-${index.toString().padLeft(5, '0')}-1${index % 10}',
        tinNumber: 'TIN-${employee.$2}',
        nssfNumber: 'NSSF-${employee.$2}',
        departmentId: employee.$6,
        roleId: employee.$5,
        employmentType: EmploymentType.permanent,
        hireDate: '2020-01-15',
        status: EmployeeStatus.active,
        emergencyContact: 'Spouse +255700000000',
        basicSalary: employee.$7.toDouble(),
        createdAt: DateTime.now().toUtc().toIso8601String(),
      );
    }

    repo._reviews['rev-1'] = PerformanceReview(
      id: 'rev-1',
      schoolId: schoolId,
      employeeId: 'emp-ct',
      reviewPeriod: '2025 H1',
      overallRating: 4.2,
      comments: 'Strong classroom results',
      reviewerId: 'demo-academic',
      status: 'COMPLETED',
      metrics: {'attendance': 95, 'studentResults': 88},
    );

    repo._disciplinary['disc-1'] = DisciplinaryRecord(
      id: 'disc-1',
      schoolId: schoolId,
      employeeId: 'emp-sec',
      actionType: 'WARNING',
      description: 'Late reporting duty',
      date: '2025-05-10',
      status: 'CLOSED',
    );

    repo._training['tr-1'] = TrainingRecord(
      id: 'tr-1',
      schoolId: schoolId,
      employeeId: 'emp-ct',
      title: 'ICT in Education Workshop',
      trainingType: 'WORKSHOP',
      startDate: '2025-04-01',
      endDate: '2025-04-03',
      status: 'COMPLETED',
    );

    repo._attendance['att-seed-1'] = StaffAttendanceRecord(
      id: 'att-seed-1',
      schoolId: schoolId,
      employeeId: 'emp-hm',
      date: DateTime.now().toIso8601String().substring(0, 10),
      checkIn: '07:55',
      checkOut: '16:30',
      status: 'PRESENT',
      source: 'MANUAL',
    );

    repo._loans['loan-1'] = StaffLoan(
      id: 'loan-1',
      schoolId: schoolId,
      employeeId: 'emp-ct',
      loanType: 'SALARY_ADVANCE',
      amount: 500000,
      balance: 300000,
      monthlyDeduction: 100000,
      startDate: '2025-04-01',
      status: 'ACTIVE',
    );
  }

  @override
  Future<List<Department>> listDepartments(String schoolId) async =>
      _departments.values.where((d) => d.schoolId == schoolId).toList();

  @override
  Future<Department> saveDepartment(Department dept) async {
    _departments[dept.id] = dept;
    return dept;
  }

  @override
  Future<List<Employee>> listEmployees(String schoolId, {String? status, String? departmentId}) async {
    return _employees.values.where((e) {
      if (e.schoolId != schoolId) return false;
      if (status != null && e.status.wire != status) return false;
      if (departmentId != null && e.departmentId != departmentId) return false;
      return true;
    }).toList();
  }

  @override
  Future<Employee?> getEmployee(String id) async => _employees[id];

  @override
  Future<Employee?> getEmployeeByUserId(String userId) async {
    for (final e in _employees.values) {
      if (e.userId == userId) return e;
    }
    return null;
  }

  @override
  Future<Employee> saveEmployee(Employee employee) async {
    _employees[employee.id] = employee;
    return employee;
  }

  @override
  Future<List<StaffDocument>> listDocuments(String employeeId) async => _documents.values
      .where((d) => d.employeeId == employeeId)
      .map((d) => StaffDocument(
            id: d.id,
            schoolId: d.schoolId,
            employeeId: d.employeeId,
            documentType: d.documentType,
            fileName: d.fileName,
            fileUrl: d.fileUrl,
            version: d.version,
            uploadedAt: d.uploadedAt,
            mimeType: d.mimeType,
          ))
      .toList();

  @override
  Future<Map<String, String>> mapPassportPhotoDocumentIds(String schoolId) async {
    final map = <String, String>{};
    for (final doc in _documents.values) {
      if (doc.schoolId != schoolId || doc.documentType != 'PASSPORT_PHOTO') continue;
      map[doc.employeeId] = doc.id;
    }
    return map;
  }

  @override
  Future<StaffDocument?> getDocument(String id) async => _documents[id];

  @override
  Future<StaffDocument> saveDocument(StaffDocument doc) async {
    _documents[doc.id] = doc;
    return doc;
  }

  @override
  Future<List<StaffAttendanceRecord>> listAttendance(String schoolId, {String? employeeId, String? date}) async {
    return _attendance.values.where((a) {
      if (a.schoolId != schoolId) return false;
      if (employeeId != null && a.employeeId != employeeId) return false;
      if (date != null && a.date != date) return false;
      return true;
    }).toList();
  }

  @override
  Future<StaffAttendanceRecord> saveAttendance(StaffAttendanceRecord record) async {
    _attendance[record.id] = record;
    return record;
  }

  @override
  Future<List<StaffLeaveRequest>> listLeaveRequests(String schoolId, {String? status, String? employeeId}) async {
    return _leave.values.where((l) {
      if (l.schoolId != schoolId) return false;
      if (status != null && l.status != status) return false;
      if (employeeId != null && l.employeeId != employeeId) return false;
      return true;
    }).toList();
  }

  @override
  Future<StaffLeaveRequest?> getLeaveRequest(String id) async => _leave[id];

  @override
  Future<StaffLeaveRequest> saveLeaveRequest(StaffLeaveRequest request) async {
    _leave[request.id] = request;
    return request;
  }

  @override
  Future<List<StaffLoan>> listLoans(String schoolId, {String? employeeId, String? status}) async {
    return _loans.values.where((l) {
      if (l.schoolId != schoolId) return false;
      if (employeeId != null && l.employeeId != employeeId) return false;
      if (status != null && l.status != status) return false;
      return true;
    }).toList();
  }

  @override
  Future<StaffLoan> saveLoan(StaffLoan loan) async {
    _loans[loan.id] = loan;
    return loan;
  }

  @override
  Future<List<PayrollRun>> listPayrollRuns(String schoolId) async =>
      _payrollRuns.values.where((p) => p.schoolId == schoolId).toList();

  @override
  Future<PayrollRun> savePayrollRun(PayrollRun run) async {
    _payrollRuns[run.id] = run;
    return run;
  }

  @override
  Future<List<Payslip>> listPayslips(String payrollRunId) async =>
      _payslips.values.where((p) => p.payrollRunId == payrollRunId).toList();

  @override
  Future<List<Payslip>> listPayslipsForEmployee(String employeeId) async =>
      _payslips.values.where((p) => p.employeeId == employeeId).toList();

  @override
  Future<Payslip?> getPayslip(String id) async => _payslips[id];

  @override
  Future<Payslip> savePayslip(Payslip slip) async {
    _payslips[slip.id] = slip;
    return slip;
  }

  @override
  Future<List<PerformanceReview>> listReviews(String schoolId, {String? employeeId}) async {
    return _reviews.values.where((r) {
      if (r.schoolId != schoolId) return false;
      if (employeeId != null && r.employeeId != employeeId) return false;
      return true;
    }).toList();
  }

  @override
  Future<PerformanceReview> saveReview(PerformanceReview review) async {
    _reviews[review.id] = review;
    return review;
  }

  @override
  Future<List<DisciplinaryRecord>> listDisciplinary(String schoolId, {String? employeeId}) async {
    return _disciplinary.values.where((d) {
      if (d.schoolId != schoolId) return false;
      if (employeeId != null && d.employeeId != employeeId) return false;
      return true;
    }).toList();
  }

  @override
  Future<DisciplinaryRecord> saveDisciplinary(DisciplinaryRecord record) async {
    _disciplinary[record.id] = record;
    return record;
  }

  @override
  Future<List<PromotionTransfer>> listPromotions(String schoolId, {String? employeeId}) async {
    return _promotions.values.where((p) {
      if (p.schoolId != schoolId) return false;
      if (employeeId != null && p.employeeId != employeeId) return false;
      return true;
    }).toList();
  }

  @override
  Future<PromotionTransfer> savePromotion(PromotionTransfer record) async {
    _promotions[record.id] = record;
    return record;
  }

  @override
  Future<List<TrainingRecord>> listTraining(String schoolId, {String? employeeId}) async {
    return _training.values.where((t) {
      if (t.schoolId != schoolId) return false;
      if (employeeId != null && t.employeeId != employeeId) return false;
      return true;
    }).toList();
  }

  @override
  Future<TrainingRecord> saveTraining(TrainingRecord record) async {
    _training[record.id] = record;
    return record;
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
