import 'package:school_erp_server/src/models/erp_record.dart';
import 'package:school_erp_server/src/models/erp_role.dart';
import 'package:school_erp_server/src/repositories/catalog_store.dart';
import 'package:school_erp_server/src/services/school_alerts_service.dart';

/// Merges catalog notifications with live operational alerts for the Notifications module.
class NotificationsInboxService {
  NotificationsInboxService(this._catalog, {SchoolAlertsService? alerts})
      : _alerts = alerts ?? SchoolAlertsService();

  final CatalogStore _catalog;
  final SchoolAlertsService _alerts;

  Future<List<ErpRecord>> listForRole(ErpRole role) async {
    final catalog = await _catalog.list('notifications');
    final operational = _alerts.forRole(role);

    final merged = <ErpRecord>[
      for (var i = 0; i < operational.length; i++)
        ErpRecord(
          id: 'alert-op-$i',
          fields: _fieldsFromAlert(operational[i]),
        ),
      ...catalog,
    ];

    merged.sort((a, b) {
      final ad = a.fields['createdAt'] as String? ?? '';
      final bd = b.fields['createdAt'] as String? ?? '';
      return bd.compareTo(ad);
    });
    return merged;
  }

  Future<ModuleSummary> summaryForRole(ErpRole role) async {
    final items = await listForRole(role);
    final unread = items.where((n) => n.fields['isRead'] == false).length;
    final alerts = items.where((n) => (n.fields['channel'] as String?) == 'ALERT').length;
    final high = items.where((n) => (n.fields['priority'] as String?) == 'HIGH' && n.fields['isRead'] == false).length;

    return ModuleSummary(
      module: 'notifications',
      title: 'Notifications',
      stats: {
        'unread': unread,
        'alerts': alerts,
        'highPriority': high,
      },
    );
  }

  Map<String, dynamic> _fieldsFromAlert(Map<String, dynamic> alert) {
    final type = alert['type'] as String? ?? 'ALERT';
    final priority = alert['priority'] as String? ?? 'MEDIUM';
    return {
      'title': alert['title'],
      'body': '$type · $priority priority',
      'channel': 'ALERT',
      'isRead': false,
      'priority': priority,
      'alertType': type,
      'route': alert['route'],
      'createdAt': DateTime.now().toUtc().toIso8601String(),
    };
  }
}
