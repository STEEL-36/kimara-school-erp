import 'package:school_erp_server/src/models/erp_role.dart';

/// Operational alerts aggregated for the Notifications module (not role dashboards).
class SchoolAlertsService {
  List<Map<String, dynamic>> forRole(ErpRole role) {
    final code = role.name;
    return _all()
        .where((a) {
          final roles = a['roles'] as List<dynamic>?;
          if (roles == null || roles.isEmpty) return true;
          return roles.any((r) => r.toString() == code);
        })
        .toList()
      ..sort((a, b) => _priorityRank(a['priority'] as String? ?? '').compareTo(_priorityRank(b['priority'] as String? ?? '')));
  }

  static int _priorityRank(String p) {
    switch (p.toUpperCase()) {
      case 'HIGH':
        return 0;
      case 'MEDIUM':
        return 1;
      default:
        return 2;
    }
  }

  static List<Map<String, dynamic>> _all() => [
        _alert(
          title: '5 approval(s) awaiting decision',
          type: 'APPROVAL',
          priority: 'HIGH',
          route: '/headmaster/approvals',
          roles: [ErpRole.headmaster, ErpRole.administration],
        ),
        _alert(
          title: '3 admission(s) pending review',
          type: 'ADMISSION',
          priority: 'HIGH',
          route: '/headmaster/admissions',
          roles: [ErpRole.headmaster, ErpRole.administration, ErpRole.schoolSecretary],
        ),
        _alert(
          title: '2 expulsion(s) pending approval',
          type: 'DISCIPLINE',
          priority: 'HIGH',
          route: '/headmaster/discipline',
          roles: [ErpRole.headmaster, ErpRole.disciplineOfficer, ErpRole.administration],
        ),
        _alert(
          title: 'Form 4 mid-term results ready for publication',
          type: 'ACADEMICS',
          priority: 'MEDIUM',
          route: '/headmaster/academics',
          roles: [ErpRole.headmaster, ErpRole.academicMaster, ErpRole.administration],
        ),
        _alert(
          title: 'Executive approvals awaiting board review',
          type: 'APPROVAL',
          priority: 'HIGH',
          route: '/school-director/approvals',
          roles: [ErpRole.schoolDirector],
        ),
        _alert(
          title: 'Security incident reported — Form 2 dormitory',
          type: 'SECURITY',
          priority: 'HIGH',
          route: '/head-security',
          roles: [ErpRole.headSecurity, ErpRole.securityGuard, ErpRole.headmaster, ErpRole.administration],
        ),
        _alert(
          title: 'Clinic: 3 students in sick bay',
          type: 'HEALTH',
          priority: 'MEDIUM',
          route: '/school-doctor',
          roles: [ErpRole.schoolDoctor, ErpRole.schoolNurse, ErpRole.headmaster],
        ),
        _alert(
          title: 'Timetable pending approval',
          type: 'TIMETABLE',
          priority: 'HIGH',
          route: '/academics/timetable-builder',
          roles: [ErpRole.academicMaster, ErpRole.administration],
        ),
        _alert(
          title: 'Form 3 Midterm marks awaiting approval',
          type: 'MARKS',
          priority: 'HIGH',
          route: '/academics/marks',
          roles: [ErpRole.academicMaster, ErpRole.classTeacher, ErpRole.administration],
        ),
        _alert(
          title: 'Promotion list — Form 2',
          type: 'PROMOTION',
          priority: 'MEDIUM',
          route: '/academics/promotions',
          roles: [ErpRole.academicMaster, ErpRole.classTeacher],
        ),
        _alert(
          title: 'Print queue: 4 jobs failed',
          type: 'OPERATIONS',
          priority: 'MEDIUM',
          route: '/printing-officer/queue',
          roles: [ErpRole.printingOfficer, ErpRole.administration],
        ),
        _alert(
          title: 'Bus route delay — Northern zone',
          type: 'TRANSPORT',
          priority: 'MEDIUM',
          route: '/head-driver',
          roles: [ErpRole.headDriver, ErpRole.driver, ErpRole.headmaster],
        ),
        _alert(
          title: 'Hostel occupancy above 90%',
          type: 'BOARDING',
          priority: 'LOW',
          route: '/head-boarding',
          roles: [ErpRole.headBoarding, ErpRole.boardingGuardian, ErpRole.headmaster],
        ),
        _alert(
          title: 'Kitchen inventory below reorder level',
          type: 'KITCHEN',
          priority: 'MEDIUM',
          route: '/head-chef',
          roles: [ErpRole.headChef, ErpRole.kitchenStaff, ErpRole.headmaster],
        ),
        _alert(
          title: '23 workflow items pending review',
          type: 'WORKFLOW',
          priority: 'MEDIUM',
          route: '/workflow',
          roles: [ErpRole.administration, ErpRole.headmaster, ErpRole.academicMaster],
        ),
      ];

  static Map<String, dynamic> _alert({
    required String title,
    required String type,
    required String priority,
    required String route,
    required List<ErpRole> roles,
  }) =>
      {
        'title': title,
        'type': type,
        'priority': priority,
        'route': route,
        'roles': roles.map((r) => r.name).toList(),
      };
}
