import 'package:school_erp_server/src/repositories/academic_unit_assignment_repository.dart';
import 'package:school_erp_server/src/tenant/staff_academic_unit_service.dart';
import 'package:test/test.dart';

class _FakeAssignments implements AcademicUnitAssignmentRepository {
  final _map = <String, List<String>>{};

  void seed(String userId, String unit) => _map[userId] = [unit];

  @override
  Future<void> assign({required String userId, required String academicUnit}) async {
    _map.putIfAbsent(userId, () => []).add(academicUnit);
  }

  @override
  Future<void> remove({required String userId, required String academicUnit}) async {
    _map[userId]?.remove(academicUnit);
  }

  @override
  Future<List<String>> unitsForUser(String userId) async => _map[userId] ?? const [];
}

void main() {
  test('unit headmasters only see staff in their academic unit', () async {
    final repo = _FakeAssignments()
      ..seed('lower-hm', 'LOWER')
      ..seed('sec-am', 'SECONDARY');
    final service = StaffAcademicUnitService(repo);

    expect(
      await service.staffBelongsToUnit(
        userId: 'lower-hm',
        roleCodes: ['headmasterLower'],
        filterUnit: 'LOWER',
      ),
      isTrue,
    );
    expect(
      await service.staffBelongsToUnit(
        userId: 'sec-am',
        roleCodes: ['academicMasterSecondary'],
        filterUnit: 'LOWER',
      ),
      isFalse,
    );
  });

  test('class teachers require unit assignment', () async {
    final repo = _FakeAssignments()..seed('ct-lower', 'LOWER');
    final service = StaffAcademicUnitService(repo);

    expect(
      await service.staffBelongsToUnit(
        userId: 'ct-lower',
        roleCodes: ['classTeacher'],
        filterUnit: 'LOWER',
      ),
      isTrue,
    );
    expect(
      await service.staffBelongsToUnit(
        userId: 'ct-lower',
        roleCodes: ['classTeacher'],
        filterUnit: 'SECONDARY',
      ),
      isFalse,
    );
    expect(
      await service.staffBelongsToUnit(
        userId: 'unassigned',
        roleCodes: ['classTeacher'],
        filterUnit: 'LOWER',
      ),
      isFalse,
    );
  });
}
