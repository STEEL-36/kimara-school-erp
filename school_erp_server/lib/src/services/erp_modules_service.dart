import 'package:school_erp_server/src/models/erp_record.dart';
import 'package:school_erp_server/src/models/erp_role.dart';
import 'package:school_erp_server/src/repositories/catalog_store.dart';
import 'package:school_erp_server/src/services/notifications_inbox_service.dart';

class ErpModulesService {
  ErpModulesService(this._catalog, {NotificationsInboxService? notificationsInbox})
      : _notificationsInbox = notificationsInbox ?? NotificationsInboxService(_catalog);

  final CatalogStore _catalog;
  final NotificationsInboxService _notificationsInbox;

  CatalogStore get catalog => _catalog;

  Future<ModuleSummary> summary(String module) => _catalog.summary(module);

  Future<List<ErpRecord>> academicsClasses() => _catalog.list('classes');
  Future<List<ErpRecord>> academicsSubjects() => _catalog.list('subjects');
  Future<List<ErpRecord>> academicsTimetables() => _catalog.list('timetables');
  Future<List<ErpRecord>> academicsAttendance() => _catalog.list('attendance');
  Future<List<ErpRecord>> academicsExams() => _catalog.list('exams');

  Future<List<ErpRecord>> boardingDormitories() => _catalog.list('dormitories');
  Future<List<ErpRecord>> boardingAllocations() => _catalog.list('allocations');

  Future<List<ErpRecord>> healthRecords() => _catalog.list('medical-records');
  Future<List<ErpRecord>> healthVisits() => _catalog.list('clinic-visits');

  Future<List<ErpRecord>> securityGatePasses() => _catalog.list('gate-passes');
  Future<List<ErpRecord>> securityVisitors() => _catalog.list('visitors');

  Future<List<ErpRecord>> disciplineCases() => _catalog.list('discipline-cases');

  Future<List<ErpRecord>> transportVehicles() => _catalog.list('vehicles');
  Future<List<ErpRecord>> transportRoutes() => _catalog.list('routes');

  Future<List<ErpRecord>> kitchenMeals() => _catalog.list('meals');
  Future<List<ErpRecord>> kitchenInventory() => _catalog.list('inventory');

  Future<List<ErpRecord>> notifications() => _catalog.list('notifications');

  Future<List<ErpRecord>> notificationsInbox(ErpRole role) => _notificationsInbox.listForRole(role);

  Future<ModuleSummary> notificationsSummary(ErpRole role) => _notificationsInbox.summaryForRole(role);
  Future<List<ErpRecord>> parents() => _catalog.list('parents');

  Future<List<ErpRecord>> listResource(String resource) => _catalog.list(resource);

  Future<ErpRecord> createResource(String resource, Map<String, dynamic> fields) =>
      _catalog.create(resource, fields);

  Future<ErpRecord?> updateResource(String resource, String id, Map<String, dynamic> fields) =>
      _catalog.update(resource, id, fields);

  Future<bool> deleteResource(String resource, String id) => _catalog.delete(resource, id);

  Future<ErpRecord> createAcademic(String resource, Map<String, dynamic> fields) =>
      createResource(resource, fields);

  Future<ErpRecord?> updateAcademic(String resource, String id, Map<String, dynamic> fields) =>
      updateResource(resource, id, fields);

  Future<bool> deleteAcademic(String resource, String id) => deleteResource(resource, id);

  Future<ErpRecord> markAttendance({
    required String className,
    required String date,
    required int present,
    required int absent,
    required int late,
  }) =>
      _catalog.markAttendance(
        className: className,
        date: date,
        present: present,
        absent: absent,
        late: late,
      );
}
