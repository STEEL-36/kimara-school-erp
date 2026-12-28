import 'package:school_erp_server/src/models/student_registration.dart';
import 'package:school_erp_server/src/models/student_summary.dart';
import 'package:school_erp_server/src/repositories/catalog_store.dart';
import 'package:school_erp_server/src/services/student_service.dart';

/// Class capacity, enrollment, transfers, and movement history.
class ClassManagementService {
  ClassManagementService(this._students, {CatalogStore? catalog}) : _catalog = catalog;

  final StudentService _students;
  final CatalogStore? _catalog;

  Future<List<Map<String, dynamic>>> listClassStatistics({
    required String schoolId,
    String? division,
    String? academicUnit,
  }) async {
    final summaries = await _students.listStudents(schoolId: schoolId);
    final capacities = await _loadCapacities();
    final byClass = <String, List<dynamic>>{};
    for (final s in summaries) {
      if (division != null && division.isNotEmpty) {
        final reg = await _students.getStudent(s.id);
        if (reg?.division != division) continue;
      }
      if (academicUnit != null && academicUnit.isNotEmpty) {
        final reg = await _students.getStudent(s.id);
        if (reg?.academicUnit != academicUnit) continue;
      }
      final key = '${s.className}|${s.streamName}';
      byClass.putIfAbsent(key, () => []).add(s);
    }

    return byClass.entries.map((e) {
      final parts = e.key.split('|');
      final className = parts.first;
      final streamName = parts.length > 1 ? parts[1] : '';
      final students = e.value.cast<StudentSummary>();
      final capacity = capacities['$className|$streamName'] ?? capacities[className] ?? 0;
      final active = students.where((s) => s.studentStatus == 'ACTIVE').length;
      return {
        'className': className,
        'streamName': streamName,
        'enrollment': students.length,
        'activeEnrollment': active,
        'capacity': capacity,
        'availableSeats': capacity > 0 ? (capacity - students.length).clamp(0, capacity) : null,
        'occupancyPercent': capacity > 0
            ? double.parse(((students.length / capacity) * 100).toStringAsFixed(1))
            : null,
        'maleStudents': 0,
        'femaleStudents': 0,
      };
    }).toList()
      ..sort((a, b) => '${a['className']}${a['streamName']}'.compareTo('${b['className']}${b['streamName']}'));
  }

  Future<Map<String, dynamic>> classDetail({
    required String schoolId,
    required String className,
    String? streamName,
  }) async {
    final stats = await listClassStatistics(schoolId: schoolId);
    final match = stats.where((c) {
      if (c['className'] != className) return false;
      if (streamName != null && streamName.isNotEmpty) return c['streamName'] == streamName;
      return true;
    }).firstOrNull;
    final students = await _students.listStudents(schoolId: schoolId);
    final enrolled = <Map<String, dynamic>>[];
    for (final s in students) {
      if (s.className != className) continue;
      if (streamName != null && streamName.isNotEmpty && s.streamName != streamName) continue;
      final reg = await _students.getStudent(s.id);
      enrolled.add({
        'id': s.id,
        'fullName': s.fullName,
        'admissionNo': s.admissionNo,
        'gender': reg?.gender ?? '',
        'studentStatus': s.studentStatus,
        'streamName': s.streamName,
      });
    }
    return {
      'statistics': match ?? {'className': className, 'streamName': streamName ?? '', 'enrollment': 0},
      'students': enrolled,
    };
  }

  Future<List<Map<String, dynamic>>> movementHistory(String studentId) =>
      _students.listMovementHistory(studentId);

  Future<StudentRegistration> transferBetweenStreams({
    required String studentId,
    required String streamName,
    required String transferredBy,
  }) async {
    final current = await _students.getStudent(studentId);
    if (current == null) throw StateError('Student not found');
    return _students.transferStudent(
      studentId: studentId,
      className: current.className,
      streamName: streamName,
      transferredBy: transferredBy,
      reason: 'STREAM_TRANSFER',
    );
  }

  Future<StudentRegistration> transferBetweenDivisions({
    required String studentId,
    required String className,
    required String streamName,
    required String division,
    required String academicUnit,
    required String transferredBy,
  }) async {
    return _students.transferStudent(
      studentId: studentId,
      className: className,
      streamName: streamName,
      transferredBy: transferredBy,
      division: division,
      academicUnit: academicUnit,
      reason: 'DIVISION_TRANSFER',
    );
  }

  Future<Map<String, int>> _loadCapacities() async {
    final catalog = _catalog;
    if (catalog == null) return {};
    final rows = await catalog.list('classes');
    final map = <String, int>{};
    for (final row in rows) {
      final name = row.fields['name'] as String? ?? row.fields['className'] as String? ?? '';
      final stream = row.fields['stream'] as String? ?? row.fields['streamName'] as String? ?? '';
      final capacity = row.fields['capacity'];
      if (name.isEmpty || capacity == null) continue;
      final cap = int.tryParse('$capacity') ?? 0;
      if (stream.isNotEmpty) {
        map['$name|$stream'] = cap;
      } else {
        map[name] = cap;
      }
    }
    return map;
  }
}
