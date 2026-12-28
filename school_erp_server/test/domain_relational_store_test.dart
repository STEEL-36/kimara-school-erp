import 'package:school_erp_server/src/repositories/mysql/domain_relational_catalog_store.dart';
import 'package:test/test.dart';

void main() {
  group('DomainRelationalCatalogStore', () {
    test('routes operational resources to dedicated relational tables', () {
      expect(DomainRelationalCatalogStore.tableForResource('vehicles'), 'transport_records');
      expect(DomainRelationalCatalogStore.tableForResource('driver-trips'), 'transport_records');
      expect(DomainRelationalCatalogStore.tableForResource('kitchen-inventory'), 'kitchen_records');
      expect(DomainRelationalCatalogStore.tableForResource('clinic-visits'), 'health_records');
      expect(DomainRelationalCatalogStore.tableForResource('discipline-cases'), 'discipline_records');
      expect(DomainRelationalCatalogStore.tableForResource('gate-passes'), 'security_records');
      expect(DomainRelationalCatalogStore.tableForResource('guardian-inspections'), 'boarding_guardian_records');
      expect(DomainRelationalCatalogStore.tableForResource('secretary-visitors'), 'secretary_records');
      expect(DomainRelationalCatalogStore.tableForResource('print-jobs'), 'printing_records');
      expect(DomainRelationalCatalogStore.tableForResource('headmaster-approvals'), 'executive_records');
      expect(DomainRelationalCatalogStore.tableForResource('director-risks'), 'executive_records');
    });

    test('extracts normalized indexed columns from payload', () {
      final idx = DomainRelationalCatalogStore.extractIndexedColumns({
        'studentId': 'std-101',
        'status': 'OPEN',
        'visitDate': '2026-12-25',
      });
      expect(idx.subjectId, 'std-101');
      expect(idx.status, 'OPEN');
      expect(idx.recordDate, '2026-12-25');
    });
  });
}
