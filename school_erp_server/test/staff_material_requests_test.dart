import 'package:school_erp_server/src/models/erp_role.dart';
import 'package:school_erp_server/src/services/enterprise_complete_service.dart';
import 'package:school_erp_server/src/services/enterprise_suite_service.dart';
import 'package:school_erp_server/src/services/rbac_service.dart';
import 'package:test/test.dart';

void main() {
  group('Universal Staff Material & Procurement Requisitions', () {
    test('RBAC allows every non-parent/non-student staff role to request materials', () {
      final rbac = RbacService();
      for (final role in ErpRole.values) {
        if (role == ErpRole.parent || role == ErpRole.student) {
          expect(rbac.canRequestMaterials(role), isFalse, reason: '${role.name} blocked');
        } else {
          expect(rbac.canRequestMaterials(role), isTrue, reason: '${role.name} allowed');
        }
      }
    });

    test('Supports catalog & non-catalog custom-qty requests, escalation, and conversion to PO', () async {
      final suite = EnterpriseSuiteService();
      final complete = EnterpriseCompleteService()..bindPoCreator(suite.createPurchaseOrder);

      final item = await complete.upsertStoreItem('sch-1', {
        'sku': 'CHK-01',
        'name': 'White Chalk Boxes',
        'category': 'Classroom',
        'quantity': 20,
        'unitPriceTzs': 5000,
      });

      // Staff 1 requests 5 catalog boxes
      final stockReq = await complete.createStoreRequisition('sch-1', 'teacher-1', {
        'itemId': item['id'],
        'itemName': item['name'],
        'quantity': 5,
        'department': 'Academics',
      });
      expect(stockReq['status'], 'PENDING');
      expect(stockReq['quantity'], 5);

      // Issue reduces stock from 20 -> 15
      final issued = await complete.decideStoreRequisition('sch-1', 'store-1', {
        'requisitionId': stockReq['id'],
        'approve': true,
      });
      expect(issued['status'], 'ISSUED');
      expect((await complete.listStoreItems('sch-1')).single['quantity'], 15);

      // Staff 2 (driver) requests custom non-catalog item directly to Procurement
      final customReq = await complete.createStoreRequisition('sch-1', 'driver-1', {
        'itemName': 'Bus Hydraulic Jack 10T',
        'quantity': 2,
        'department': 'Transport',
        'requestType': 'PROCUREMENT',
        'notes': 'Required for Bus 1 safety kit',
      });
      expect(customReq['status'], 'PROCUREMENT_REQUESTED');
      expect((customReq['itemId'] as String), startsWith('PROC-'));

      // Reporter filter only returns driver-1's request
      final driverOnly = await complete.listStoreRequisitions('sch-1', requestedBy: 'driver-1');
      expect(driverOnly, hasLength(1));

      // Procurement converts requisition into a submitted Purchase Order
      final converted = await complete.convertRequisitionToPo('sch-1', 'proc-1', {
        'requisitionId': customReq['id'],
        'vendorName': 'Kibo Auto Spares',
        'totalTzs': 480000,
      });
      expect((converted['requisition'] as Map)['status'], 'PO_CREATED');
      final po = converted['purchaseOrder'] as Map<String, dynamic>;
      expect(po['status'], 'SUBMITTED');
      expect(po['totalTzs'], 480000);
      expect(po['department'], 'Transport');
      expect(await suite.listPurchaseOrders('sch-1'), hasLength(1));
    });
  });
}
