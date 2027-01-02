import 'package:school_erp_server/src/models/erp_record.dart';
import 'package:school_erp_server/src/repositories/catalog_store.dart';
import 'package:school_erp_server/src/repositories/catalog_summary.dart';

/// In-memory catalog for all ERP modules (default when MySQL is off).
class InMemoryCatalogRepository implements CatalogStore {
  InMemoryCatalogRepository() {
    _store = {};
  }

  late final Map<String, List<ErpRecord>> _store;
  int _seq = 100;

  String _newId(String prefix) {
    _seq++;
    return '$prefix-$_seq';
  }

  @override
  Future<List<ErpRecord>> list(String resource) async {
    return List<ErpRecord>.from(_store[resource] ?? const []);
  }

  @override
  Future<List<ErpRecord>> listForSchool(String resource, String schoolId) async {
    final items = await list(resource);
    return items.where((r) {
      final sid = r.fields['schoolId'] ?? r.fields['school_id'];
      return sid == null || sid == schoolId;
    }).toList();
  }

  @override
  Future<ErpRecord> create(String resource, Map<String, dynamic> fields) async {
    final list = _store.putIfAbsent(resource, () => []);
    final explicitId = fields['id']?.toString().trim();
    final id = (explicitId != null && explicitId.isNotEmpty) ? explicitId : _newId(resource);
    final record = ErpRecord(id: id, fields: Map<String, dynamic>.from(fields));
    list.add(record);
    return record;
  }

  @override
  Future<ErpRecord?> update(String resource, String id, Map<String, dynamic> fields) async {
    final list = _store[resource];
    if (list == null) return null;
    for (var i = 0; i < list.length; i++) {
      if (list[i].id == id) {
        final merged = Map<String, dynamic>.from(list[i].fields)..addAll(fields);
        final updated = ErpRecord(id: id, fields: merged);
        list[i] = updated;
        return updated;
      }
    }
    return null;
  }

  @override
  Future<bool> delete(String resource, String id) async {
    final list = _store[resource];
    if (list == null) return false;
    final index = list.indexWhere((e) => e.id == id);
    if (index < 0) return false;
    list.removeAt(index);
    return true;
  }

  @override
  Future<ErpRecord> markAttendance({
    required String className,
    required String date,
    required int present,
    required int absent,
    required int late,
  }) async {
    final list = _store.putIfAbsent('attendance', () => []);
    for (var i = 0; i < list.length; i++) {
      final f = list[i].fields;
      if (f['className'] == className && f['date'] == date) {
        final updated = ErpRecord(
          id: list[i].id,
          fields: {
            'date': date,
            'className': className,
            'present': present,
            'absent': absent,
            'late': late,
          },
        );
        list[i] = updated;
        return updated;
      }
    }
    return create('attendance', {
      'date': date,
      'className': className,
      'present': present,
      'absent': absent,
      'late': late,
    });
  }

  @override
  Future<ModuleSummary> summary(String module) => CatalogSummary.build(module, this);
}
