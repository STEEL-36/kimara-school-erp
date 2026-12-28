import 'package:school_erp_server/src/models/erp_role.dart';
import 'package:school_erp_server/src/repositories/hr_repository.dart';
import 'package:school_erp_server/src/repositories/student_repository.dart';
import 'package:school_erp_server/src/repositories/user_repository.dart';
import 'package:school_erp_server/src/services/school_user_management_service.dart';

/// Industry-standard audience targeting for school messaging:
/// audience (STAFF | PARENT) + scope (ALL | ROLE | INDIVIDUAL | CLASS).
class MessageAudienceTarget {
  const MessageAudienceTarget({
    required this.audienceType,
    required this.targetScope,
    this.targetRoles = const [],
    this.targetDepartmentIds = const [],
    this.targetUserIds = const [],
    this.targetClassName,
    this.targetStreamName,
  });

  final String audienceType;
  final String targetScope;
  final List<String> targetRoles;
  final List<String> targetDepartmentIds;
  final List<String> targetUserIds;
  final String? targetClassName;
  final String? targetStreamName;

  factory MessageAudienceTarget.fromBody(Map<String, dynamic> body) {
    final audience = (body['audienceType'] as String? ?? 'PARENT').toUpperCase();
    final scope = (body['targetScope'] as String? ?? 'ALL').toUpperCase();
    final roles = (body['targetRoles'] as List<dynamic>? ?? [])
        .map((e) => e.toString())
        .where((e) => e.isNotEmpty)
        .toList();
    final departmentIds = (body['targetDepartmentIds'] as List<dynamic>? ?? [])
        .map((e) => e.toString())
        .where((e) => e.isNotEmpty)
        .toList();
    final ids = (body['targetUserIds'] as List<dynamic>? ??
            (body['targetUserId'] != null ? [body['targetUserId']] : []))
        .map((e) => e.toString())
        .where((e) => e.isNotEmpty)
        .toList();
    return MessageAudienceTarget(
      audienceType: audience,
      targetScope: scope,
      targetRoles: roles,
      targetDepartmentIds: departmentIds,
      targetUserIds: ids,
      targetClassName: body['targetClassName'] as String?,
      targetStreamName: body['targetStreamName'] as String?,
    );
  }

  void validate() {
    if (audienceType != 'STAFF' && audienceType != 'PARENT' && audienceType != 'BOTH') {
      throw StateError('audienceType must be STAFF, PARENT, or BOTH');
    }
    if (audienceType == 'BOTH' && targetScope != 'ALL') {
      throw StateError('Everyone (staff + parents) requires scope ALL');
    }
    const scopes = {'ALL', 'ROLE', 'DEPARTMENT', 'INDIVIDUAL', 'CLASS'};
    if (!scopes.contains(targetScope)) {
      throw StateError('targetScope must be ALL, ROLE, DEPARTMENT, INDIVIDUAL, or CLASS');
    }
    if (targetScope == 'ROLE' && targetRoles.isEmpty) {
      throw StateError('Select at least one role');
    }
    if (targetScope == 'DEPARTMENT' && targetDepartmentIds.isEmpty) {
      throw StateError('Select at least one department');
    }
    if (targetScope == 'INDIVIDUAL' && targetUserIds.isEmpty) {
      throw StateError('Select at least one recipient');
    }
    if (targetScope == 'CLASS') {
      if (audienceType != 'PARENT') {
        throw StateError('Class batch is only available for parent audience');
      }
      if ((targetClassName ?? '').trim().isEmpty) {
        throw StateError('Class is required for class batch');
      }
    }
  }
}

class MessageRecipient {
  const MessageRecipient({required this.id, required this.fullName, this.email, this.primaryRole});

  final String id;
  final String fullName;
  final String? email;
  final String? primaryRole;
}

class MessageAudienceResolver {
  MessageAudienceResolver({
    required SchoolUserManagementService schoolUsers,
    required StudentRepository students,
    required UserRepository users,
    required HrRepository hr,
  })  : _schoolUsers = schoolUsers,
        _students = students,
        _users = users,
        _hr = hr;

  final SchoolUserManagementService _schoolUsers;
  final StudentRepository _students;
  final UserRepository _users;
  final HrRepository _hr;

  Future<Map<String, dynamic>> audienceOptions(String schoolId) async {
    final staff = await _listStaff(schoolId);
    final parents = await _listParents(schoolId);
    final classes = _distinctClassGroups(parents);
    final departments = await _hr.listDepartments(schoolId);
    return {
      'staffRoles': SchoolUserManagementService.assignableRoles
          .map((r) => {'code': r.$1, 'label': r.$2})
          .toList(),
      'departments': departments
          .map((d) => {'id': d.id, 'code': d.code, 'label': d.name})
          .toList(),
      'staff': staff,
      'parents': parents,
      'classes': classes,
    };
  }

  Future<List<MessageRecipient>> resolve({
    required String schoolId,
    required MessageAudienceTarget target,
  }) async {
    target.validate();
    if (target.audienceType == 'BOTH') {
      final staff = await _resolveStaff(
        schoolId,
        MessageAudienceTarget(audienceType: 'STAFF', targetScope: 'ALL'),
      );
      final parents = await _resolveParents(
        schoolId,
        MessageAudienceTarget(audienceType: 'PARENT', targetScope: 'ALL'),
      );
      final byId = <String, MessageRecipient>{};
      for (final r in [...staff, ...parents]) {
        byId[r.id] = r;
      }
      return byId.values.toList();
    }
    if (target.audienceType == 'STAFF') {
      return _resolveStaff(schoolId, target);
    }
    return _resolveParents(schoolId, target);
  }

  String describeTarget(MessageAudienceTarget target, {int? recipientCount}) {
    final count = recipientCount;
    final suffix = count != null ? ' ($count)' : '';
    switch (target.targetScope) {
      case 'ALL':
        if (target.audienceType == 'BOTH') return 'Everyone (staff + parents)$suffix';
        return target.audienceType == 'STAFF' ? 'All staff$suffix' : 'All parents$suffix';
      case 'ROLE':
        final roles = target.targetRoles.join(', ');
        return 'Staff: $roles$suffix';
      case 'DEPARTMENT':
        final deptCount = target.targetDepartmentIds.length;
        return deptCount == 1 ? 'Staff department$suffix' : 'Staff departments ($deptCount)$suffix';
      case 'INDIVIDUAL':
        return target.audienceType == 'STAFF' ? 'Selected staff$suffix' : 'Selected parents$suffix';
      case 'CLASS':
        final stream = (target.targetStreamName ?? '').trim();
        final cls = target.targetClassName ?? '';
        return stream.isEmpty ? 'Class $cls parents$suffix' : '$cls $stream parents$suffix';
      default:
        return 'Recipients$suffix';
    }
  }

  Future<List<MessageRecipient>> _resolveStaff(String schoolId, MessageAudienceTarget target) async {
    final staff = await _listStaff(schoolId);
    switch (target.targetScope) {
      case 'ALL':
        return staff.map(_recipientFromStaff).toList();
      case 'ROLE':
        final roles = target.targetRoles.map((e) => e.toLowerCase()).toSet();
        return staff
            .where((u) {
              final primary = (u['primaryRole'] as String? ?? '').toLowerCase();
              final allRoles = (u['roles'] as List<dynamic>? ?? []).map((e) => e.toString().toLowerCase());
              return roles.contains(primary) || allRoles.any(roles.contains);
            })
            .map(_recipientFromStaff)
            .toList();
      case 'DEPARTMENT':
        final deptIds = target.targetDepartmentIds.toSet();
        return staff
            .where((u) {
              final deptId = u['departmentId'] as String? ?? '';
              return deptId.isNotEmpty && deptIds.contains(deptId);
            })
            .map(_recipientFromStaff)
            .toList();
      case 'INDIVIDUAL':
        final ids = target.targetUserIds.toSet();
        return staff.where((u) => ids.contains(u['id'])).map(_recipientFromStaff).toList();
      default:
        throw StateError('Invalid staff target scope');
    }
  }

  Future<List<MessageRecipient>> _resolveParents(String schoolId, MessageAudienceTarget target) async {
    var parents = await _listParents(schoolId);
    switch (target.targetScope) {
      case 'ALL':
        return parents.map(_recipientFromParent).toList();
      case 'CLASS':
        final cls = target.targetClassName ?? '';
        final stream = (target.targetStreamName ?? '').trim();
        parents = parents.where((p) {
          final classes = (p['childrenClasses'] as List<dynamic>? ?? []);
          return classes.any((c) {
            final parts = c.toString().split('|');
            if (parts.length < 2) return parts.first == cls;
            final matchClass = parts[0] == cls;
            if (stream.isEmpty) return matchClass;
            return matchClass && parts[1] == stream;
          });
        }).toList();
        return parents.map(_recipientFromParent).toList();
      case 'INDIVIDUAL':
        final ids = target.targetUserIds.toSet();
        return parents.where((p) => ids.contains(p['id'])).map(_recipientFromParent).toList();
      default:
        throw StateError('Invalid parent target scope');
    }
  }

  Future<List<Map<String, dynamic>>> _listStaff(String schoolId) async {
    final users = await _schoolUsers.listSchoolUsers(schoolId);
    return users.where((u) {
      if (u['isActive'] == false) return false;
      final roles = (u['roles'] as List<dynamic>? ?? []).map((e) => e.toString()).toList();
      if (roles.isEmpty) return false;
      if (roles.length == 1 && roles.first == ErpRole.parent.name) return false;
      return !roles.every((r) => r == ErpRole.parent.name);
    }).toList();
  }

  Future<List<Map<String, dynamic>>> _listParents(String schoolId) async {
    final allUsers = await _users.listUsersForSchool(schoolId);
    final parentUsers = allUsers.where((u) => u.roleCodes.contains(ErpRole.parent.name) && u.isActive);

    final results = <Map<String, dynamic>>[];
    for (final user in parentUsers) {
      final schoolStudentIds = (await _students.listStudents(schoolId: schoolId)).map((s) => s.id).toSet();
      final children = await _students.listStudentsForParent(user.id);
      final schoolChildren = children.where((c) => schoolStudentIds.contains(c.id)).toList();
      if (schoolChildren.isEmpty) continue;
      results.add({
        'id': user.id,
        'email': user.email,
        'fullName': user.fullName,
        'childrenClasses': schoolChildren.map((c) => '${c.className}|${c.streamName}').toSet().toList(),
        'childrenCount': schoolChildren.length,
      });
    }
    results.sort((a, b) => (a['fullName'] as String).compareTo(b['fullName'] as String));
    return results;
  }

  List<Map<String, dynamic>> _distinctClassGroups(List<Map<String, dynamic>> parents) {
    final seen = <String, Map<String, dynamic>>{};
    for (final parent in parents) {
      for (final raw in parent['childrenClasses'] as List<dynamic>? ?? []) {
        final parts = raw.toString().split('|');
        if (parts.isEmpty) continue;
        final className = parts[0];
        final streamName = parts.length > 1 ? parts[1] : '';
        final key = streamName.isEmpty ? className : '$className|$streamName';
        seen.putIfAbsent(
          key,
          () => {'className': className, 'streamName': streamName, 'label': streamName.isEmpty ? className : '$className $streamName'},
        );
      }
    }
    final list = seen.values.toList();
    list.sort((a, b) => (a['label'] as String).compareTo(b['label'] as String));
    return list;
  }

  MessageRecipient _recipientFromStaff(Map<String, dynamic> u) => MessageRecipient(
        id: u['id'] as String,
        fullName: u['fullName'] as String? ?? u['email'] as String? ?? u['id'] as String,
        email: u['email'] as String?,
        primaryRole: u['primaryRole'] as String?,
      );

  MessageRecipient _recipientFromParent(Map<String, dynamic> p) => MessageRecipient(
        id: p['id'] as String,
        fullName: p['fullName'] as String? ?? p['email'] as String? ?? p['id'] as String,
        email: p['email'] as String?,
        primaryRole: ErpRole.parent.name,
      );
}
