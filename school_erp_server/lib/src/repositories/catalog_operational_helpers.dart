import 'package:school_erp_server/src/repositories/catalog_demo_fallback.dart';
import 'package:school_erp_server/src/repositories/catalog_json_repository.dart';
import 'package:school_erp_server/src/tenant/tenant_school_scope.dart';

Future<List<T>> catalogList<T>({
  required CatalogJsonRepository store,
  required String schoolId,
  required Future<List<T>> Function() fallback,
  required T Function(Map<String, dynamic>) fromJson,
}) async {
  final effectiveSchoolId = TenantSchoolScope.resolveSchoolId(schoolId);
  final rows = await store.listForSchool(effectiveSchoolId);
  if (rows.isEmpty) {
    if (CatalogDemoFallback.enabled) return fallback();
    return [];
  }
  return rows.map(fromJson).toList();
}

Future<T> catalogSave<T>({
  required CatalogJsonRepository store,
  required String schoolId,
  required T item,
  required String id,
  required Map<String, dynamic> Function(T) toJson,
}) async {
  final effectiveSchoolId = TenantSchoolScope.resolveSchoolId(schoolId);
  await store.upsert(schoolId: effectiveSchoolId, id: id, fields: toJson(item));
  return item;
}
