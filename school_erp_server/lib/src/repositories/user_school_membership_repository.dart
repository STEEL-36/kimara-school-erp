import 'package:school_erp_server/src/database/mysql_database.dart';

abstract class UserSchoolMembershipRepository {
  Future<void> addMembership({required String userId, required String schoolId});
  Future<void> removeMembership({required String userId, required String schoolId});
  Future<bool> isMember(String userId, String schoolId);
  Future<List<String>> schoolIdsForUser(String userId);
  Future<List<String>> userIdsForSchool(String schoolId);
}

class InMemoryUserSchoolMembershipRepository implements UserSchoolMembershipRepository {
  final _byUser = <String, Set<String>>{};

  void register(String userId, List<String> schoolIds) {
    final set = _byUser.putIfAbsent(userId, () => <String>{});
    set.addAll(schoolIds);
  }

  @override
  Future<void> addMembership({required String userId, required String schoolId}) async {
    _byUser.putIfAbsent(userId, () => <String>{}).add(schoolId);
  }

  @override
  Future<void> removeMembership({required String userId, required String schoolId}) async {
    _byUser[userId]?.remove(schoolId);
  }

  @override
  Future<bool> isMember(String userId, String schoolId) async {
    return _byUser[userId]?.contains(schoolId) ?? false;
  }

  @override
  Future<List<String>> schoolIdsForUser(String userId) async {
    return (_byUser[userId] ?? const <String>{}).toList()..sort();
  }

  @override
  Future<List<String>> userIdsForSchool(String schoolId) async {
    final ids = <String>[];
    for (final entry in _byUser.entries) {
      if (entry.value.contains(schoolId)) ids.add(entry.key);
    }
    ids.sort();
    return ids;
  }
}

class MysqlUserSchoolMembershipRepository implements UserSchoolMembershipRepository {
  MysqlUserSchoolMembershipRepository(this._db);
  final MysqlDatabase _db;

  @override
  Future<void> addMembership({required String userId, required String schoolId}) async {
    final conn = await _db.connection();
    await conn.execute(
      '''
      INSERT INTO user_school_memberships (user_id, school_id, status, assigned_at)
      VALUES (:userId, :schoolId, 'ACTIVE', NOW())
      ON DUPLICATE KEY UPDATE status = 'ACTIVE', assigned_at = NOW()
      ''',
      {'userId': userId, 'schoolId': schoolId},
    );
  }

  @override
  Future<void> removeMembership({required String userId, required String schoolId}) async {
    final conn = await _db.connection();
    await conn.execute(
      '''
      DELETE FROM user_school_memberships
      WHERE user_id = :userId AND school_id = :schoolId
      ''',
      {'userId': userId, 'schoolId': schoolId},
    );
  }

  @override
  Future<bool> isMember(String userId, String schoolId) async {
    final conn = await _db.connection();
    final result = await conn.execute(
      '''
      SELECT 1
      FROM user_school_memberships
      WHERE user_id = :userId AND school_id = :schoolId AND status = 'ACTIVE'
      LIMIT 1
      ''',
      {'userId': userId, 'schoolId': schoolId},
    );
    return result.rows.isNotEmpty;
  }

  @override
  Future<List<String>> schoolIdsForUser(String userId) async {
    final conn = await _db.connection();
    final result = await conn.execute(
      '''
      SELECT school_id
      FROM user_school_memberships
      WHERE user_id = :userId AND status = 'ACTIVE'
      ORDER BY school_id ASC
      ''',
      {'userId': userId},
    );
    return result.rows.map((r) => r.assoc()['school_id'] ?? '').where((id) => id.isNotEmpty).toList();
  }

  @override
  Future<List<String>> userIdsForSchool(String schoolId) async {
    final conn = await _db.connection();
    final result = await conn.execute(
      '''
      SELECT user_id
      FROM user_school_memberships
      WHERE school_id = :schoolId AND status = 'ACTIVE'
      ORDER BY user_id ASC
      ''',
      {'schoolId': schoolId},
    );
    return result.rows.map((r) => r.assoc()['user_id'] ?? '').where((id) => id.isNotEmpty).toList();
  }
}
