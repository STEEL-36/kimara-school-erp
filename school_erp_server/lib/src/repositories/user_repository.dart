import 'package:school_erp_server/src/auth/password_hasher.dart';
import 'package:school_erp_server/src/database/mysql_database.dart';
import 'package:school_erp_server/src/models/auth_user.dart';

abstract class UserRepository {
  Future<AuthUser?> findByEmail(String email);
  Future<AuthUser?> findById(String userId);
  Future<bool> verifyPassword(AuthUser user, String password);
  Future<bool> updatePasswordHash(String userId, String passwordHash, {bool clearMustChangePassword = true});
  Future<void> createUser({
    required String id,
    required String email,
    required String fullName,
    required String passwordHash,
    bool mustChangePassword = false,
  });
  Future<void> assignRole(String userId, String roleCode);
  Future<void> setUserRoles(String userId, List<String> roleCodes);
  Future<List<AuthUser>> listUsersForSchool(String schoolId);
  Future<void> updateUserProfile({required String userId, String? fullName, String? email});
}

class InMemoryUserRepository implements UserRepository {
  final _users = <AuthUser>[];
  final _passwordHashes = <String, String>{};
  final _mustChangePassword = <String, bool>{};
  final _schoolMemberships = <String, List<String>>{};

  /// Registers a user for local/dev in-memory mode (tests or manual bootstrap).
  void register(AuthUser user, {String? password, bool mustChangePassword = false}) {
    _users.add(user);
    if (password != null) {
      _passwordHashes[user.id] = PasswordHasher.hash(password);
    }
    if (mustChangePassword) {
      _mustChangePassword[user.id] = true;
    }
  }

  void registerSchoolMembership(String userId, String schoolId) {
    final ids = _schoolMemberships.putIfAbsent(userId, () => <String>[]);
    if (!ids.contains(schoolId)) ids.add(schoolId);
  }

  /// Default platform owner when MySQL is unavailable (dev only).
  void seedDevPlatformOwnerIfEmpty({
    String email = 'owner@kimara.tz',
    String password = 'PlatformAdmin1!',
    String userId = 'owner-001',
  }) {
    if (_users.isNotEmpty) return;
    register(
      AuthUser(
        id: userId,
        email: email,
        fullName: 'Platform System Owner',
        roleCodes: const ['superAdmin'],
      ),
      password: password,
    );
  }

  @override
  Future<AuthUser?> findByEmail(String email) async {
    final normalized = email.trim().toLowerCase();
    for (final u in _users) {
      if (u.email.toLowerCase() == normalized) return _withMustChange(u);
    }
    return null;
  }

  @override
  Future<AuthUser?> findById(String userId) async {
    for (final u in _users) {
      if (u.id == userId) return _withMustChange(u);
    }
    return null;
  }

  AuthUser _withMustChange(AuthUser user) => AuthUser(
        id: user.id,
        email: user.email,
        fullName: user.fullName,
        roleCodes: user.roleCodes,
        isActive: user.isActive,
        mustChangePassword: _mustChangePassword[user.id] ?? user.mustChangePassword,
      );

  @override
  Future<bool> verifyPassword(AuthUser user, String password) async {
    final hash = _passwordHashes[user.id];
    if (hash == null) return false;
    return PasswordHasher.verify(password, hash);
  }

  @override
  Future<bool> updatePasswordHash(
    String userId,
    String passwordHash, {
    bool clearMustChangePassword = true,
  }) async {
    if (await findById(userId) == null) return false;
    _passwordHashes[userId] = passwordHash;
    if (clearMustChangePassword) {
      _mustChangePassword[userId] = false;
      final index = _users.indexWhere((u) => u.id == userId);
      if (index >= 0) {
        final u = _users[index];
        _users[index] = AuthUser(
          id: u.id,
          email: u.email,
          fullName: u.fullName,
          roleCodes: u.roleCodes,
          isActive: u.isActive,
          mustChangePassword: false,
        );
      }
    }
    return true;
  }

  @override
  Future<void> createUser({
    required String id,
    required String email,
    required String fullName,
    required String passwordHash,
    bool mustChangePassword = false,
  }) async {
    final normalized = email.trim().toLowerCase();
    if (await findByEmail(normalized) != null) {
      throw ArgumentError('User already exists');
    }
    _users.add(
      AuthUser(
        id: id,
        email: normalized,
        fullName: fullName.trim(),
        roleCodes: const [],
        mustChangePassword: mustChangePassword,
      ),
    );
    _passwordHashes[id] = passwordHash;
    if (mustChangePassword) _mustChangePassword[id] = true;
  }

  @override
  Future<void> assignRole(String userId, String roleCode) async {
    final index = _users.indexWhere((u) => u.id == userId);
    if (index < 0) throw StateError('User not found');
    final u = _users[index];
    if (u.roleCodes.contains(roleCode)) return;
    _users[index] = AuthUser(
      id: u.id,
      email: u.email,
      fullName: u.fullName,
      roleCodes: [...u.roleCodes, roleCode],
      isActive: u.isActive,
      mustChangePassword: _mustChangePassword[userId] ?? u.mustChangePassword,
    );
  }

  @override
  Future<void> setUserRoles(String userId, List<String> roleCodes) async {
    final index = _users.indexWhere((u) => u.id == userId);
    if (index < 0) throw StateError('User not found');
    final u = _users[index];
    final unique = roleCodes.where((r) => r.trim().isNotEmpty).toSet().toList();
    _users[index] = AuthUser(
      id: u.id,
      email: u.email,
      fullName: u.fullName,
      roleCodes: unique.isEmpty ? u.roleCodes : unique,
      isActive: u.isActive,
      mustChangePassword: _mustChangePassword[userId] ?? u.mustChangePassword,
    );
  }

  @override
  Future<List<AuthUser>> listUsersForSchool(String schoolId) async {
    final result = <AuthUser>[];
    for (final u in _users) {
      final schools = _schoolMemberships[u.id] ?? const <String>[];
      if (schools.contains(schoolId)) {
        result.add(await findById(u.id) ?? u);
      }
    }
    result.sort((a, b) => a.fullName.compareTo(b.fullName));
    return result;
  }

  @override
  Future<void> updateUserProfile({required String userId, String? fullName, String? email}) async {
    final index = _users.indexWhere((u) => u.id == userId);
    if (index < 0) throw StateError('User not found');
    final u = _users[index];
    final normalizedEmail = email?.trim().toLowerCase();
    if (normalizedEmail != null && normalizedEmail.isNotEmpty) {
      final existing = await findByEmail(normalizedEmail);
      if (existing != null && existing.id != userId) {
        throw ArgumentError('A user with this email already exists');
      }
    }
    _users[index] = AuthUser(
      id: u.id,
      email: normalizedEmail ?? u.email,
      fullName: fullName?.trim().isNotEmpty == true ? fullName!.trim() : u.fullName,
      roleCodes: u.roleCodes,
      isActive: u.isActive,
      mustChangePassword: _mustChangePassword[userId] ?? u.mustChangePassword,
    );
  }
}

class MysqlUserRepository implements UserRepository {
  MysqlUserRepository(this._db);
  final MysqlDatabase _db;

  @override
  Future<AuthUser?> findByEmail(String email) async {
    final conn = await _db.connection();
    final result = await conn.execute(
      '''
      SELECT u.id, u.email, u.full_name, u.is_active, u.password_hash, u.must_change_password
      FROM users u
      WHERE LOWER(u.email) = LOWER(:email)
      LIMIT 1
      ''',
      {'email': email.trim()},
    );
    if (result.rows.isEmpty) return null;
    return _loadUserWithRoles(result.rows.first.assoc());
  }

  @override
  Future<AuthUser?> findById(String userId) async {
    final conn = await _db.connection();
    final result = await conn.execute(
      '''
      SELECT u.id, u.email, u.full_name, u.is_active, u.password_hash, u.must_change_password
      FROM users u
      WHERE u.id = :id
      LIMIT 1
      ''',
      {'id': userId},
    );
    if (result.rows.isEmpty) return null;
    return _loadUserWithRoles(result.rows.first.assoc());
  }

  @override
  Future<bool> verifyPassword(AuthUser user, String password) async {
    final conn = await _db.connection();
    final result = await conn.execute(
      'SELECT password_hash FROM users WHERE id = :id LIMIT 1',
      {'id': user.id},
    );
    if (result.rows.isEmpty) return false;
    final hash = result.rows.first.assoc()['password_hash'] ?? '';
    return PasswordHasher.verify(password, hash);
  }

  @override
  Future<bool> updatePasswordHash(
    String userId,
    String passwordHash, {
    bool clearMustChangePassword = true,
  }) async {
    final conn = await _db.connection();
    final result = await conn.execute(
      '''
      UPDATE users
      SET password_hash = :hash,
          must_change_password = :mustChange,
          updated_at = NOW()
      WHERE id = :id
      ''',
      {
        'hash': passwordHash,
        'id': userId,
        'mustChange': clearMustChangePassword ? 0 : 1,
      },
    );
    return result.affectedRows.toInt() > 0;
  }

  @override
  Future<void> createUser({
    required String id,
    required String email,
    required String fullName,
    required String passwordHash,
    bool mustChangePassword = false,
  }) async {
    final conn = await _db.connection();
    await conn.execute(
      '''
      INSERT INTO users (id, email, password_hash, full_name, is_active, must_change_password, created_at, updated_at)
      VALUES (:id, :email, :hash, :fullName, 1, :mustChange, NOW(), NOW())
      ''',
      {
        'id': id,
        'email': email.trim().toLowerCase(),
        'hash': passwordHash,
        'fullName': fullName.trim(),
        'mustChange': mustChangePassword ? 1 : 0,
      },
    );
  }

  @override
  Future<void> assignRole(String userId, String roleCode) async {
    final conn = await _db.connection();
    final role = await conn.execute(
      'SELECT id FROM roles WHERE code = :roleCode LIMIT 1',
      {'roleCode': roleCode},
    );
    if (role.rows.isEmpty) {
      throw ArgumentError('Unknown role: $roleCode');
    }
    await conn.execute(
      '''
      INSERT INTO user_roles (id, user_id, role_id, created_at)
      SELECT UUID(), :userId, r.id, NOW()
      FROM roles r
      WHERE r.code = :roleCode
      LIMIT 1
      ''',
      {'userId': userId, 'roleCode': roleCode},
    );
  }

  @override
  Future<void> setUserRoles(String userId, List<String> roleCodes) async {
    final conn = await _db.connection();
    await conn.execute('DELETE FROM user_roles WHERE user_id = :userId', {'userId': userId});
    for (final code in roleCodes.toSet()) {
      if (code.trim().isEmpty) continue;
      await assignRole(userId, code);
    }
  }

  @override
  Future<List<AuthUser>> listUsersForSchool(String schoolId) async {
    final conn = await _db.connection();
    final result = await conn.execute(
      '''
      SELECT u.id
      FROM users u
      JOIN user_school_memberships m ON m.user_id = u.id
      WHERE m.school_id = :schoolId AND m.status = 'ACTIVE'
      ORDER BY u.full_name ASC
      ''',
      {'schoolId': schoolId},
    );
    final users = <AuthUser>[];
    for (final row in result.rows) {
      final id = row.assoc()['id'] ?? '';
      if (id.isEmpty) continue;
      final user = await findById(id);
      if (user != null) users.add(user);
    }
    return users;
  }

  @override
  Future<void> updateUserProfile({required String userId, String? fullName, String? email}) async {
    if (await findById(userId) == null) throw StateError('User not found');

    final normalizedEmail = email?.trim().toLowerCase();
    if (normalizedEmail != null && normalizedEmail.isNotEmpty) {
      final existing = await findByEmail(normalizedEmail);
      if (existing != null && existing.id != userId) {
        throw ArgumentError('A user with this email already exists');
      }
    }

    final conn = await _db.connection();
    final updates = <String>[];
    final params = <String, dynamic>{'id': userId};
    if (fullName != null && fullName.trim().isNotEmpty) {
      updates.add('full_name = :fullName');
      params['fullName'] = fullName.trim();
    }
    if (normalizedEmail != null && normalizedEmail.isNotEmpty) {
      updates.add('email = :email');
      params['email'] = normalizedEmail;
    }
    if (updates.isEmpty) return;
    updates.add('updated_at = NOW()');
    await conn.execute(
      'UPDATE users SET ${updates.join(', ')} WHERE id = :id',
      params,
    );
  }

  Future<AuthUser> _loadUserWithRoles(Map<String, String?> row) async {
    final userId = row['id'] ?? '';
    final conn = await _db.connection();
    final rolesResult = await conn.execute(
      '''
      SELECT r.code
      FROM user_roles ur
      JOIN roles r ON r.id = ur.role_id
      WHERE ur.user_id = :userId
      ''',
      {'userId': userId},
    );
    final roles = rolesResult.rows.map((r) => r.assoc()['code'] ?? '').where((c) => c.isNotEmpty).toList();
    return AuthUser(
      id: userId,
      email: row['email'] ?? '',
      fullName: row['full_name'] ?? '',
      roleCodes: roles.isEmpty ? ['parent'] : roles,
      isActive: (row['is_active'] ?? '1') == '1',
      mustChangePassword: (row['must_change_password'] ?? '0') == '1',
    );
  }
}
