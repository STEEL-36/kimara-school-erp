import 'dart:convert';

import 'package:school_erp_server/src/database/mysql_database.dart';
import 'package:school_erp_server/src/models/head_boarding.dart';
import 'package:school_erp_server/src/models/institution.dart';
import 'package:school_erp_server/src/repositories/head_boarding_repository.dart';
import 'package:school_erp_server/src/repositories/mysql/boarding_ops_sql.dart';

/// Relational boarding inventory + MySQL-backed operational records.
class MysqlHeadBoardingRepository implements HeadBoardingRepository {
  MysqlHeadBoardingRepository(this._db, {String? schoolId, bool allowDemoSeed = false})
      : _schoolId = schoolId ?? Institution.id,
        _allowDemoSeed = allowDemoSeed;

  final MysqlDatabase _db;
  final String _schoolId;
  final bool _allowDemoSeed;

  BoardingOpsSql get _ops => BoardingOpsSql(_db, _schoolId);

  static const _transfer = 'TRANSFER';
  static const _checkIn = 'CHECKIN';
  static const _attendance = 'ATTENDANCE';
  static const _leave = 'LEAVE';
  static const _welfare = 'WELFARE';
  static const _support = 'SUPPORT';
  static const _sickBay = 'SICKBAY';
  static const _discipline = 'DISCIPLINE';
  static const _visitor = 'VISITOR';
  static const _maintenance = 'MAINTENANCE';
  static const _lostFound = 'LOST_FOUND';
  static const _notice = 'NOTICE';

  Future<void> _ensureSeeded() async {
    final conn = await _db.connection();
    final existing = await conn.execute(
      'SELECT COUNT(*) AS cnt FROM boarding_hostels WHERE school_id = :schoolId',
      {'schoolId': _schoolId},
    );
    final count = int.tryParse('${existing.rows.first.assoc()['cnt']}') ?? 0;
    if (count > 0) return;
    if (!_allowDemoSeed) return;

    InMemoryHeadBoardingRepository.seedDevFixtures();
    final mem = InMemoryHeadBoardingRepository.shared;
    for (final hostel in await mem.listHostels()) {
      await conn.execute(
        '''
        INSERT INTO boarding_hostels (id, school_id, name, gender, total_rooms, capacity, occupied_beds, blocks_json)
        VALUES (:id, :schoolId, :name, :gender, :rooms, :capacity, :occupied, :blocks)
        ''',
        {
          'id': hostel.id,
          'schoolId': _schoolId,
          'name': hostel.name,
          'gender': hostel.gender,
          'rooms': hostel.totalRooms,
          'capacity': hostel.capacity,
          'occupied': hostel.occupiedBeds,
          'blocks': jsonEncode(hostel.blocks),
        },
      );
    }
    for (final room in await mem.listRooms()) {
      await conn.execute(
        '''
        INSERT INTO boarding_rooms (id, school_id, hostel_id, block, floor, room_number, capacity, occupied)
        VALUES (:id, :schoolId, :hostelId, :block, :floor, :roomNo, :capacity, :occupied)
        ''',
        {
          'id': room.id,
          'schoolId': _schoolId,
          'hostelId': room.hostelId,
          'block': room.block,
          'floor': room.floor,
          'roomNo': room.roomNumber,
          'capacity': room.capacity,
          'occupied': room.occupied,
        },
      );
    }
    for (final alloc in await mem.listAllocations()) {
      await conn.execute(
        '''
        INSERT INTO boarding_bed_allocations (id, school_id, student_id, hostel_id, room_id, bed_label, status)
        VALUES (:id, :schoolId, :studentId, :hostelId, :roomId, :bed, :status)
        ''',
        {
          'id': alloc.id,
          'schoolId': _schoolId,
          'studentId': alloc.studentId,
          'hostelId': alloc.hostelId,
          'roomId': alloc.roomNumber,
          'bed': alloc.bedNumber,
          'status': alloc.status,
        },
      );
    }
  }

  @override
  Future<List<Hostel>> listHostels() async {
    await _ensureSeeded();
    final conn = await _db.connection();
    final result = await conn.execute(
      'SELECT * FROM boarding_hostels WHERE school_id = :schoolId ORDER BY name',
      {'schoolId': _schoolId},
    );
    return result.rows.map((row) {
      final data = row.assoc();
      List<String> blocks = [];
      final rawBlocks = data['blocks_json'];
      if (rawBlocks != null && '$rawBlocks'.isNotEmpty) {
        try {
          blocks = (jsonDecode('$rawBlocks') as List<dynamic>).map((e) => '$e').toList();
        } catch (_) {}
      }
      return Hostel(
        id: data['id'] ?? '',
        name: data['name'] ?? '',
        gender: data['gender'] ?? '',
        totalRooms: int.tryParse('${data['total_rooms']}') ?? 0,
        capacity: int.tryParse('${data['capacity']}') ?? 0,
        occupiedBeds: int.tryParse('${data['occupied_beds']}') ?? 0,
        blocks: blocks,
      );
    }).toList();
  }

  @override
  Future<List<HostelRoom>> listRooms({String? hostelId}) async {
    await _ensureSeeded();
    final conn = await _db.connection();
    final result = await conn.execute(
      hostelId != null
          ? 'SELECT * FROM boarding_rooms WHERE school_id = :schoolId AND hostel_id = :hostelId'
          : 'SELECT * FROM boarding_rooms WHERE school_id = :schoolId',
      {'schoolId': _schoolId, if (hostelId != null) 'hostelId': hostelId},
    );
    return result.rows.map((row) {
      final data = row.assoc();
      return HostelRoom(
        id: data['id'] ?? '',
        hostelId: data['hostel_id'] ?? '',
        block: data['block'] ?? '',
        floor: int.tryParse('${data['floor']}') ?? 0,
        roomNumber: data['room_number'] ?? '',
        capacity: int.tryParse('${data['capacity']}') ?? 0,
        occupied: int.tryParse('${data['occupied']}') ?? 0,
      );
    }).toList();
  }

  @override
  Future<List<BedAllocation>> listAllocations() async {
    await _ensureSeeded();
    final conn = await _db.connection();
    final result = await conn.execute(
      '''
      SELECT a.*, h.name AS hostel_name, r.room_number
      FROM boarding_bed_allocations a
      LEFT JOIN boarding_hostels h ON h.id = a.hostel_id
      LEFT JOIN boarding_rooms r ON r.id = a.room_id
      WHERE a.school_id = :schoolId AND a.status = 'OCCUPIED'
      ORDER BY a.allocated_at DESC
      ''',
      {'schoolId': _schoolId},
    );
    return result.rows.map((row) {
      final data = row.assoc();
      return BedAllocation(
        id: data['id'] ?? '',
        studentId: data['student_id'] ?? '',
        studentName: data['student_name']?.toString() ?? '',
        hostelId: data['hostel_id'] ?? '',
        hostelName: data['hostel_name'] ?? '',
        roomNumber: data['room_number'] ?? data['room_id'] ?? '',
        bedNumber: data['bed_label'] ?? '',
        status: data['status'] ?? 'OCCUPIED',
      );
    }).toList();
  }

  @override
  Future<BedAllocation> saveAllocation(BedAllocation allocation) async {
    final conn = await _db.connection();
    await conn.execute(
      '''
      INSERT INTO boarding_bed_allocations (id, school_id, student_id, hostel_id, room_id, bed_label, status)
      VALUES (:id, :schoolId, :studentId, :hostelId, :roomId, :bed, :status)
      ON DUPLICATE KEY UPDATE
        hostel_id = VALUES(hostel_id),
        room_id = VALUES(room_id),
        bed_label = VALUES(bed_label),
        status = VALUES(status)
      ''',
      {
        'id': allocation.id,
        'schoolId': _schoolId,
        'studentId': allocation.studentId,
        'hostelId': allocation.hostelId,
        'roomId': allocation.roomNumber,
        'bed': allocation.bedNumber,
        'status': allocation.status,
      },
    );
    await conn.execute(
      'UPDATE boarding_hostels SET occupied_beds = occupied_beds + 1 WHERE id = :hostelId AND school_id = :schoolId',
      {'hostelId': allocation.hostelId, 'schoolId': _schoolId},
    );
    return allocation;
  }

  @override
  Future<List<RoomTransfer>> listTransfers() async {
    final rows = await _ops.listPayloads(_transfer);
    return rows.map(RoomTransfer.fromJson).toList();
  }

  @override
  Future<RoomTransfer> saveTransfer(RoomTransfer transfer) async {
    await _ops.savePayload(recordType: _transfer, id: transfer.id, payload: transfer.toJson());
    return transfer;
  }

  @override
  Future<List<BoardingStudentProfile>> listStudents() async {
    final allocations = await listAllocations();
    return allocations
        .map(
          (a) => BoardingStudentProfile(
            studentId: a.studentId,
            fullName: a.studentName.isNotEmpty ? a.studentName : a.studentId,
            classLabel: '',
            hostelName: a.hostelName,
            roomNumber: a.roomNumber,
            bedNumber: a.bedNumber,
            parentContact: '',
            medicalNotes: 'None',
            allergies: 'None',
            status: 'ACTIVE',
          ),
        )
        .toList();
  }

  @override
  Future<List<CheckInOutRecord>> listCheckInOut() async {
    final rows = await _ops.listPayloads(_checkIn);
    return rows.map(CheckInOutRecord.fromJson).toList();
  }

  @override
  Future<CheckInOutRecord> saveCheckInOut(CheckInOutRecord record) async {
    await _ops.savePayload(recordType: _checkIn, id: record.id, payload: record.toJson());
    return record;
  }

  @override
  Future<List<HostelAttendanceRecord>> listAttendance({String? date, String? session}) async {
    final rows = await _ops.listPayloads(_attendance);
    return rows.map(HostelAttendanceRecord.fromJson).where((r) {
      if (date != null && r.date != date) return false;
      if (session != null && r.session != session) return false;
      return true;
    }).toList();
  }

  @override
  Future<HostelAttendanceRecord> saveAttendance(HostelAttendanceRecord record) async {
    await _ops.savePayload(recordType: _attendance, id: record.id, payload: record.toJson());
    return record;
  }

  @override
  Future<List<LeaveRequest>> listLeaveRequests() async {
    final rows = await _ops.listPayloads(_leave);
    return rows.map(LeaveRequest.fromJson).toList();
  }

  @override
  Future<LeaveRequest> saveLeaveRequest(LeaveRequest request) async {
    await _ops.savePayload(recordType: _leave, id: request.id, payload: request.toJson());
    return request;
  }

  @override
  Future<List<WelfareRecord>> listWelfareRecords() async {
    final rows = await _ops.listPayloads(_welfare);
    return rows.map(WelfareRecord.fromJson).toList();
  }

  @override
  Future<WelfareRecord> saveWelfareRecord(WelfareRecord record) async {
    await _ops.savePayload(recordType: _welfare, id: record.id, payload: record.toJson());
    return record;
  }

  @override
  Future<List<SupportCase>> listSupportCases() async {
    final rows = await _ops.listPayloads(_support);
    return rows.map(SupportCase.fromJson).toList();
  }

  @override
  Future<SupportCase> saveSupportCase(SupportCase record) async {
    await _ops.savePayload(recordType: _support, id: record.id, payload: record.toJson());
    return record;
  }

  @override
  Future<List<SickBayRecord>> listSickBay() async {
    final rows = await _ops.listPayloads(_sickBay);
    return rows.map(SickBayRecord.fromJson).toList();
  }

  @override
  Future<SickBayRecord> saveSickBay(SickBayRecord record) async {
    await _ops.savePayload(recordType: _sickBay, id: record.id, payload: record.toJson());
    return record;
  }

  @override
  Future<List<HostelDisciplineRecord>> listDiscipline() async {
    final rows = await _ops.listPayloads(_discipline);
    return rows.map(HostelDisciplineRecord.fromJson).toList();
  }

  @override
  Future<HostelDisciplineRecord> saveDiscipline(HostelDisciplineRecord record) async {
    await _ops.savePayload(recordType: _discipline, id: record.id, payload: record.toJson());
    return record;
  }

  @override
  Future<List<VisitorRecord>> listVisitors() async {
    final rows = await _ops.listPayloads(_visitor);
    return rows.map(VisitorRecord.fromJson).toList();
  }

  @override
  Future<VisitorRecord> saveVisitor(VisitorRecord record) async {
    await _ops.savePayload(recordType: _visitor, id: record.id, payload: record.toJson());
    return record;
  }

  @override
  Future<List<HostelMaintenanceRequest>> listMaintenance() async {
    final rows = await _ops.listPayloads(_maintenance);
    return rows.map(HostelMaintenanceRequest.fromJson).toList();
  }

  @override
  Future<HostelMaintenanceRequest> saveMaintenance(HostelMaintenanceRequest record) async {
    await _ops.savePayload(recordType: _maintenance, id: record.id, payload: record.toJson());
    return record;
  }

  @override
  Future<List<LostFoundItem>> listLostFound() async {
    final rows = await _ops.listPayloads(_lostFound);
    return rows.map(LostFoundItem.fromJson).toList();
  }

  @override
  Future<LostFoundItem> saveLostFound(LostFoundItem record) async {
    await _ops.savePayload(recordType: _lostFound, id: record.id, payload: record.toJson());
    return record;
  }

  @override
  Future<List<BoardingNotice>> listNotices() async {
    final rows = await _ops.listPayloads(_notice);
    return rows.map(BoardingNotice.fromJson).toList();
  }

  @override
  Future<BoardingNotice> saveNotice(BoardingNotice notice) async {
    await _ops.savePayload(recordType: _notice, id: notice.id, payload: notice.toJson());
    return notice;
  }
}
