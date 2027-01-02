import 'package:school_erp_server/src/models/erp_record.dart';
import 'package:school_erp_server/src/repositories/catalog_store.dart';
import 'package:school_erp_server/src/tenant/tenant_school_scope.dart';

/// Generic catalog-backed JSON persistence for operational modules.
class CatalogJsonRepository {
  CatalogJsonRepository(this._catalog, this._resource, {this.schoolIdField = 'schoolId'});

  final CatalogStore _catalog;
  final String _resource;
  final String schoolIdField;

  Future<List<Map<String, dynamic>>> listForSchool(String schoolId) async {
    final resolvedSchool = TenantSchoolScope.resolveSchoolId(schoolId);
    final items = await _catalog.listForSchool(_resource, resolvedSchool);
    return items.map((r) => {...r.fields, 'id': r.id}).toList();
  }

  Future<Map<String, dynamic>> upsert({
    required String schoolId,
    required String id,
    required Map<String, dynamic> fields,
  }) async {
    final resolvedSchool = TenantSchoolScope.resolveSchoolId(schoolId);
    final payload = {...fields, schoolIdField: resolvedSchool, 'id': id};
    final existing = await _findForSchool(resolvedSchool, id);
    if (existing != null) {
      final updated = await _catalog.update(_resource, id, payload);
      return {...?updated?.fields, 'id': id};
    }
    final created = await _catalog.create(_resource, payload);
    return {...created.fields, 'id': created.id};
  }

  Future<ErpRecord?> _findForSchool(String schoolId, String id) async {
    final items = await _catalog.listForSchool(_resource, schoolId);
    for (final item in items) {
      if (item.id == id) return item;
    }
    return null;
  }
}
