import 'package:school_erp_server/src/models/erp_record.dart';
import 'package:school_erp_server/src/repositories/catalog_store.dart';

/// Shared dashboard summaries from catalog lists — no synthetic defaults.
class CatalogSummary {
  static Future<ModuleSummary> build(String module, CatalogStore store) async {
    if (module == 'academics') {
      final classes = await store.list('classes');
      final exams = await store.list('exams');
      final attendance = await store.list('attendance');
      final today = DateTime.now().toIso8601String().substring(0, 10);
      final todayRows = attendance.where((a) => a.fields['date'] == today);
      var rate = 0.0;
      if (todayRows.isNotEmpty) {
        var present = 0;
        var total = 0;
        for (final row in todayRows) {
          final p = _asInt(row.fields['present']);
          final a = _asInt(row.fields['absent']);
          final l = _asInt(row.fields['late']);
          present += p;
          total += p + a + l;
        }
        if (total > 0) rate = double.parse(((present / total) * 100).toStringAsFixed(1));
      }
      return ModuleSummary(
        module: 'academics',
        title: 'Academics',
        stats: {
          'classes': classes.length,
          'subjects': (await store.list('subjects')).length,
          'examsScheduled': exams.where((e) => e.fields['status'] == 'SCHEDULED').length,
          'attendanceToday': rate,
        },
      );
    }

    if (module == 'boarding') {
      final dorms = await store.list('dormitories');
      var occupancy = 0.0;
      var movementsToday = 0;
      if (dorms.isNotEmpty) {
        var cap = 0;
        var occ = 0;
        for (final d in dorms) {
          cap += _asInt(d.fields['capacity']);
          occ += _asInt(d.fields['occupied']);
        }
        if (cap > 0) occupancy = double.parse(((occ / cap) * 100).toStringAsFixed(1));
      }
      final movements = await store.list('allocations');
      final today = DateTime.now().toIso8601String().substring(0, 10);
      movementsToday = movements.where((m) => (m.fields['date'] as String? ?? '').startsWith(today)).length;
      return ModuleSummary(
        module: 'boarding',
        title: 'Boarding',
        stats: {
          'dormitories': dorms.length,
          'occupancyPct': occupancy,
          'allocations': movements.length,
          'movementsToday': movementsToday,
        },
      );
    }

    if (module == 'health') {
      final visits = await store.list('clinic-visits');
      final today = DateTime.now().toIso8601String().substring(0, 10);
      final visitsToday = visits.where((v) => (v.fields['date'] as String? ?? '').startsWith(today)).length;
      final meds = await store.list('medication-requests');
      final alerts = await store.list('medical-records');
      return ModuleSummary(
        module: 'health',
        title: 'Health',
        stats: {
          'records': alerts.length,
          'visitsToday': visitsToday,
          'medicationRequests': meds.length,
          'alerts': alerts.where((a) => (a.fields['alert'] as bool?) == true).length,
        },
      );
    }
    if (module == 'security') {
      final passes = await store.list('gate-passes');
      final visitors = await store.list('visitors');
      final today = DateTime.now().toIso8601String().substring(0, 10);
      final exitsToday = passes.where((p) => (p.fields['exitAt'] as String? ?? '').startsWith(today)).length;
      return ModuleSummary(
        module: 'security',
        title: 'Security',
        stats: {
          'gatePasses': passes.length,
          'visitorsOnCampus': visitors.where((v) => v.fields['status'] == 'ON_CAMPUS').length,
          'clearancePending': passes.where((p) => p.fields['status'] == 'PENDING_CLEARANCE').length,
          'exitsToday': exitsToday,
        },
      );
    }
    if (module == 'discipline') {
      final cases = await store.list('discipline-cases');
      final month = DateTime.now().toIso8601String().substring(0, 7);
      return ModuleSummary(
        module: 'discipline',
        title: 'Discipline',
        stats: {
          'openCases': cases.where((c) => c.fields['status'] == 'OPEN').length,
          'closedThisMonth': cases
              .where((c) => c.fields['status'] == 'CLOSED' && (c.fields['closedAt'] as String? ?? '').startsWith(month))
              .length,
          'warnings': cases.length,
        },
      );
    }
    if (module == 'transport') {
      final routes = await store.list('routes');
      final assignments = await store.list('route-assignments');
      return ModuleSummary(
        module: 'transport',
        title: 'Transport',
        stats: {
          'vehicles': (await store.list('vehicles')).length,
          'routes': routes.length,
          'studentsOnRoute': assignments.length,
          'onRouteNow': assignments.where((a) => a.fields['status'] == 'ON_ROUTE').length,
        },
      );
    }
    if (module == 'kitchen') {
      final inventory = await store.list('inventory');
      final dietary = await store.list('dietary-restrictions');
      return ModuleSummary(
        module: 'kitchen',
        title: 'Kitchen',
        stats: {
          'mealsToday': (await store.list('meals')).length,
          'inventoryLow': inventory.where((i) {
            final q = _asInt(i.fields['quantity']);
            final r = _asInt(i.fields['reorderLevel']);
            return q <= r;
          }).length,
          'dietaryRestrictions': dietary.length,
        },
      );
    }
    if (module == 'notifications') {
      final items = await store.list('notifications');
      final today = DateTime.now().toIso8601String().substring(0, 10);
      return ModuleSummary(
        module: 'notifications',
        title: 'Notifications',
        stats: {
          'unread': items.where((n) => n.fields['isRead'] == false).length,
          'sentToday': items.where((n) => (n.fields['sentAt'] as String? ?? '').startsWith(today)).length,
          'smsQueued': items.where((n) => n.fields['channel'] == 'SMS' && n.fields['status'] == 'QUEUED').length,
        },
      );
    }
    if (module == 'parents') {
      final parents = await store.list('parents');
      final links = await store.list('parent-student-links');
      return ModuleSummary(
        module: 'parents',
        title: 'Parents',
        stats: {
          'registered': parents.length,
          'linkedStudents': links.length,
          'pendingLinks': links.where((l) => l.fields['status'] == 'PENDING').length,
        },
      );
    }

    return ModuleSummary(module: module, title: module, stats: const {});
  }

  static int _asInt(dynamic v) {
    if (v is int) return v;
    if (v is num) return v.toInt();
    return int.tryParse('$v') ?? 0;
  }
}
