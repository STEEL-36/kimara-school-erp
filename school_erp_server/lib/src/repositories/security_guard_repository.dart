abstract class SecurityGuardRepository {
  Future<String?> staffIdForUser(String userId);
  Future<String> instructionsForStaff(String staffId);
  Future<List<Map<String, dynamic>>> emergencyContacts();
}

class InMemorySecurityGuardRepository implements SecurityGuardRepository {
  static const _userStaffMap = <String, dynamic>{};

  static const _instructions = <String, dynamic>{};

  static final _emergencyContacts = <Map<String, dynamic>>[];

  @override
  Future<String?> staffIdForUser(String userId) async => _userStaffMap[userId];

  @override
  Future<String> instructionsForStaff(String staffId) async =>
      _instructions[staffId] ?? 'Follow standard security procedures. Report incidents immediately.';

  @override
  Future<List<Map<String, dynamic>>> emergencyContacts() async =>
      _emergencyContacts.map((e) => Map<String, dynamic>.from(e)).toList();
}
