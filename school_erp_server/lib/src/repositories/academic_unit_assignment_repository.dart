/// User ↔ academic unit assignments (LOWER / SECONDARY).
abstract class AcademicUnitAssignmentRepository {
  Future<List<String>> unitsForUser(String userId);
  Future<void> assign({required String userId, required String academicUnit});
  Future<void> remove({required String userId, required String academicUnit});
}

class InMemoryAcademicUnitAssignmentRepository implements AcademicUnitAssignmentRepository {
  InMemoryAcademicUnitAssignmentRepository._();
  static final shared = InMemoryAcademicUnitAssignmentRepository._();

  final _assignments = <String, Set<String>>{};

  @override
  Future<List<String>> unitsForUser(String userId) async {
    return (_assignments[userId] ?? {}).toList();
  }

  @override
  Future<void> assign({required String userId, required String academicUnit}) async {
    _assignments.putIfAbsent(userId, () => {}).add(academicUnit);
  }

  @override
  Future<void> remove({required String userId, required String academicUnit}) async {
    _assignments[userId]?.remove(academicUnit);
  }
}
