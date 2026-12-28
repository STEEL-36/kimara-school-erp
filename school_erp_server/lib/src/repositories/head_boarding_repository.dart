import 'package:school_erp_server/src/models/head_boarding.dart';

abstract class HeadBoardingRepository {
  Future<List<Hostel>> listHostels();
  Future<List<HostelRoom>> listRooms({String? hostelId});
  Future<List<BedAllocation>> listAllocations();
  Future<BedAllocation> saveAllocation(BedAllocation allocation);
  Future<List<RoomTransfer>> listTransfers();
  Future<RoomTransfer> saveTransfer(RoomTransfer transfer);
  Future<List<BoardingStudentProfile>> listStudents();
  Future<List<CheckInOutRecord>> listCheckInOut();
  Future<CheckInOutRecord> saveCheckInOut(CheckInOutRecord record);
  Future<List<HostelAttendanceRecord>> listAttendance({String? date, String? session});
  Future<HostelAttendanceRecord> saveAttendance(HostelAttendanceRecord record);
  Future<List<LeaveRequest>> listLeaveRequests();
  Future<LeaveRequest> saveLeaveRequest(LeaveRequest request);
  Future<List<WelfareRecord>> listWelfareRecords();
  Future<WelfareRecord> saveWelfareRecord(WelfareRecord record);
  Future<List<SupportCase>> listSupportCases();
  Future<SupportCase> saveSupportCase(SupportCase record);
  Future<List<SickBayRecord>> listSickBay();
  Future<SickBayRecord> saveSickBay(SickBayRecord record);
  Future<List<HostelDisciplineRecord>> listDiscipline();
  Future<HostelDisciplineRecord> saveDiscipline(HostelDisciplineRecord record);
  Future<List<VisitorRecord>> listVisitors();
  Future<VisitorRecord> saveVisitor(VisitorRecord record);
  Future<List<HostelMaintenanceRequest>> listMaintenance();
  Future<HostelMaintenanceRequest> saveMaintenance(HostelMaintenanceRequest record);
  Future<List<LostFoundItem>> listLostFound();
  Future<LostFoundItem> saveLostFound(LostFoundItem record);
  Future<List<BoardingNotice>> listNotices();
  Future<BoardingNotice> saveNotice(BoardingNotice notice);
}

class InMemoryHeadBoardingRepository implements HeadBoardingRepository {
  static final shared = InMemoryHeadBoardingRepository();

  static final _hostels = <Hostel>[];

  static final _rooms = <HostelRoom>[];

  static final _allocations = <BedAllocation>[];

  static final _transfers = <RoomTransfer>[];

  static final _students = <BoardingStudentProfile>[];

  static final _checkInOut = <CheckInOutRecord>[];

  static final _attendance = <HostelAttendanceRecord>[];

  static final _leaveRequests = <LeaveRequest>[];

  static final _welfare = <WelfareRecord>[];

  static final _supportCases = <SupportCase>[];

  static final _sickBay = <SickBayRecord>[];

  static final _discipline = <HostelDisciplineRecord>[];

  static final _visitors = <VisitorRecord>[];

  static final _maintenance = <HostelMaintenanceRequest>[];

  static final _lostFound = <LostFoundItem>[];

  static final _notices = <BoardingNotice>[];

  @override
  Future<List<Hostel>> listHostels() async => List.from(_hostels);

  @override
  Future<List<HostelRoom>> listRooms({String? hostelId}) async {
    if (hostelId == null) return List.from(_rooms);
    return _rooms.where((r) => r.hostelId == hostelId).toList();
  }

  @override
  Future<List<BedAllocation>> listAllocations() async => List.from(_allocations);

  @override
  Future<BedAllocation> saveAllocation(BedAllocation allocation) async {
    final i = _allocations.indexWhere((a) => a.id == allocation.id);
    if (i >= 0) {
      _allocations[i] = allocation;
    } else {
      _allocations.add(allocation);
    }
    return allocation;
  }

  @override
  Future<List<RoomTransfer>> listTransfers() async => List.from(_transfers);

  @override
  Future<RoomTransfer> saveTransfer(RoomTransfer transfer) async {
    _transfers.add(transfer);
    return transfer;
  }

  @override
  Future<List<BoardingStudentProfile>> listStudents() async => List.from(_students);

  @override
  Future<List<CheckInOutRecord>> listCheckInOut() async => List.from(_checkInOut);

  @override
  Future<CheckInOutRecord> saveCheckInOut(CheckInOutRecord record) async {
    final i = _checkInOut.indexWhere((c) => c.id == record.id);
    if (i >= 0) {
      _checkInOut[i] = record;
    } else {
      _checkInOut.add(record);
    }
    return record;
  }

  @override
  Future<List<HostelAttendanceRecord>> listAttendance({String? date, String? session}) async {
    return _attendance.where((a) {
      if (date != null && a.date != date) return false;
      if (session != null && a.session != session) return false;
      return true;
    }).toList();
  }

  @override
  Future<HostelAttendanceRecord> saveAttendance(HostelAttendanceRecord record) async {
    final i = _attendance.indexWhere((a) => a.id == record.id);
    if (i >= 0) {
      _attendance[i] = record;
    } else {
      _attendance.add(record);
    }
    return record;
  }

  @override
  Future<List<LeaveRequest>> listLeaveRequests() async => List.from(_leaveRequests);

  @override
  Future<LeaveRequest> saveLeaveRequest(LeaveRequest request) async {
    final i = _leaveRequests.indexWhere((l) => l.id == request.id);
    if (i >= 0) {
      _leaveRequests[i] = request;
    } else {
      _leaveRequests.add(request);
    }
    return request;
  }

  @override
  Future<List<WelfareRecord>> listWelfareRecords() async => List.from(_welfare);

  @override
  Future<WelfareRecord> saveWelfareRecord(WelfareRecord record) async {
    _welfare.add(record);
    return record;
  }

  @override
  Future<List<SupportCase>> listSupportCases() async => List.from(_supportCases);

  @override
  Future<SupportCase> saveSupportCase(SupportCase record) async {
    _supportCases.add(record);
    return record;
  }

  @override
  Future<List<SickBayRecord>> listSickBay() async => List.from(_sickBay);

  @override
  Future<SickBayRecord> saveSickBay(SickBayRecord record) async {
    _sickBay.add(record);
    return record;
  }

  @override
  Future<List<HostelDisciplineRecord>> listDiscipline() async => List.from(_discipline);

  @override
  Future<HostelDisciplineRecord> saveDiscipline(HostelDisciplineRecord record) async {
    _discipline.add(record);
    return record;
  }

  @override
  Future<List<VisitorRecord>> listVisitors() async => List.from(_visitors);

  @override
  Future<VisitorRecord> saveVisitor(VisitorRecord record) async {
    final i = _visitors.indexWhere((v) => v.id == record.id);
    if (i >= 0) {
      _visitors[i] = record;
    } else {
      _visitors.add(record);
    }
    return record;
  }

  @override
  Future<List<HostelMaintenanceRequest>> listMaintenance() async => List.from(_maintenance);

  @override
  Future<HostelMaintenanceRequest> saveMaintenance(HostelMaintenanceRequest record) async {
    _maintenance.add(record);
    return record;
  }

  @override
  Future<List<LostFoundItem>> listLostFound() async => List.from(_lostFound);

  @override
  Future<LostFoundItem> saveLostFound(LostFoundItem record) async {
    _lostFound.add(record);
    return record;
  }

  @override
  Future<List<BoardingNotice>> listNotices() async => List.from(_notices);

  @override
  Future<BoardingNotice> saveNotice(BoardingNotice notice) async {
    _notices.add(notice);
    return notice;
  }

  static void seedDevFixtures() {
    if (_hostels.isNotEmpty) return;
    _hostels.add(
      const Hostel(
        id: 'hostel-girls-a',
        name: 'Girls Hostel A',
        gender: 'FEMALE',
        totalRooms: 20,
        capacity: 80,
        occupiedBeds: 2,
        blocks: ['A', 'B'],
      ),
    );
    _rooms.add(
      const HostelRoom(
        id: 'room-g-a-01',
        hostelId: 'hostel-girls-a',
        block: 'A',
        floor: 1,
        roomNumber: 'A-01',
        capacity: 4,
        occupied: 1,
      ),
    );
    _allocations.add(
      BedAllocation.fromJson({
        'id': 'bal-std-a',
        'studentId': 'std-a-001',
        'studentName': 'Amina Juma',
        'hostelId': 'hostel-girls-a',
        'hostelName': 'Girls Hostel A',
        'roomId': 'room-g-a-01',
        'roomName': 'A-01',
        'bedLabel': 'B2',
        'status': 'OCCUPIED',
      }),
    );
  }
}
