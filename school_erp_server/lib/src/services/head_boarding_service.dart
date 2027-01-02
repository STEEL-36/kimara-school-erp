import 'package:school_erp_server/src/models/head_boarding.dart';
import 'package:school_erp_server/src/models/student_registration.dart';
import 'package:school_erp_server/src/repositories/head_boarding_repository.dart';
import 'package:school_erp_server/src/repositories/student_repository.dart';
import 'package:school_erp_server/src/services/discipline_officer_service.dart';

class HeadBoardingService {
  HeadBoardingService(this._repo, {StudentRepository? students}) : _students = students;

  final HeadBoardingRepository _repo;
  final StudentRepository? _students;
  DisciplineOfficerService? _discipline;

  void bindDisciplineOfficer(DisciplineOfficerService? service) {
    _discipline = service;
  }

  Future<Map<String, dynamic>> dashboardOverview() async {
    final hostels = await _repo.listHostels();
    final students = await _repo.listStudents();
    final sickBay = await _repo.listSickBay();
    final welfare = await _repo.listWelfareRecords();
    final discipline = await _repo.listDiscipline();
    final leave = await _repo.listLeaveRequests();
    final visitors = await _repo.listVisitors();
    final maintenance = await _repo.listMaintenance();
    final attendance = await _repo.listAttendance(date: DateTime.now().toIso8601String().split('T').first);

    final totalCapacity = hostels.fold<int>(0, (s, h) => s + h.capacity);
    final totalOccupied = hostels.fold<int>(0, (s, h) => s + h.occupiedBeds);
    final utilization = totalCapacity == 0 ? 0.0 : (totalOccupied / totalCapacity) * 100;

    final sickStudents = sickBay.where((s) => s.referralStatus != 'DISCHARGED').length;
    final inIsolation = sickBay.where((s) => s.referralStatus == 'ISOLATION').length;
    final underCounseling = welfare.where((w) => w.recordType == 'COUNSELING' && w.status == 'IN_PROGRESS').length;
    final specialNeeds = students.where((s) => s.medicalNotes.isNotEmpty && s.medicalNotes != 'None').length;

    final activeDiscipline = discipline.where((d) => d.status == 'ACTIVE').length;
    final onWarning = discipline.where((d) => d.status == 'WARNING').length;
    final suspended = discipline.where((d) => d.status == 'SUSPENDED').length;

    final missingStudents = attendance.where((a) => a.status == 'MISSING').length;
    final pendingLeave = leave.where((l) => l.status == 'PENDING').length;
    final pendingVisitors = visitors.where((v) => v.status == 'PENDING').length;
    final openMaintenance = maintenance.where((m) => m.status == 'OPEN').length;

    final alerts = <Map<String, dynamic>>[];
    if (pendingLeave > 0) alerts.add({'title': '$pendingLeave leave request(s) pending approval', 'type': 'LEAVE', 'priority': 'HIGH'});
    if (sickStudents > 0) alerts.add({'title': '$sickStudents student(s) in sick bay', 'type': 'MEDICAL', 'priority': 'HIGH'});
    if (pendingVisitors > 0) alerts.add({'title': '$pendingVisitors visitor request(s) awaiting approval', 'type': 'VISITOR', 'priority': 'MEDIUM'});
    if (openMaintenance > 0) alerts.add({'title': '$openMaintenance maintenance request(s) open', 'type': 'MAINTENANCE', 'priority': 'MEDIUM'});
    if (missingStudents > 0) alerts.add({'title': '$missingStudents missing student alert(s) today', 'type': 'MISSING', 'priority': 'HIGH'});

    return {
      'hostelSummary': {
        'totalBoardingStudents': students.length,
        'totalHostels': hostels.length,
        'occupiedBeds': totalOccupied,
        'availableBeds': totalCapacity - totalOccupied,
        'capacityUtilization': double.parse(utilization.toStringAsFixed(1)),
      },
      'welfareSummary': {
        'sickStudents': sickStudents,
        'studentsInIsolation': inIsolation,
        'studentsUnderCounseling': underCounseling,
        'specialNeedsStudents': specialNeeds,
      },
      'disciplineSummary': {
        'activeDisciplineCases': activeDiscipline,
        'studentsOnWarning': onWarning,
        'suspendedStudents': suspended,
      },
      'notifications': alerts,
      'alerts': alerts,
      'hostels': hostels.map((h) => h.toJson()).toList(),
    };
  }

  Future<List<Hostel>> listHostels() => _repo.listHostels();
  Future<List<HostelRoom>> listRooms({String? hostelId}) => _repo.listRooms(hostelId: hostelId);
  Future<List<BedAllocation>> listAllocations() => _repo.listAllocations();

  Future<BedAllocation> assignBed(Map<String, dynamic> body) async {
    final id = body['id'] as String? ?? 'bal-${DateTime.now().millisecondsSinceEpoch}';
    final allocation = BedAllocation.fromJson({...body, 'id': id, 'status': 'OCCUPIED'});
    final saved = await _repo.saveAllocation(allocation);
    final studentId = body['studentId'] as String? ?? '';
    final students = _students;
    if (studentId.isNotEmpty && students != null) {
      final current = await students.getStudent(studentId);
      if (current != null) {
        final hostelName = body['hostelName'] as String? ?? body['hostelId'] as String? ?? current.assignedDormitory;
        final updated = StudentRegistration.fromJson({
          ...current.toJson(),
          'assignedDormitory': hostelName,
          'assignedRoom': body['roomName'] as String? ?? body['roomId'] as String? ?? current.assignedRoom,
          'assignedBed': body['bedLabel'] as String? ?? body['bed'] as String? ?? current.assignedBed,
          'boardingStatus': 'BOARDING',
          'studentType': current.studentType == 'DAY' ? 'BOARDING' : current.studentType,
        });
        await students.saveStudent(updated);
      }
    }
    return saved;
  }

  Future<List<RoomTransfer>> listTransfers() => _repo.listTransfers();

  Future<RoomTransfer> transferRoom(Map<String, dynamic> body) async {
    final id = body['id'] as String? ?? 'trf-${DateTime.now().millisecondsSinceEpoch}';
    return _repo.saveTransfer(RoomTransfer.fromJson({...body, 'id': id, 'transferDate': body['transferDate'] ?? DateTime.now().toIso8601String().split('T').first}));
  }

  Future<List<BoardingStudentProfile>> listStudents() => _repo.listStudents();
  Future<List<CheckInOutRecord>> listCheckInOut() => _repo.listCheckInOut();

  Future<CheckInOutRecord> saveCheckInOut(Map<String, dynamic> body) async {
    final id = body['id'] as String? ?? 'cio-${DateTime.now().millisecondsSinceEpoch}';
    return _repo.saveCheckInOut(CheckInOutRecord.fromJson({...body, 'id': id}));
  }

  Future<List<HostelAttendanceRecord>> listAttendance({String? date, String? session}) =>
      _repo.listAttendance(date: date, session: session);

  Future<HostelAttendanceRecord> recordAttendance(Map<String, dynamic> body) async {
    final id = body['id'] as String? ?? 'att-${DateTime.now().millisecondsSinceEpoch}';
    return _repo.saveAttendance(HostelAttendanceRecord.fromJson({
      ...body,
      'id': id,
      'date': body['date'] ?? DateTime.now().toIso8601String().split('T').first,
    }));
  }

  Future<Map<String, dynamic>> recordAttendanceBatch(Map<String, dynamic> body) async {
    final session = body['session'] as String? ?? 'MORNING';
    final date = body['date'] as String? ?? DateTime.now().toIso8601String().split('T').first;
    final entries = body['entries'] as List<dynamic>? ?? [];
    var saved = 0;
    for (final raw in entries) {
      final entry = Map<String, dynamic>.from(raw as Map);
      await recordAttendance({...entry, 'session': session, 'date': date});
      saved++;
    }
    return {'saved': saved};
  }

  Future<List<LeaveRequest>> listLeaveRequests() => _repo.listLeaveRequests();

  Future<LeaveRequest> reviewLeave(Map<String, dynamic> body) async {
    final id = body['id'] as String? ?? '';
    final items = await _repo.listLeaveRequests();
    final current = items.firstWhere((l) => l.id == id, orElse: () => throw StateError('Leave request not found'));
    return _repo.saveLeaveRequest(current.copyWith(status: body['status'] as String? ?? 'APPROVED'));
  }

  Future<List<WelfareRecord>> listWelfareRecords() => _repo.listWelfareRecords();

  Future<WelfareRecord> saveWelfareRecord(Map<String, dynamic> body) async {
    final id = body['id'] as String? ?? 'wlf-${DateTime.now().millisecondsSinceEpoch}';
    return _repo.saveWelfareRecord(WelfareRecord.fromJson({
      ...body,
      'id': id,
      'recordDate': body['recordDate'] ?? DateTime.now().toIso8601String().split('T').first,
    }));
  }

  Future<List<SupportCase>> listSupportCases() => _repo.listSupportCases();

  Future<SupportCase> saveSupportCase(Map<String, dynamic> body) async {
    final id = body['id'] as String? ?? 'sup-${DateTime.now().millisecondsSinceEpoch}';
    return _repo.saveSupportCase(SupportCase.fromJson({...body, 'id': id}));
  }

  Future<List<SickBayRecord>> listSickBay() => _repo.listSickBay();

  Future<SickBayRecord> saveSickBay(Map<String, dynamic> body) async {
    final id = body['id'] as String? ?? 'sck-${DateTime.now().millisecondsSinceEpoch}';
    return _repo.saveSickBay(SickBayRecord.fromJson({
      ...body,
      'id': id,
      'dateReported': body['dateReported'] ?? DateTime.now().toIso8601String().split('T').first,
    }));
  }

  Future<List<HostelDisciplineRecord>> listDiscipline() => _repo.listDiscipline();

  Future<HostelDisciplineRecord> saveDiscipline(Map<String, dynamic> body) async {
    final id = body['id'] as String? ?? 'dsc-${DateTime.now().millisecondsSinceEpoch}';
    final saved = await _repo.saveDiscipline(HostelDisciplineRecord.fromJson({
      ...body,
      'id': id,
      'incidentDate': body['incidentDate'] ?? DateTime.now().toIso8601String().split('T').first,
    }));
    if (_discipline != null && body['forwardToDisciplineOffice'] != false) {
      await _discipline!.submitStaffReport(
        schoolId: '${body['schoolId'] ?? 'sch-1'}',
        reporterUserId: '${body['reporterUserId'] ?? 'head-boarding'}',
        reporterName: '${body['reporterName'] ?? 'Head of Boarding'}',
        reporterRole: 'headBoarding',
        body: {
          ...body,
          'studentId': saved.studentId,
          'studentName': saved.studentName,
          'incidentCategory': saved.incidentType.isNotEmpty ? saved.incidentType : 'HOSTEL_MISCONDUCT',
          'incidentDescription': '${saved.description}${saved.actionTaken.isNotEmpty ? ' (Action: ${saved.actionTaken})' : ''}',
        },
      );
    }
    return saved;
  }

  Future<List<VisitorRecord>> listVisitors() => _repo.listVisitors();

  Future<VisitorRecord> saveVisitor(Map<String, dynamic> body) async {
    final id = body['id'] as String? ?? 'vis-${DateTime.now().millisecondsSinceEpoch}';
    return _repo.saveVisitor(VisitorRecord.fromJson({...body, 'id': id}));
  }

  Future<VisitorRecord> approveVisitor(Map<String, dynamic> body) async {
    final id = body['id'] as String? ?? '';
    final items = await _repo.listVisitors();
    final current = items.firstWhere((v) => v.id == id, orElse: () => throw StateError('Visitor not found'));
    return _repo.saveVisitor(current.copyWith(authorized: true, status: 'APPROVED'));
  }

  Future<List<HostelMaintenanceRequest>> listMaintenance() => _repo.listMaintenance();

  Future<HostelMaintenanceRequest> saveMaintenance(Map<String, dynamic> body) async {
    final id = body['id'] as String? ?? 'mnt-${DateTime.now().millisecondsSinceEpoch}';
    return _repo.saveMaintenance(HostelMaintenanceRequest.fromJson({
      ...body,
      'id': id,
      'reportedDate': body['reportedDate'] ?? DateTime.now().toIso8601String().split('T').first,
    }));
  }

  Future<List<LostFoundItem>> listLostFound() => _repo.listLostFound();

  Future<LostFoundItem> saveLostFound(Map<String, dynamic> body) async {
    final id = body['id'] as String? ?? 'lf-${DateTime.now().millisecondsSinceEpoch}';
    return _repo.saveLostFound(LostFoundItem.fromJson({
      ...body,
      'id': id,
      'recordDate': body['recordDate'] ?? DateTime.now().toIso8601String().split('T').first,
    }));
  }

  Future<Map<String, dynamic>> reports() async {
    final hostels = await _repo.listHostels();
    final allocations = await _repo.listAllocations();
    final attendance = await _repo.listAttendance();
    final welfare = await _repo.listWelfareRecords();
    final discipline = await _repo.listDiscipline();
    final sickBay = await _repo.listSickBay();
    final leave = await _repo.listLeaveRequests();

    return {
      'occupancyReport': hostels.map((h) => h.toJson()).toList(),
      'roomAllocationReport': allocations.map((a) => a.toJson()).toList(),
      'bedUtilizationReport': hostels.map((h) => {'hostel': h.name, 'utilizationPercent': h.utilizationPercent}).toList(),
      'attendanceReport': {
        'daily': attendance.where((a) => a.date == DateTime.now().toIso8601String().split('T').first).length,
        'missing': attendance.where((a) => a.status == 'MISSING').length,
        'frequentAbsentees': attendance.where((a) => a.status == 'ABSENT').map((a) => a.studentName).toSet().toList(),
      },
      'welfareReport': welfare.map((w) => w.toJson()).toList(),
      'disciplineReport': discipline.map((d) => d.toJson()).toList(),
      'incidentSummary': discipline.map((d) => {'type': d.incidentType, 'student': d.studentName, 'date': d.incidentDate}).toList(),
      'sickBayReport': sickBay.map((s) => s.toJson()).toList(),
      'medicalAlertReport': sickBay.where((s) => s.chronicCondition).map((s) => s.toJson()).toList(),
      'leaveTrackingReport': leave.where((l) => l.status == 'APPROVED').map((l) => l.toJson()).toList(),
    };
  }

  Future<List<BoardingNotice>> listNotices() => _repo.listNotices();

  Future<BoardingNotice> sendNotice(Map<String, dynamic> body) async {
    final id = body['id'] as String? ?? 'bn-${DateTime.now().millisecondsSinceEpoch}';
    return _repo.saveNotice(BoardingNotice.fromJson({
      ...body,
      'id': id,
      'status': 'SENT',
      'createdAt': DateTime.now().toUtc().toIso8601String(),
    }));
  }
}
