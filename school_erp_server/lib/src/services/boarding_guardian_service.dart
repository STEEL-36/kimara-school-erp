import 'package:school_erp_server/src/models/boarding_guardian.dart';
import 'package:school_erp_server/src/models/head_boarding.dart';
import 'package:school_erp_server/src/repositories/boarding_guardian_repository.dart';
import 'package:school_erp_server/src/repositories/head_boarding_repository.dart';
import 'package:school_erp_server/src/services/discipline_officer_service.dart';

class BoardingGuardianService {
  BoardingGuardianService(this._boardingRepo, this._guardianRepo);

  final HeadBoardingRepository _boardingRepo;
  final BoardingGuardianRepository _guardianRepo;
  DisciplineOfficerService? _discipline;

  void bindDisciplineOfficer(DisciplineOfficerService? service) {
    _discipline = service;
  }

  Future<Map<String, dynamic>> dashboardOverview(String userId) async {
    final assignment = await _guardianRepo.assignmentForUser(userId);
    if (assignment == null) {
      return {'error': 'No hostel assignment found for this account.'};
    }

    final students = await _studentsForAssignment(assignment);
    final today = DateTime.now().toIso8601String().split('T').first;
    final attendance = await _attendanceForHostel(assignment.hostelId, date: today);
    final leave = await _leaveForHostel(assignment.hostelId);
    final sick = (await _boardingRepo.listSickBay()).where((s) => _studentIdsForHostel(students).contains(s.studentId)).toList();
    final discipline = (await _boardingRepo.listDiscipline()).where((d) => _studentIdsForHostel(students).contains(d.studentId)).toList();
    final maintenance = (await _boardingRepo.listMaintenance()).where((m) => m.hostelId == assignment.hostelId).toList();
    final missing = attendance.where((a) => a.status == 'MISSING').length;
    final present = attendance.where((a) => a.status == 'PRESENT').length;
    final absent = attendance.where((a) => a.status == 'ABSENT').length;
    final onLeave = attendance.where((a) => a.status == 'AUTHORIZED_LEAVE' || a.status == 'LEAVE').length;
    final sickCount = attendance.where((a) => a.status == 'SICK').length;

    final hostel = (await _boardingRepo.listHostels()).firstWhere((h) => h.id == assignment.hostelId);
    final rooms = (await _boardingRepo.listRooms(hostelId: assignment.hostelId))
        .where((r) => assignment.assignedRooms.isEmpty || assignment.assignedRooms.contains(r.roomNumber))
        .toList();
    final occupied = rooms.fold<int>(0, (s, r) => s + r.occupied);
    final capacity = rooms.fold<int>(0, (s, r) => s + r.capacity);

    final alerts = <Map<String, dynamic>>[];
    if (missing > 0) alerts.add({'title': '$missing missing student(s) today', 'type': 'MISSING', 'priority': 'HIGH'});
    if (sick.isNotEmpty) alerts.add({'title': '${sick.length} medical case(s) active', 'type': 'MEDICAL', 'priority': 'HIGH'});
    if (discipline.any((d) => d.status == 'ACTIVE')) alerts.add({'title': 'Active discipline case(s)', 'type': 'DISCIPLINE', 'priority': 'MEDIUM'});
    if (maintenance.any((m) => m.status == 'OPEN')) alerts.add({'title': 'Open maintenance issue(s)', 'type': 'MAINTENANCE', 'priority': 'MEDIUM'});

    return {
      'assignment': {
        'roleTitle': assignment.roleTitle,
        'hostelId': assignment.hostelId,
        'hostelName': assignment.hostelName.isNotEmpty ? assignment.hostelName : hostel.name,
        'hostelGender': hostel.gender,
        'assignedRooms': assignment.assignedRooms,
        'assignedBlocks': assignment.assignedBlocks,
        'totalStudentsUnderCare': students.length,
        'occupiedBeds': occupied,
        'vacantBeds': capacity - occupied,
      },
      'dailySummary': {
        'studentsPresent': present,
        'studentsAbsent': absent,
        'studentsOnLeave': onLeave + leave.length,
        'sickStudents': sickCount > 0 ? sickCount : sick.length,
        'missingStudents': missing,
      },
      'alerts': alerts,
      'notifications': alerts,
    };
  }

  Future<List<Map<String, dynamic>>> assignedStudents(String userId) async {
    final assignment = await _requireAssignment(userId);
    final students = await _studentsForAssignment(assignment);
    return students.map((s) {
      final json = s.toJson();
      json['admissionNumber'] = _guardianRepo.admissionNumberFor(s.studentId);
      return json;
    }).toList();
  }

  Future<List<HostelAttendanceRecord>> listAttendance(String userId, {String? date, String? session}) async {
    final assignment = await _requireAssignment(userId);
    final records = await _attendanceForHostel(assignment.hostelId, date: date, session: session);
    return records;
  }

  Future<HostelAttendanceRecord> recordAttendance(String userId, Map<String, dynamic> body) async {
    final assignment = await _requireAssignment(userId);
    final studentId = body['studentId'] as String? ?? '';
    if (!await _studentInHostel(studentId, assignment)) {
      throw StateError('Student not in your assigned hostel');
    }
    final status = body['status'] as String? ?? 'PRESENT';
    final session = body['session'] as String? ?? 'MORNING';
    final id = body['id'] as String? ?? 'gatt-${DateTime.now().millisecondsSinceEpoch}';
    final record = await _boardingRepo.saveAttendance(HostelAttendanceRecord.fromJson({
      ...body,
      'id': id,
      'date': body['date'] ?? DateTime.now().toIso8601String().split('T').first,
      'session': session,
      'status': status,
    }));

    if (status == 'MISSING') {
      final alert = await _guardianRepo.saveMissingAlert(MissingStudentAlert(
        id: 'msa-${DateTime.now().millisecondsSinceEpoch}',
        guardianUserId: userId,
        studentId: studentId,
        studentName: body['studentName'] as String? ?? '',
        session: session,
        alertDate: DateTime.now().toIso8601String().split('T').first,
        notifiedHead: true,
        notifiedAdmin: true,
      ));
      await _boardingRepo.saveNotice(BoardingNotice.fromJson({
        'id': 'bn-missing-${alert.id}',
        'recipientType': 'HEAD_BOARDING',
        'subject': 'Missing student alert',
        'message': '${alert.studentName} marked missing during $session roll call',
        'channel': 'APP',
        'status': 'SENT',
        'createdAt': DateTime.now().toUtc().toIso8601String(),
      }));
    }
    return record;
  }

  /// Bulk hostel roll call — one request for the full roster.
  Future<Map<String, dynamic>> recordAttendanceBatch(String userId, Map<String, dynamic> body) async {
    final session = body['session'] as String? ?? 'MORNING';
    final date = body['date'] as String? ?? DateTime.now().toIso8601String().split('T').first;
    final entries = body['entries'] as List<dynamic>? ?? [];
    var saved = 0;
    var missingAlerts = 0;
    for (final raw in entries) {
      final entry = Map<String, dynamic>.from(raw as Map);
      await recordAttendance(userId, {...entry, 'session': session, 'date': date});
      saved++;
      if (entry['status'] == 'MISSING') missingAlerts++;
    }
    return {'saved': saved, 'missingAlerts': missingAlerts};
  }

  Future<List<WelfareNote>> listWelfareNotes(String userId) => _guardianRepo.listWelfareNotes(userId);

  Future<WelfareNote> saveWelfareNote(String userId, Map<String, dynamic> body) async {
    final assignment = await _requireAssignment(userId);
    final studentId = body['studentId'] as String? ?? '';
    if (!await _studentInHostel(studentId, assignment)) throw StateError('Student not in your assigned hostel');
    final id = body['id'] as String? ?? 'wn-${DateTime.now().millisecondsSinceEpoch}';
    final note = await _guardianRepo.saveWelfareNote(WelfareNote.fromJson({
      ...body,
      'id': id,
      'guardianUserId': userId,
      'recordDate': body['recordDate'] ?? DateTime.now().toIso8601String().split('T').first,
      'visibility': 'HEAD_BOARDING',
    }));
    await _boardingRepo.saveWelfareRecord(WelfareRecord.fromJson({
      'id': 'wlf-g-$id',
      'studentId': studentId,
      'studentName': body['studentName'] ?? '',
      'recordType': body['noteType'] ?? 'WELFARE',
      'description': body['description'] ?? '',
      'followUp': 'Reported by matron/patron',
      'status': 'OPEN',
      'recordDate': note.recordDate,
    }));
    return note;
  }

  Future<List<GuardianHealthReport>> listHealthReports(String userId) => _guardianRepo.listHealthReports(userId);

  Future<GuardianHealthReport> saveHealthReport(String userId, Map<String, dynamic> body) async {
    final assignment = await _requireAssignment(userId);
    final studentId = body['studentId'] as String? ?? '';
    if (!await _studentInHostel(studentId, assignment)) throw StateError('Student not in your assigned hostel');
    final id = body['id'] as String? ?? 'ghr-${DateTime.now().millisecondsSinceEpoch}';
    final report = await _guardianRepo.saveHealthReport(GuardianHealthReport.fromJson({
      ...body,
      'id': id,
      'guardianUserId': userId,
      'reportDate': body['reportDate'] ?? DateTime.now().toIso8601String().split('T').first,
    }));
    final escalation = body['escalation'] as String? ?? 'NONE';
    if (escalation == 'NURSE' || escalation == 'HEAD_BOARDING' || escalation == 'ADMIN') {
      await _boardingRepo.saveSickBay(SickBayRecord.fromJson({
        'id': 'sck-g-$id',
        'studentId': studentId,
        'studentName': body['studentName'] ?? '',
        'symptoms': body['symptoms'] ?? '',
        'dateReported': report.reportDate,
        'treatmentGiven': body['actionTaken'] ?? '',
        'referralStatus': escalation == 'NURSE' ? 'REFERRED_NURSE' : 'ESCALATED',
        'chronicCondition': false,
      }));
    }
    return report;
  }

  Future<List<HostelDisciplineRecord>> listDiscipline(String userId) async {
    final assignment = await _requireAssignment(userId);
    final students = await _studentsForAssignment(assignment);
    final ids = students.map((s) => s.studentId).toSet();
    return (await _boardingRepo.listDiscipline()).where((d) => ids.contains(d.studentId)).toList();
  }

  Future<HostelDisciplineRecord> saveDiscipline(String userId, Map<String, dynamic> body) async {
    final assignment = await _requireAssignment(userId);
    final studentId = body['studentId'] as String? ?? '';
    if (!await _studentInHostel(studentId, assignment)) throw StateError('Student not in your assigned hostel');
    final action = body['actionTaken'] as String? ?? 'Verbal warning';
    if (!{'Verbal warning', 'Verbal Warning', 'Written warning recommendation', 'Written Warning Recommendation', 'Referral to Head Matron/Patron'}.contains(action)) {
      throw StateError('Action requires head matron/patron approval');
    }
    final id = body['id'] as String? ?? 'dsc-g-${DateTime.now().millisecondsSinceEpoch}';
    final saved = await _boardingRepo.saveDiscipline(HostelDisciplineRecord.fromJson({
      ...body,
      'id': id,
      'incidentDate': body['incidentDate'] ?? DateTime.now().toIso8601String().split('T').first,
      'status': action.toLowerCase().contains('referral') ? 'REFERRED' : 'WARNING',
    }));
    if (_discipline != null &&
        (action.toLowerCase().contains('referral') || body['forwardToDisciplineOffice'] == true)) {
      await _discipline!.submitStaffReport(
        schoolId: '${body['schoolId'] ?? 'sch-1'}',
        reporterUserId: userId,
        reporterName: '${body['reporterName'] ?? assignment.roleTitle}',
        reporterRole: 'boardingGuardian',
        body: {
          ...body,
          'studentId': saved.studentId,
          'studentName': saved.studentName,
          'incidentCategory': saved.incidentType.isNotEmpty ? saved.incidentType : 'HOSTEL_MISCONDUCT',
          'incidentDescription': '${saved.description} ($action)',
        },
      );
    }
    return saved;
  }

  Future<List<RoomInspectionReport>> listInspections(String userId) => _guardianRepo.listInspections(userId);

  Future<RoomInspectionReport> saveInspection(String userId, Map<String, dynamic> body) async {
    final assignment = await _requireAssignment(userId);
    final id = body['id'] as String? ?? 'rinsp-${DateTime.now().millisecondsSinceEpoch}';
    return _guardianRepo.saveInspection(RoomInspectionReport.fromJson({
      ...body,
      'id': id,
      'guardianUserId': userId,
      'hostelId': assignment.hostelId,
      'inspectionDate': body['inspectionDate'] ?? DateTime.now().toIso8601String().split('T').first,
    }));
  }

  Future<List<LeaveRequest>> listLeave(String userId) async {
    final assignment = await _requireAssignment(userId);
    return _leaveForHostel(assignment.hostelId);
  }

  Future<LeaveVerification> verifyLeave(String userId, Map<String, dynamic> body) async {
    await _requireAssignment(userId);
    final id = body['id'] as String? ?? 'lvv-${DateTime.now().millisecondsSinceEpoch}';
    return _guardianRepo.saveLeaveVerification(LeaveVerification(
      id: id,
      leaveRequestId: body['leaveRequestId'] as String? ?? '',
      studentId: body['studentId'] as String? ?? '',
      verificationType: body['verificationType'] as String? ?? 'DEPARTURE',
      verifiedAt: DateTime.now().toUtc().toIso8601String(),
      verifiedBy: userId,
    ));
  }

  Future<List<VisitorRecord>> listVisitors(String userId) async {
    final assignment = await _requireAssignment(userId);
    final students = await _studentsForAssignment(assignment);
    final ids = students.map((s) => s.studentId).toSet();
    return (await _boardingRepo.listVisitors()).where((v) => ids.contains(v.studentId)).toList();
  }

  Future<VisitorRecord> saveVisitor(String userId, Map<String, dynamic> body) async {
    final assignment = await _requireAssignment(userId);
    final studentId = body['studentId'] as String? ?? '';
    if (!await _studentInHostel(studentId, assignment)) throw StateError('Student not in your assigned hostel');
    final id = body['id'] as String? ?? 'vis-g-${DateTime.now().millisecondsSinceEpoch}';
    return _boardingRepo.saveVisitor(VisitorRecord.fromJson({...body, 'id': id, 'authorized': false, 'status': 'PENDING'}));
  }

  Future<List<HostelMaintenanceRequest>> listMaintenance(String userId) async {
    final assignment = await _requireAssignment(userId);
    return (await _boardingRepo.listMaintenance()).where((m) => m.hostelId == assignment.hostelId).toList();
  }

  Future<HostelMaintenanceRequest> saveMaintenance(String userId, Map<String, dynamic> body) async {
    final assignment = await _requireAssignment(userId);
    final id = body['id'] as String? ?? 'mnt-g-${DateTime.now().millisecondsSinceEpoch}';
    return _boardingRepo.saveMaintenance(HostelMaintenanceRequest.fromJson({
      ...body,
      'id': id,
      'hostelId': assignment.hostelId,
      'hostelName': assignment.hostelName,
      'reportedDate': body['reportedDate'] ?? DateTime.now().toIso8601String().split('T').first,
      'status': 'OPEN',
    }));
  }

  Future<Map<String, dynamic>> personalReports(String userId) async {
    final assignment = await _requireAssignment(userId);
    final today = DateTime.now().toIso8601String().split('T').first;
    final attendance = await _attendanceForHostel(assignment.hostelId, date: today);
    return {
      'attendanceReport': attendance.map((a) => a.toJson()).toList(),
      'missingStudentReport': (await _guardianRepo.listMissingAlerts(userId)).map((a) => a.toJson()).toList(),
      'welfareSummary': (await _guardianRepo.listWelfareNotes(userId)).map((n) => n.toJson()).toList(),
      'disciplineCases': (await listDiscipline(userId)).map((d) => d.toJson()).toList(),
      'inspectionReports': (await listInspections(userId)).map((i) => i.toJson()).toList(),
      'healthReports': (await listHealthReports(userId)).map((h) => h.toJson()).toList(),
    };
  }

  Future<List<BoardingStudentProfile>> _studentsForAssignment(GuardianAssignment assignment) async {
    final students = await _boardingRepo.listStudents();
    return students.where((s) => s.hostelName == assignment.hostelName).toList();
  }

  Future<List<HostelAttendanceRecord>> _attendanceForHostel(String hostelId, {String? date, String? session}) async {
    final assignment = (await _boardingRepo.listHostels()).firstWhere((h) => h.id == hostelId);
    final students = (await _boardingRepo.listStudents()).where((s) => s.hostelName == assignment.name).map((s) => s.studentId).toSet();
    final records = await _boardingRepo.listAttendance(date: date, session: session);
    return records.where((r) => students.contains(r.studentId)).toList();
  }

  Future<List<LeaveRequest>> _leaveForHostel(String hostelId) async {
    final assignment = (await _boardingRepo.listHostels()).firstWhere((h) => h.id == hostelId);
    final students = (await _boardingRepo.listStudents()).where((s) => s.hostelName == assignment.name).map((s) => s.studentId).toSet();
    return (await _boardingRepo.listLeaveRequests()).where((l) => students.contains(l.studentId)).toList();
  }

  Set<String> _studentIdsForHostel(List<BoardingStudentProfile> students) => students.map((s) => s.studentId).toSet();

  Future<bool> _studentInHostel(String studentId, GuardianAssignment assignment) async {
    final students = await _studentsForAssignment(assignment);
    return students.any((s) => s.studentId == studentId);
  }

  Future<GuardianAssignment> _requireAssignment(String userId) async {
    final assignment = await _guardianRepo.assignmentForUser(userId);
    if (assignment == null) {
      throw StateError('No hostel assignment found for this account. Assign a matron/patron to a hostel in Head matron / boarding settings.');
    }
    return assignment;
  }
}
