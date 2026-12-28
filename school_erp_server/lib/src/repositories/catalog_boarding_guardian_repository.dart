import 'package:school_erp_server/src/models/boarding_guardian.dart';
import 'package:school_erp_server/src/repositories/boarding_guardian_repository.dart';
import 'package:school_erp_server/src/repositories/catalog_json_repository.dart';
import 'package:school_erp_server/src/repositories/catalog_operational_helpers.dart';
import 'package:school_erp_server/src/repositories/catalog_store.dart';

class CatalogBoardingGuardianRepository implements BoardingGuardianRepository {
  CatalogBoardingGuardianRepository(this._catalog, {this.schoolId = 'sch-1'});

  final CatalogStore _catalog;
  final String schoolId;
  final _mem = InMemoryBoardingGuardianRepository();

  CatalogJsonRepository _r(String name) => CatalogJsonRepository(_catalog, name);

  @override
  Future<GuardianAssignment?> assignmentForUser(String userId) async {
    final rows = await _r('guardian-assignments').listForSchool(schoolId);
    for (final j in rows) {
      if (j['userId'] == userId) {
        return GuardianAssignment(
          hostelId: j['hostelId'] as String? ?? '',
          hostelName: j['hostelName'] as String? ?? '',
          roleTitle: j['roleTitle'] as String? ?? 'Guardian',
          assignedRooms: (j['assignedRooms'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? const [],
          assignedBlocks: (j['assignedBlocks'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? const [],
        );
      }
    }
    return _mem.assignmentForUser(userId);
  }

  @override
  Future<List<RoomInspectionReport>> listInspections(String userId) async {
    final rows = await catalogList(
      store: _r('guardian-inspections'),
      schoolId: schoolId,
      fallback: () => _mem.listInspections(userId),
      fromJson: RoomInspectionReport.fromJson,
    );
    return rows.where((r) => r.guardianUserId == userId).toList();
  }

  @override
  Future<RoomInspectionReport> saveInspection(RoomInspectionReport report) => catalogSave(
        store: _r('guardian-inspections'),
        schoolId: schoolId,
        item: report,
        id: report.id,
        toJson: (r) => r.toJson(),
      );

  @override
  Future<List<WelfareNote>> listWelfareNotes(String userId) async {
    final rows = await catalogList(
      store: _r('guardian-welfare'),
      schoolId: schoolId,
      fallback: () => _mem.listWelfareNotes(userId),
      fromJson: WelfareNote.fromJson,
    );
    return rows.where((n) => n.guardianUserId == userId).toList();
  }

  @override
  Future<WelfareNote> saveWelfareNote(WelfareNote note) => catalogSave(
        store: _r('guardian-welfare'),
        schoolId: schoolId,
        item: note,
        id: note.id,
        toJson: (n) => n.toJson(),
      );

  @override
  Future<List<GuardianHealthReport>> listHealthReports(String userId) async {
    final rows = await catalogList(
      store: _r('guardian-health'),
      schoolId: schoolId,
      fallback: () => _mem.listHealthReports(userId),
      fromJson: GuardianHealthReport.fromJson,
    );
    return rows.where((r) => r.guardianUserId == userId).toList();
  }

  @override
  Future<GuardianHealthReport> saveHealthReport(GuardianHealthReport report) => catalogSave(
        store: _r('guardian-health'),
        schoolId: schoolId,
        item: report,
        id: report.id,
        toJson: (r) => r.toJson(),
      );

  @override
  Future<List<MissingStudentAlert>> listMissingAlerts(String userId) async {
    final rows = await catalogList(
      store: _r('guardian-missing'),
      schoolId: schoolId,
      fallback: () => _mem.listMissingAlerts(userId),
      fromJson: MissingStudentAlert.fromJson,
    );
    return rows.where((a) => a.guardianUserId == userId).toList();
  }

  @override
  Future<MissingStudentAlert> saveMissingAlert(MissingStudentAlert alert) => catalogSave(
        store: _r('guardian-missing'),
        schoolId: schoolId,
        item: alert,
        id: alert.id,
        toJson: (a) => a.toJson(),
      );

  @override
  Future<List<LeaveVerification>> listLeaveVerifications(String userId) async {
    final rows = await catalogList(
      store: _r('guardian-leave-verify'),
      schoolId: schoolId,
      fallback: () => _mem.listLeaveVerifications(userId),
      fromJson: LeaveVerification.fromJson,
    );
    return rows.where((v) => v.verifiedBy == userId).toList();
  }

  @override
  Future<LeaveVerification> saveLeaveVerification(LeaveVerification verification) => catalogSave(
        store: _r('guardian-leave-verify'),
        schoolId: schoolId,
        item: verification,
        id: verification.id,
        toJson: (v) => v.toJson(),
      );

  @override
  String admissionNumberFor(String studentId) => _mem.admissionNumberFor(studentId);
}
