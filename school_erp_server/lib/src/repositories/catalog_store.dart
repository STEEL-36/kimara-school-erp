import 'package:school_erp_server/src/models/erp_record.dart';

/// Persistence for modular ERP catalog data (classes, dormitories, etc.).
abstract class CatalogStore {
  Future<List<ErpRecord>> list(String resource);
  Future<List<ErpRecord>> listForSchool(String resource, String schoolId);
  Future<ErpRecord> create(String resource, Map<String, dynamic> fields);
  Future<ErpRecord?> update(String resource, String id, Map<String, dynamic> fields);
  Future<bool> delete(String resource, String id);
  Future<ErpRecord> markAttendance({
    required String className,
    required String date,
    required int present,
    required int absent,
    required int late,
  });
  Future<ModuleSummary> summary(String module);
}
