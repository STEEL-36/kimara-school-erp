import 'package:school_erp_server/src/database/mysql_database.dart';
import 'package:school_erp_server/src/models/hr_models.dart';
import 'package:school_erp_server/src/repositories/hr_repository.dart';
import 'package:school_erp_server/src/repositories/mysql/mysql_staff_assignment_repository.dart';

/// Parsed class + stream from HR "classes assigned" free text.
typedef ClassStreamPair = ({String className, String streamName});

/// Keeps `staff_class_assignments` aligned with HR employee academic info.
class StaffAssignmentSync {
  StaffAssignmentSync(this._hr, this._lookup, {MysqlDatabase? db}) : _db = db;

  final HrRepository _hr;
  final MysqlStaffAssignmentLookup? _lookup;
  final MysqlDatabase? _db;

  Future<void> syncFromEmployee(Employee employee) async {
    if (_lookup == null) return;
    final userId = employee.userId;
    if (userId == null || userId.isEmpty) return;

    if (_isClassTeacher(employee)) {
      await _syncClassTeacherAssignment(employee, userId);
    }
    if (_isSubjectTeacher(employee)) {
      await _syncSubjectTeacherAssignments(employee, userId);
    }
  }

  Future<void> _syncClassTeacherAssignment(Employee employee, String userId) async {
    final raw = employee.profile.academicInfo['classesAssigned']?.toString().trim() ?? '';
    if (raw.isEmpty) return;

    final schoolClassNames = await _schoolClassNames(employee.schoolId);
    final parsed = parseClassesAssigned(raw, schoolClassNames: schoolClassNames);
    if (parsed == null) return;

    await _lookup!.upsertClassAssignment(
      userId: userId,
      schoolId: employee.schoolId,
      teacherName: employee.fullName,
      className: parsed.className,
      streamName: parsed.streamName,
    );
  }

  Future<void> _syncSubjectTeacherAssignments(Employee employee, String userId) async {
    final classRaw = employee.profile.academicInfo['classesAssigned']?.toString().trim() ?? '';
    final subjectsRaw = employee.profile.academicInfo['subjectsAssigned']?.toString().trim() ?? '';
    if (classRaw.isEmpty || subjectsRaw.isEmpty) return;

    final schoolClassNames = await _schoolClassNames(employee.schoolId);
    final parsed = parseClassesAssigned(classRaw, schoolClassNames: schoolClassNames);
    if (parsed == null) return;

    final subjects = subjectsRaw.split(',').map((s) => s.trim()).where((s) => s.isNotEmpty);
    for (final subject in subjects) {
      await _lookup!.upsertSubjectAssignment(
        userId: userId,
        schoolId: employee.schoolId,
        teacherName: employee.fullName,
        className: parsed.className,
        streamName: parsed.streamName,
        subject: subject,
      );
    }
  }

  Future<void> trySyncForUser(String schoolId, String userId) async {
    final employee = await _hr.getEmployeeByUserId(userId);
    if (employee == null || employee.schoolId != schoolId) return;
    await syncFromEmployee(employee);
  }

  Future<List<String>> _schoolClassNames(String schoolId) async {
    if (_db == null) return const [];
    try {
      final conn = await _db.connection();
      final result = await conn.execute(
        'SELECT class_name FROM school_class_levels WHERE school_id = :schoolId AND is_active = 1 ORDER BY sort_order',
        {'schoolId': schoolId},
      );
      return result.rows.map((r) => r.assoc()['class_name'] ?? '').where((n) => n.isNotEmpty).toList();
    } catch (_) {
      return const [];
    }
  }

  bool _isClassTeacher(Employee employee) {
    final roles = _employeeRoles(employee);
    return roles.any((r) => _normalizeRole(r) == 'classteacher');
  }

  bool _isSubjectTeacher(Employee employee) {
    final roles = _employeeRoles(employee);
    return roles.any((r) => _normalizeRole(r) == 'subjectteacher');
  }

  Set<String> _employeeRoles(Employee employee) => {
        employee.roleId,
        if (employee.profile.systemRole != null) employee.profile.systemRole!,
        ...employee.profile.additionalRoles,
      };

  String _normalizeRole(String role) =>
      role.toLowerCase().replaceAll('_', '').replaceAll(' ', '').replaceAll('-', '');
}

/// Best-effort parse for values like "Form 4 A", "Standard I B", or "4".
ClassStreamPair? parseClassesAssigned(String raw, {List<String> schoolClassNames = const []}) {
  final text = raw.trim();
  if (text.isEmpty) return null;

  final first = text.split(',').first.trim();
  if (first.isEmpty) return null;

  final parts = first.split(RegExp(r'\s+'));
  if (parts.length >= 2) {
    final last = parts.last;
    if (RegExp(r'^[A-Za-z]$').hasMatch(last)) {
      return (
        className: parts.sublist(0, parts.length - 1).join(' '),
        streamName: last.toUpperCase(),
      );
    }
  }

  for (final name in schoolClassNames) {
    if (name.toLowerCase() == first.toLowerCase()) {
      return (className: name, streamName: 'A');
    }
  }

  final n = int.tryParse(first);
  if (n != null && n >= 1 && n <= 7) {
    const roman = ['I', 'II', 'III', 'IV', 'V', 'VI', 'VII'];
    final standard = 'Standard ${roman[n - 1]}';
    final form = 'Form $n';
    if (schoolClassNames.any((c) => c == standard)) {
      return (className: standard, streamName: 'A');
    }
    if (schoolClassNames.any((c) => c == form)) {
      return (className: form, streamName: 'A');
    }
    return (className: standard, streamName: 'A');
  }

  return (className: first, streamName: 'A');
}
