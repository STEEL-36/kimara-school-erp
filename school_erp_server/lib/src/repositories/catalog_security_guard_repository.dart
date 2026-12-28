import 'package:school_erp_server/src/repositories/catalog_json_repository.dart';
import 'package:school_erp_server/src/repositories/catalog_store.dart';
import 'package:school_erp_server/src/repositories/security_guard_repository.dart';

class CatalogSecurityGuardRepository implements SecurityGuardRepository {
  CatalogSecurityGuardRepository(this._catalog, {this.schoolId = 'sch-1'});

  final CatalogStore _catalog;
  final String schoolId;
  final _mem = InMemorySecurityGuardRepository();

  CatalogJsonRepository _r(String name) => CatalogJsonRepository(_catalog, name);

  @override
  Future<String?> staffIdForUser(String userId) async {
    final rows = await _r('security-guard-user-links').listForSchool(schoolId);
    for (final row in rows) {
      if (row['userId'] == userId) return row['staffId'] as String?;
    }
    return _mem.staffIdForUser(userId);
  }

  @override
  Future<String> instructionsForStaff(String staffId) async {
    final rows = await _r('security-guard-instructions').listForSchool(schoolId);
    for (final row in rows) {
      if (row['staffId'] == staffId) {
        return row['instructions'] as String? ?? '';
      }
    }
    return _mem.instructionsForStaff(staffId);
  }

  @override
  Future<List<Map<String, dynamic>>> emergencyContacts() async {
    final rows = await _r('security-emergency-contacts').listForSchool(schoolId);
    if (rows.isEmpty) return _mem.emergencyContacts();
    return rows
        .map(
          (r) => {
            'name': r['name'] ?? '',
            'role': r['role'] ?? '',
            'phone': r['phone'] ?? '',
          },
        )
        .toList();
  }
}
