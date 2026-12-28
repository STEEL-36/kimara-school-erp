import 'package:school_erp_server/src/models/head_boarding.dart';
import 'package:school_erp_server/src/repositories/catalog_json_repository.dart';
import 'package:school_erp_server/src/repositories/catalog_operational_helpers.dart';
import 'package:school_erp_server/src/repositories/catalog_store.dart';
import 'package:school_erp_server/src/repositories/head_boarding_repository.dart';

class CatalogHeadBoardingRepository implements HeadBoardingRepository {
  CatalogHeadBoardingRepository(this._catalog, {this.schoolId = 'sch-1'});

  final CatalogStore _catalog;
  final String schoolId;
  final _mem = InMemoryHeadBoardingRepository.shared;

  CatalogJsonRepository _r(String name) => CatalogJsonRepository(_catalog, name);

  @override
  Future<List<Hostel>> listHostels() => catalogList(
        store: _r('hostels'),
        schoolId: schoolId,
        fallback: _mem.listHostels,
        fromJson: Hostel.fromJson,
      );

  @override
  Future<List<HostelRoom>> listRooms({String? hostelId}) async {
    final rooms = await catalogList(
      store: _r('hostel-rooms'),
      schoolId: schoolId,
      fallback: () => _mem.listRooms(hostelId: hostelId),
      fromJson: HostelRoom.fromJson,
    );
    if (hostelId == null) return rooms;
    return rooms.where((r) => r.hostelId == hostelId).toList();
  }

  @override
  Future<List<BedAllocation>> listAllocations() => catalogList(
        store: _r('bed-allocations'),
        schoolId: schoolId,
        fallback: _mem.listAllocations,
        fromJson: BedAllocation.fromJson,
      );

  @override
  Future<BedAllocation> saveAllocation(BedAllocation allocation) => catalogSave(
        store: _r('bed-allocations'),
        schoolId: schoolId,
        item: allocation,
        id: allocation.id,
        toJson: (r) => r.toJson(),
      );

  @override
  Future<List<RoomTransfer>> listTransfers() => catalogList(
        store: _r('room-transfers'),
        schoolId: schoolId,
        fallback: _mem.listTransfers,
        fromJson: RoomTransfer.fromJson,
      );

  @override
  Future<RoomTransfer> saveTransfer(RoomTransfer transfer) => catalogSave(
        store: _r('room-transfers'),
        schoolId: schoolId,
        item: transfer,
        id: transfer.id,
        toJson: (r) => r.toJson(),
      );

  @override
  Future<List<BoardingStudentProfile>> listStudents() => catalogList(
        store: _r('boarding-students'),
        schoolId: schoolId,
        fallback: _mem.listStudents,
        fromJson: BoardingStudentProfile.fromJson,
      );

  @override
  Future<List<CheckInOutRecord>> listCheckInOut() => catalogList(
        store: _r('boarding-checkin'),
        schoolId: schoolId,
        fallback: _mem.listCheckInOut,
        fromJson: CheckInOutRecord.fromJson,
      );

  @override
  Future<CheckInOutRecord> saveCheckInOut(CheckInOutRecord record) => catalogSave(
        store: _r('boarding-checkin'),
        schoolId: schoolId,
        item: record,
        id: record.id,
        toJson: (r) => r.toJson(),
      );

  @override
  Future<List<HostelAttendanceRecord>> listAttendance({String? date, String? session}) async {
    final rows = await catalogList(
      store: _r('hostel-attendance'),
      schoolId: schoolId,
      fallback: () => _mem.listAttendance(date: date, session: session),
      fromJson: HostelAttendanceRecord.fromJson,
    );
    return rows.where((r) {
      if (date != null && r.date != date) return false;
      if (session != null && r.session != session) return false;
      return true;
    }).toList();
  }

  @override
  Future<HostelAttendanceRecord> saveAttendance(HostelAttendanceRecord record) => catalogSave(
        store: _r('hostel-attendance'),
        schoolId: schoolId,
        item: record,
        id: record.id,
        toJson: (r) => r.toJson(),
      );

  @override
  Future<List<LeaveRequest>> listLeaveRequests() => catalogList(
        store: _r('boarding-leave'),
        schoolId: schoolId,
        fallback: _mem.listLeaveRequests,
        fromJson: LeaveRequest.fromJson,
      );

  @override
  Future<LeaveRequest> saveLeaveRequest(LeaveRequest request) => catalogSave(
        store: _r('boarding-leave'),
        schoolId: schoolId,
        item: request,
        id: request.id,
        toJson: (r) => r.toJson(),
      );

  @override
  Future<List<WelfareRecord>> listWelfareRecords() => catalogList(
        store: _r('boarding-welfare'),
        schoolId: schoolId,
        fallback: _mem.listWelfareRecords,
        fromJson: WelfareRecord.fromJson,
      );

  @override
  Future<WelfareRecord> saveWelfareRecord(WelfareRecord record) => catalogSave(
        store: _r('boarding-welfare'),
        schoolId: schoolId,
        item: record,
        id: record.id,
        toJson: (r) => r.toJson(),
      );

  @override
  Future<List<SupportCase>> listSupportCases() => catalogList(
        store: _r('boarding-support'),
        schoolId: schoolId,
        fallback: _mem.listSupportCases,
        fromJson: SupportCase.fromJson,
      );

  @override
  Future<SupportCase> saveSupportCase(SupportCase record) => catalogSave(
        store: _r('boarding-support'),
        schoolId: schoolId,
        item: record,
        id: record.id,
        toJson: (r) => r.toJson(),
      );

  @override
  Future<List<SickBayRecord>> listSickBay() => catalogList(
        store: _r('boarding-sickbay'),
        schoolId: schoolId,
        fallback: _mem.listSickBay,
        fromJson: SickBayRecord.fromJson,
      );

  @override
  Future<SickBayRecord> saveSickBay(SickBayRecord record) => catalogSave(
        store: _r('boarding-sickbay'),
        schoolId: schoolId,
        item: record,
        id: record.id,
        toJson: (r) => r.toJson(),
      );

  @override
  Future<List<HostelDisciplineRecord>> listDiscipline() => catalogList(
        store: _r('hostel-discipline'),
        schoolId: schoolId,
        fallback: _mem.listDiscipline,
        fromJson: HostelDisciplineRecord.fromJson,
      );

  @override
  Future<HostelDisciplineRecord> saveDiscipline(HostelDisciplineRecord record) => catalogSave(
        store: _r('hostel-discipline'),
        schoolId: schoolId,
        item: record,
        id: record.id,
        toJson: (r) => r.toJson(),
      );

  @override
  Future<List<VisitorRecord>> listVisitors() => catalogList(
        store: _r('boarding-visitors'),
        schoolId: schoolId,
        fallback: _mem.listVisitors,
        fromJson: VisitorRecord.fromJson,
      );

  @override
  Future<VisitorRecord> saveVisitor(VisitorRecord record) => catalogSave(
        store: _r('boarding-visitors'),
        schoolId: schoolId,
        item: record,
        id: record.id,
        toJson: (r) => r.toJson(),
      );

  @override
  Future<List<HostelMaintenanceRequest>> listMaintenance() => catalogList(
        store: _r('hostel-maintenance'),
        schoolId: schoolId,
        fallback: _mem.listMaintenance,
        fromJson: HostelMaintenanceRequest.fromJson,
      );

  @override
  Future<HostelMaintenanceRequest> saveMaintenance(HostelMaintenanceRequest record) => catalogSave(
        store: _r('hostel-maintenance'),
        schoolId: schoolId,
        item: record,
        id: record.id,
        toJson: (r) => r.toJson(),
      );

  @override
  Future<List<LostFoundItem>> listLostFound() => catalogList(
        store: _r('boarding-lost-found'),
        schoolId: schoolId,
        fallback: _mem.listLostFound,
        fromJson: LostFoundItem.fromJson,
      );

  @override
  Future<LostFoundItem> saveLostFound(LostFoundItem record) => catalogSave(
        store: _r('boarding-lost-found'),
        schoolId: schoolId,
        item: record,
        id: record.id,
        toJson: (r) => r.toJson(),
      );

  @override
  Future<List<BoardingNotice>> listNotices() => catalogList(
        store: _r('boarding-notices'),
        schoolId: schoolId,
        fallback: _mem.listNotices,
        fromJson: BoardingNotice.fromJson,
      );

  @override
  Future<BoardingNotice> saveNotice(BoardingNotice notice) => catalogSave(
        store: _r('boarding-notices'),
        schoolId: schoolId,
        item: notice,
        id: notice.id,
        toJson: (r) => r.toJson(),
      );
}
