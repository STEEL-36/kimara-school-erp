import 'package:school_erp_server/src/models/boarding_guardian.dart';

class GuardianAssignment {
  const GuardianAssignment({
    required this.hostelId,
    required this.hostelName,
    required this.roleTitle,
    required this.assignedRooms,
    required this.assignedBlocks,
  });

  final String hostelId;
  final String hostelName;
  final String roleTitle;
  final List<String> assignedRooms;
  final List<String> assignedBlocks;
}

abstract class BoardingGuardianRepository {
  Future<GuardianAssignment?> assignmentForUser(String userId);
  Future<List<RoomInspectionReport>> listInspections(String userId);
  Future<RoomInspectionReport> saveInspection(RoomInspectionReport report);
  Future<List<WelfareNote>> listWelfareNotes(String userId);
  Future<WelfareNote> saveWelfareNote(WelfareNote note);
  Future<List<GuardianHealthReport>> listHealthReports(String userId);
  Future<GuardianHealthReport> saveHealthReport(GuardianHealthReport report);
  Future<List<MissingStudentAlert>> listMissingAlerts(String userId);
  Future<MissingStudentAlert> saveMissingAlert(MissingStudentAlert alert);
  Future<List<LeaveVerification>> listLeaveVerifications(String userId);
  Future<LeaveVerification> saveLeaveVerification(LeaveVerification verification);
  String admissionNumberFor(String studentId);
}

class InMemoryBoardingGuardianRepository implements BoardingGuardianRepository {
  static final _assignments = <String, GuardianAssignment>{};

  static final _admissionNumbers = <String, String>{};

  static final _inspections = <RoomInspectionReport>[];
  static final _welfareNotes = <WelfareNote>[];
  static final _healthReports = <GuardianHealthReport>[];
  static final _missingAlerts = <MissingStudentAlert>[];
  static final _leaveVerifications = <LeaveVerification>[];

  @override
  Future<GuardianAssignment?> assignmentForUser(String userId) async => _assignments[userId];

  @override
  Future<List<RoomInspectionReport>> listInspections(String userId) async =>
      _inspections.where((i) => i.guardianUserId == userId).toList();

  @override
  Future<RoomInspectionReport> saveInspection(RoomInspectionReport report) async {
    _inspections.add(report);
    return report;
  }

  @override
  Future<List<WelfareNote>> listWelfareNotes(String userId) async =>
      _welfareNotes.where((n) => n.guardianUserId == userId).toList();

  @override
  Future<WelfareNote> saveWelfareNote(WelfareNote note) async {
    _welfareNotes.add(note);
    return note;
  }

  @override
  Future<List<GuardianHealthReport>> listHealthReports(String userId) async =>
      _healthReports.where((h) => h.guardianUserId == userId).toList();

  @override
  Future<GuardianHealthReport> saveHealthReport(GuardianHealthReport report) async {
    _healthReports.add(report);
    return report;
  }

  @override
  Future<List<MissingStudentAlert>> listMissingAlerts(String userId) async =>
      _missingAlerts.where((a) => a.guardianUserId == userId).toList();

  @override
  Future<MissingStudentAlert> saveMissingAlert(MissingStudentAlert alert) async {
    _missingAlerts.add(alert);
    return alert;
  }

  @override
  Future<List<LeaveVerification>> listLeaveVerifications(String userId) async =>
      _leaveVerifications.where((v) => v.verifiedBy == userId).toList();

  @override
  Future<LeaveVerification> saveLeaveVerification(LeaveVerification verification) async {
    _leaveVerifications.add(verification);
    return verification;
  }

  @override
  String admissionNumberFor(String studentId) => _admissionNumbers[studentId] ?? '—';

  /// Demo matron/patron assignment for `demo-boardingGuardian@demo.school.tz`.
  static void seedDevFixtures() {
    if (_assignments.isNotEmpty) return;
    _assignments['demo-boardingGuardian'] = const GuardianAssignment(
      hostelId: 'hostel-girls-a',
      hostelName: 'Girls Hostel A',
      roleTitle: 'Matron',
      assignedRooms: ['A-01'],
      assignedBlocks: ['A'],
    );
    _admissionNumbers['std-a-001'] = 'ADM-001';
  }
}
